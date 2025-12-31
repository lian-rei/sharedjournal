import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/scrapbook_card.dart';
import '../models/journal_entry.dart';
import '../services/database_service.dart';

class MyStoryPage extends StatefulWidget {
  final bool useSerifFont;

  const MyStoryPage({
    Key? key,
    required this.useSerifFont,
  }) : super(key: key);

  @override
  State<MyStoryPage> createState() => _MyStoryPageState();
}

class _MyStoryPageState extends State<MyStoryPage> {
  final _databaseService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Please log in to view your stories'),
      );
    }

    return StreamBuilder<List<JournalEntry>>(
      stream: _databaseService.getUserEntries(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ScrapbookCard(
                rotation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LinearProgressIndicator(),
                      const SizedBox(height: 24),
                      Text(
                        'Loading your stories...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontFamily: widget.useSerifFont ? 'Georgia' : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error loading entries: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Force refresh by rebuilding
                    setState(() {});
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final entries = snapshot.data ?? [];

        if (entries.isEmpty) {
          return const Center(
            child: Text(
              'No entries yet. Start writing your story!',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                margin: const EdgeInsets.only(bottom: 16),
                child: ScrapbookCard(
                  rotation: (index % 2 == 0) ? 0.5 : -0.5,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.title,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF5D4037),
                                fontFamily: widget.useSerifFont ? 'Georgia' : 'Courier',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.timestamp.toString().split('.')[0],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8D6E63),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Display customizable content
                            if (entry.elements.isNotEmpty)
                              Container(
                                height: 250, // Fixed height for preview
                                decoration: BoxDecoration(
                                  color: entry.backgroundColor != null
                                      ? Color(int.parse(entry.backgroundColor!))
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: entry.elements.map((element) {
                                    // Skip null or invalid elements
                                    if (element == null || element.content == null) return const SizedBox.shrink();

                                    return Positioned(
                                      left: element.position?.dx != null ? element.position!.dx * 0.6 : 0.0,
                                      top: element.position?.dy != null ? element.position!.dy * 0.6 : 0.0,
                                      child: Container(
                                        width: element.size?.width != null ? element.size!.width * 0.6 : 100.0,
                                        height: element.size?.height != null ? element.size!.height * 0.6 : 50.0,
                                        child: element.type == ElementType.text
                                            ? Text(
                                                element.content ?? '',
                                                style: element.textStyle?.copyWith(
                                                  fontSize: (element.textStyle?.fontSize ?? 16) * 0.6,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 5,
                                              )
                                            : (element.content?.isNotEmpty == true
                                                ? Image.network(
                                                    element.content!,
                                                    fit: element.imageFit ?? BoxFit.cover,
                                                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                                                  )
                                                : const Icon(Icons.image)),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              )
                            else
                              // Fallback for legacy entries
                              Text(
                                entry.content,
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
                                  color: const Color(0xFF4E342E),
                                  fontFamily: widget.useSerifFont ? 'Georgia' : 'Courier',
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (entry.tags.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: entry.tags
                                    .map((tag) => Chip(
                                          label: Text(
                                            tag,
                                            style: const TextStyle(fontSize: 11),
                                          ),
                                          backgroundColor: const Color(0xFFD4A574),
                                          labelPadding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 0,
                                          ),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteEntry(entry.id),
                            tooltip: 'Delete Entry',
                            iconSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteEntry(String entryId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this entry? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _databaseService.deleteJournalEntry(entryId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Entry deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting entry: $e')),
          );
        }
      }
    }
  }
}