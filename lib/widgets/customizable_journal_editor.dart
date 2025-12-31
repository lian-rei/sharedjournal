import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html;
import '../models/journal_entry.dart';
import '../services/database_service.dart';

enum ResizeHandle { topLeft, topRight, bottomLeft, bottomRight }

enum EditorMode {
  cursor,  // Normal cursor mode - selects things
  move,    // Move mode - activated when selecting something
  resize,  // Resize mode - can only activate with button
  typing,  // Typing mode - activated when double-clicking text elements
}

class CustomizableJournalEditor extends StatefulWidget {
  final String userId;
  final JournalEntry? existingEntry;
  final bool useSerifFont;

  const CustomizableJournalEditor({
    Key? key,
    required this.userId,
    this.existingEntry,
    required this.useSerifFont,
  }) : super(key: key);

  @override
  State<CustomizableJournalEditor> createState() => _CustomizableJournalEditorState();
}

class _CustomizableJournalEditorState extends State<CustomizableJournalEditor> {
  final DatabaseService _databaseService = DatabaseService();
  final TextEditingController _titleController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  List<JournalElement> _elements = [];
  JournalElement? _selectedElement;
  EditorMode _currentMode = EditorMode.cursor; // Default to cursor mode
  bool _isDragging = false;
  bool _isResizing = false;
  bool _isEditing = false;
  String? _editingElementId;
  String? _backgroundColor;
  ResizeHandle? _activeResizeHandle;
  final Map<String, TextEditingController> _textControllers = {};

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      _titleController.text = widget.existingEntry!.title;
      _elements = List.from(widget.existingEntry!.elements);
      _backgroundColor = widget.existingEntry!.backgroundColor;
    } else {
      // Start with a default text element
      _elements.add(JournalElement(
        id: 'text_1',
        type: ElementType.text,
        position: const Offset(50, 100),
        size: const Size(250, 100),
        content: 'Start writing your story...',
        textStyle: TextStyle(
          fontSize: 16,
          color: Colors.black,
          fontFamily: widget.useSerifFont ? 'Georgia' : null,
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingEntry != null ? 'Edit Entry' : 'Create Entry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveEntry,
          ),
        ],
      ),
      body: Column(
        children: [
          // Title input
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Entry Title',
                border: OutlineInputBorder(),
              ),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: widget.useSerifFont ? 'Georgia' : null,
              ),
            ),
          ),

          // Toolbar
          Container(
            height: 60,
            color: Colors.grey[100],
            child: Row(
              children: [
                // Mode selection buttons
                const VerticalDivider(),
                IconButton(
                  icon: Icon(
                    Icons.mouse,
                    color: _currentMode == EditorMode.cursor ? Colors.blue : Colors.grey,
                  ),
                  onPressed: () => _setMode(EditorMode.cursor),
                  tooltip: 'Cursor Mode (Select)',
                ),
                IconButton(
                  icon: Icon(
                    Icons.open_with,
                    color: _currentMode == EditorMode.move ? Colors.blue : Colors.grey,
                  ),
                  onPressed: () => _setMode(EditorMode.move),
                  tooltip: 'Move Mode',
                ),
                IconButton(
                  icon: Icon(
                    Icons.aspect_ratio,
                    color: _currentMode == EditorMode.resize ? Colors.blue : Colors.grey,
                  ),
                  onPressed: () => _setMode(EditorMode.resize),
                  tooltip: 'Resize Mode',
                ),
                IconButton(
                  icon: Icon(
                    Icons.edit,
                    color: _currentMode == EditorMode.typing ? Colors.blue : Colors.grey,
                  ),
                  onPressed: () => _setMode(EditorMode.typing),
                  tooltip: 'Typing Mode',
                ),
                const VerticalDivider(),
                // Element creation buttons
                IconButton(
                  icon: const Icon(Icons.text_fields),
                  onPressed: _addTextElement,
                  tooltip: 'Add Text',
                ),
                IconButton(
                  icon: const Icon(Icons.image),
                  onPressed: _addImageElement,
                  tooltip: 'Add Image',
                ),
                IconButton(
                  icon: const Icon(Icons.palette),
                  onPressed: _changeBackgroundColor,
                  tooltip: 'Background Color',
                ),
                if (_selectedElement != null) ...[
                  const VerticalDivider(),
                  if (_selectedElement!.type == ElementType.text) ...[
                    IconButton(
                      icon: const Icon(Icons.format_bold),
                      onPressed: _toggleBold,
                      tooltip: 'Bold',
                    ),
                    IconButton(
                      icon: const Icon(Icons.format_size),
                      onPressed: _changeFontSize,
                      tooltip: 'Font Size',
                    ),
                    IconButton(
                      icon: const Icon(Icons.color_lens),
                      onPressed: _changeTextColor,
                      tooltip: 'Text Color',
                    ),
                  ],
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: _deleteSelectedElement,
                    tooltip: 'Delete',
                  ),
                ],
              ],
            ),
          ),

          // Canvas
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
              color: _backgroundColor != null ? Color(int.parse(_backgroundColor!)) : Colors.white,
              child: GestureDetector(
                onTap: () {
                  // Tap away: deselect and revert to cursor mode
                  setState(() {
                    _selectedElement = null;
                    if (_currentMode == EditorMode.move || _currentMode == EditorMode.typing) {
                      _currentMode = EditorMode.cursor;
                    }
                    // Exit editing when clicking empty space
                    if (_isEditing) {
                      _isEditing = false;
                      _editingElementId = null;
                    }
                  });
                },
                child: Stack(
                  children: _elements.map((element) => _buildElementWidget(element)).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildElementWidget(JournalElement element) {
    final isSelected = _selectedElement?.id == element.id;

    return Positioned(
      left: element.position.dx,
      top: element.position.dy,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main element
          GestureDetector(
            onTap: () {
              if (_currentMode == EditorMode.resize) {
                // In resize mode, just select
                setState(() {
                  _selectedElement = element;
                  _isEditing = false;
                  _editingElementId = null;
                });
              } else if (_currentMode == EditorMode.typing) {
                // In typing mode, clicking a text element enters edit mode
                if (element.type == ElementType.text) {
                  setState(() {
                    _selectedElement = element;
                  });
                  _enterEditMode(element);
                }
              } else if (isSelected && !_isDragging && !_isResizing && _currentMode == EditorMode.cursor) {
                // If already selected and in cursor mode, enter edit mode (for text)
                _enterEditMode(element);
              } else {
                // Select the element
                setState(() {
                  _selectedElement = element;
                  _isEditing = false;
                  _editingElementId = null;
                  // Auto-activate move mode when selecting in cursor mode
                  if (_currentMode == EditorMode.cursor) {
                    _currentMode = EditorMode.move;
                  }
                });
              }
            },
            onDoubleTap: () {
              // Double-click to enter typing mode and edit text elements
              if (element.type == ElementType.text) {
                setState(() {
                  _selectedElement = element;
                  _currentMode = EditorMode.typing;
                });
                _enterEditMode(element);
              }
            },
            onPanStart: (details) {
              // Only allow dragging in move mode when element is selected
              if (_currentMode == EditorMode.move && isSelected && !_isEditing && !_isResizing) {
                setState(() {
                  _isDragging = true;
                });
              }
            },
            onPanUpdate: (details) {
              if (_currentMode == EditorMode.move && _isDragging && isSelected && !_isEditing) {
                setState(() {
                  // Quadruple the delta for very fast, highly responsive dragging
                  final newPosition = element.position + (details.delta * 4.0);

                  // Constrain the position to keep elements within canvas bounds
                  final constrainedPosition = Offset(
                    newPosition.dx.clamp(0.0, 800.0 - element.size.width),
                    newPosition.dy.clamp(0.0, 600.0 - element.size.height),
                  );

                  _updateElementPosition(element.id, constrainedPosition);
                });
              }
            },
            onPanEnd: (details) {
              setState(() => _isDragging = false);
            },
            child: Container(
              width: element.size.width,
              height: element.size.height,
              decoration: BoxDecoration(
                border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
                borderRadius: BorderRadius.circular(4),
                boxShadow: (_isDragging || _isResizing) && isSelected
                    ? [BoxShadow(color: Colors.black26, blurRadius: 8, offset: const Offset(2, 2))]
                    : null,
              ),
              child: Opacity(
                opacity: (_isDragging || _isResizing) && isSelected ? 0.8 : 1.0,
                child: element.type == ElementType.text
                    ? _buildTextElement(element, isSelected && _isEditing && _editingElementId == element.id)
                    : _buildImageElement(element),
              ),
            ),
          ),
          // Resize handles (only show when selected and in resize mode)
          if (isSelected && _currentMode == EditorMode.resize) ...[
            // Top-left handle
            Positioned(
              left: -8,
              top: -8,
              child: GestureDetector(
                onPanStart: (details) => setState(() => _activeResizeHandle = ResizeHandle.topLeft),
                onPanUpdate: (details) => _handleResize(element, ResizeHandle.topLeft, details.delta),
                onPanEnd: (details) => setState(() => _activeResizeHandle = null),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.open_with, size: 10, color: Colors.white),
                ),
              ),
            ),
            // Top-right handle
            Positioned(
              right: -8,
              top: -8,
              child: GestureDetector(
                onPanStart: (details) => setState(() => _activeResizeHandle = ResizeHandle.topRight),
                onPanUpdate: (details) => _handleResize(element, ResizeHandle.topRight, details.delta),
                onPanEnd: (details) => setState(() => _activeResizeHandle = null),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.open_with, size: 10, color: Colors.white),
                ),
              ),
            ),
            // Bottom-left handle
            Positioned(
              left: -8,
              bottom: -8,
              child: GestureDetector(
                onPanStart: (details) => setState(() => _activeResizeHandle = ResizeHandle.bottomLeft),
                onPanUpdate: (details) => _handleResize(element, ResizeHandle.bottomLeft, details.delta),
                onPanEnd: (details) => setState(() => _activeResizeHandle = null),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.open_with, size: 10, color: Colors.white),
                ),
              ),
            ),
            // Bottom-right handle
            Positioned(
              right: -8,
              bottom: -8,
              child: GestureDetector(
                onPanStart: (details) => setState(() => _activeResizeHandle = ResizeHandle.bottomRight),
                onPanUpdate: (details) => _handleResize(element, ResizeHandle.bottomRight, details.delta),
                onPanEnd: (details) => setState(() => _activeResizeHandle = null),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.open_with, size: 10, color: Colors.white),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextElement(JournalElement element, bool isEditing) {
    if (isEditing) {
      // Ensure we have a controller for this element
      if (!_textControllers.containsKey(element.id)) {
        _textControllers[element.id] = TextEditingController(text: element.content);
      }
      final controller = _textControllers[element.id]!;

      return TextField(
        controller: controller,
        onChanged: (value) => _updateElementContent(element.id, value),
        autofocus: true,
        maxLines: null,
        textDirection: TextDirection.ltr, // Ensure left-to-right text direction
        style: element.textStyle,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(8),
        ),
        onSubmitted: (_) => _exitEditMode(),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          element.content,
          style: element.textStyle,
          maxLines: 10,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
  }

  Widget _buildImageElement(JournalElement element) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(element.content),
          fit: element.imageFit ?? BoxFit.cover,
        ),
      ),
    );
  }

  void _addTextElement() {
    final newElement = JournalElement(
      id: 'text_${DateTime.now().millisecondsSinceEpoch}',
      type: ElementType.text,
      position: const Offset(50, 50),
      size: const Size(200, 80),
      content: 'New text',
      textStyle: TextStyle(
        fontSize: 16,
        color: Colors.black,
        fontFamily: widget.useSerifFont ? 'Georgia' : null,
      ),
    );

    setState(() {
      _elements.add(newElement);
      _selectedElement = newElement;
      // Auto-activate move mode when adding new element
      if (_currentMode == EditorMode.cursor) {
        _currentMode = EditorMode.move;
      }
    });
  }

  Future<void> _addImageElement() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Image'),
        content: const Text('Choose how to add your image:'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _pickImage(ImageSource.gallery);
            },
            child: const Text('Gallery'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _pickImage(ImageSource.camera);
            },
            child: const Text('Camera'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (kIsWeb) {
        // Use web-specific file picker
        await _pickImageWeb();
      } else {
        // Use image_picker for mobile
        final pickedFile = await _imagePicker.pickImage(source: source);
        if (pickedFile != null) {
          await _uploadFileFromPath(pickedFile.path);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error selecting image: $e')),
        );
      }
    }
  }

  Future<void> _pickImageWeb() async {
    final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    await uploadInput.onChange.first;
    if (uploadInput.files!.isNotEmpty) {
      final file = uploadInput.files![0];
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);

      await reader.onLoadEnd.first;
      final bytes = reader.result as Uint8List;
      await _uploadFileFromBytes(bytes, file.name);
    }
  }

  Future<void> _uploadFileFromBytes(Uint8List bytes, String originalFileName) async {
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading image...')),
        );
      }

      // Determine content type based on file extension
      String contentType = 'image/jpeg';
      if (originalFileName.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      } else if (originalFileName.toLowerCase().endsWith('.gif')) {
        contentType = 'image/gif';
      } else if (originalFileName.toLowerCase().endsWith('.webp')) {
        contentType = 'image/webp';
      }

      // Upload to Firebase Storage
      final storageFileName = 'journal_images/${widget.userId}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child(storageFileName);

      final uploadTask = ref.putData(bytes, SettableMetadata(contentType: contentType));
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();

      final newElement = JournalElement(
        id: 'image_${DateTime.now().millisecondsSinceEpoch}',
        type: ElementType.image,
        position: const Offset(50, 50),
        size: const Size(150, 150),
        content: downloadUrl,
        imageFit: BoxFit.cover,
      );

      setState(() {
        _elements.add(newElement);
        _selectedElement = newElement;
        // Auto-activate move mode when adding new element
        if (_currentMode == EditorMode.cursor) {
          _currentMode = EditorMode.move;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading image: $e')),
        );
      }
    }
  }

  Future<void> _uploadFileFromPath(String path) async {
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading image...')),
        );
      }

      // Upload to Firebase Storage
      final fileName = 'journal_images/${widget.userId}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child(fileName);

      final uploadTask = ref.putFile(File(path));
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();

      final newElement = JournalElement(
        id: 'image_${DateTime.now().millisecondsSinceEpoch}',
        type: ElementType.image,
        position: const Offset(50, 50),
        size: const Size(150, 150),
        content: downloadUrl,
        imageFit: BoxFit.cover,
      );

      setState(() {
        _elements.add(newElement);
        _selectedElement = newElement;
        // Auto-activate move mode when adding new element
        if (_currentMode == EditorMode.cursor) {
          _currentMode = EditorMode.move;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading image: $e')),
        );
      }
    }
  }

  void _changeBackgroundColor() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Background Color'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              Colors.white,
              Colors.pink[50]!,
              Colors.blue[50]!,
              Colors.green[50]!,
              Colors.yellow[50]!,
              Colors.purple[50]!,
            ].map((color) => GestureDetector(
              onTap: () {
                setState(() => _backgroundColor = color.value.toString());
                Navigator.of(context).pop();
              },
              child: Container(
                margin: const EdgeInsets.all(4),
                width: 50,
                height: 50,
                color: color,
              ),
            )).toList(),
          ),
        ),
      ),
    );
  }

  void _toggleBold() {
    if (_selectedElement != null && _selectedElement!.type == ElementType.text) {
      final currentWeight = _selectedElement!.textStyle?.fontWeight ?? FontWeight.normal;
      final newWeight = currentWeight == FontWeight.normal ? FontWeight.bold : FontWeight.normal;

      _updateElementStyle(_selectedElement!.id, _selectedElement!.textStyle!.copyWith(fontWeight: newWeight));
    }
  }

  void _changeFontSize() {
    if (_selectedElement != null && _selectedElement!.type == ElementType.text) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Font Size'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [12, 14, 16, 18, 20, 24, 28, 32].map((size) => ListTile(
              title: Text('$size pt'),
              onTap: () {
                _updateElementStyle(_selectedElement!.id, _selectedElement!.textStyle!.copyWith(fontSize: size.toDouble()));
                Navigator.of(context).pop();
              },
            )).toList(),
          ),
        ),
      );
    }
  }

  void _changeTextColor() {
    if (_selectedElement != null && _selectedElement!.type == ElementType.text) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Text Color'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                Colors.black, Colors.red, Colors.blue, Colors.green, Colors.purple, Colors.orange
              ].map((color) => GestureDetector(
                onTap: () {
                  _updateElementStyle(_selectedElement!.id, _selectedElement!.textStyle!.copyWith(color: color));
                  Navigator.of(context).pop();
                },
                child: Container(
                  margin: const EdgeInsets.all(4),
                  width: 50,
                  height: 50,
                  color: color,
                ),
              )).toList(),
            ),
          ),
        ),
      );
    }
  }

  void _deleteSelectedElement() {
    if (_selectedElement != null) {
      setState(() {
        _elements.removeWhere((element) => element.id == _selectedElement!.id);
        _selectedElement = null;
        // Return to cursor mode after deletion
        if (_currentMode == EditorMode.move || _currentMode == EditorMode.typing) {
          _currentMode = EditorMode.cursor;
        }
      });
    }
  }

  void _setMode(EditorMode mode) {
    setState(() {
      // If switching away from move or typing mode, deselect
      if ((_currentMode == EditorMode.move || _currentMode == EditorMode.typing) && 
          mode != EditorMode.move && mode != EditorMode.typing) {
        _selectedElement = null;
      }
      // Activating any mode disables the other modes
      _currentMode = mode;
      // Exit editing when changing modes (unless switching to typing mode)
      if (_isEditing && mode != EditorMode.typing) {
        _isEditing = false;
        _editingElementId = null;
      }
      // Stop any ongoing drag/resize
      _isDragging = false;
      _isResizing = false;
      _activeResizeHandle = null;
    });
  }

  void _handleResize(JournalElement element, ResizeHandle handle, Offset delta) {
    // Only allow resizing in resize mode
    if (_currentMode != EditorMode.resize || _activeResizeHandle != handle) return;

    setState(() {
      _isResizing = true;

      // Calculate new size and position based on which handle is being dragged
      double newWidth = element.size.width;
      double newHeight = element.size.height;
      double newX = element.position.dx;
      double newY = element.position.dy;

      // Scale the delta for responsive resizing
      final scaledDelta = delta * 2.0;

      switch (handle) {
        case ResizeHandle.topLeft:
          newWidth = (element.size.width - scaledDelta.dx).clamp(50.0, 800.0);
          newHeight = (element.size.height - scaledDelta.dy).clamp(30.0, 600.0);
          newX = element.position.dx + (element.size.width - newWidth);
          newY = element.position.dy + (element.size.height - newHeight);
          break;
        case ResizeHandle.topRight:
          newWidth = (element.size.width + scaledDelta.dx).clamp(50.0, 800.0);
          newHeight = (element.size.height - scaledDelta.dy).clamp(30.0, 600.0);
          newY = element.position.dy + (element.size.height - newHeight);
          break;
        case ResizeHandle.bottomLeft:
          newWidth = (element.size.width - scaledDelta.dx).clamp(50.0, 800.0);
          newHeight = (element.size.height + scaledDelta.dy).clamp(30.0, 600.0);
          newX = element.position.dx + (element.size.width - newWidth);
          break;
        case ResizeHandle.bottomRight:
          newWidth = (element.size.width + scaledDelta.dx).clamp(50.0, 800.0);
          newHeight = (element.size.height + scaledDelta.dy).clamp(30.0, 600.0);
          break;
      }

      // Constrain position to keep element within canvas bounds
      newX = newX.clamp(0.0, 800.0 - newWidth);
      newY = newY.clamp(0.0, 600.0 - newHeight);

      final newSize = Size(newWidth, newHeight);
      final newPosition = Offset(newX, newY);

      _updateElementSize(element.id, newSize);
      _updateElementPosition(element.id, newPosition);
    });
  }

  void _updateElementPosition(String elementId, Offset newPosition) {
    final index = _elements.indexWhere((element) => element.id == elementId);
    if (index != -1) {
      final updatedElement = _elements[index].copyWith(position: newPosition);
      setState(() => _elements[index] = updatedElement);
    }
  }

  void _updateElementSize(String elementId, Size newSize) {
    final index = _elements.indexWhere((element) => element.id == elementId);
    if (index != -1) {
      final updatedElement = _elements[index].copyWith(size: newSize);
      setState(() => _elements[index] = updatedElement);
    }
  }

  void _updateElementContent(String elementId, String newContent) {
    final index = _elements.indexWhere((element) => element.id == elementId);
    if (index != -1) {
      final updatedElement = _elements[index].copyWith(content: newContent);
      setState(() => _elements[index] = updatedElement);
    }
  }

  void _updateElementStyle(String elementId, TextStyle newStyle) {
    final index = _elements.indexWhere((element) => element.id == elementId);
    if (index != -1) {
      final updatedElement = _elements[index].copyWith(textStyle: newStyle);
      setState(() => _elements[index] = updatedElement);
    }
  }

  Future<void> _saveEntry() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    final entry = JournalEntry(
      id: widget.existingEntry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      userId: widget.userId,
      title: _titleController.text,
      timestamp: DateTime.now(),
      tags: [], // Could be enhanced later
      elements: _elements,
      backgroundColor: _backgroundColor,
    );

    try {
      await _databaseService.createJournalEntry(entry);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving entry: $e')),
      );
    }
  }

  void _enterEditMode(JournalElement element) {
    // Allow editing in cursor mode or typing mode
    if (element.type == ElementType.text && 
        (_currentMode == EditorMode.cursor || _currentMode == EditorMode.typing)) {
      setState(() {
        _isEditing = true;
        _isResizing = false;
        _editingElementId = element.id;
        _activeResizeHandle = null;
        // Ensure we're in typing mode when editing
        if (_currentMode != EditorMode.typing) {
          _currentMode = EditorMode.typing;
        }
      });
    }
  }

  void _exitEditMode() {
    setState(() {
      _isEditing = false;
      _editingElementId = null;
      // Revert to cursor mode when exiting edit mode
      if (_currentMode == EditorMode.typing) {
        _currentMode = EditorMode.cursor;
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    // Dispose all text controllers
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    _textControllers.clear();
    super.dispose();
  }
}

extension JournalElementExtension on JournalElement {
  JournalElement copyWith({
    String? id,
    ElementType? type,
    Offset? position,
    Size? size,
    String? content,
    TextStyle? textStyle,
    BoxFit? imageFit,
  }) {
    return JournalElement(
      id: id ?? this.id,
      type: type ?? this.type,
      position: position ?? this.position,
      size: size ?? this.size,
      content: content ?? this.content,
      textStyle: textStyle ?? this.textStyle,
      imageFit: imageFit ?? this.imageFit,
    );
  }
}