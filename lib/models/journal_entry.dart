import 'package:flutter/material.dart';

enum ElementType { text, image }

class JournalElement {
  final String id;
  final ElementType type;
  final Offset position;
  final Size size;
  final String content; // text content or image URL
  final TextStyle? textStyle;
  final BoxFit? imageFit;

  JournalElement({
    required this.id,
    required this.type,
    required this.position,
    required this.size,
    required this.content,
    this.textStyle,
    this.imageFit,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'position': {'dx': position.dx, 'dy': position.dy},
        'size': {'width': size.width, 'height': size.height},
        'content': content,
        'textStyle': textStyle != null ? {
          'fontSize': textStyle!.fontSize,
          'fontWeight': textStyle!.fontWeight?.index,
          'color': textStyle!.color?.value,
          'fontFamily': textStyle!.fontFamily,
        } : null,
        'imageFit': imageFit?.name,
      };

  factory JournalElement.fromJson(Map<String, dynamic> json) => JournalElement(
        id: json['id'] ?? '',
        type: json['type'] != null ? ElementType.values.firstWhere((e) => e.name == json['type']) : ElementType.text,
        position: json['position'] != null
            ? Offset(
                (json['position']['dx'] as num?)?.toDouble() ?? 0.0,
                (json['position']['dy'] as num?)?.toDouble() ?? 0.0,
              )
            : const Offset(0, 0),
        size: json['size'] != null
            ? Size(
                (json['size']['width'] as num?)?.toDouble() ?? 100.0,
                (json['size']['height'] as num?)?.toDouble() ?? 50.0,
              )
            : const Size(100, 50),
        content: json['content'] ?? '',
        textStyle: json['textStyle'] != null ? TextStyle(
          fontSize: (json['textStyle']['fontSize'] as num?)?.toDouble() ?? 16.0,
          fontWeight: json['textStyle']['fontWeight'] != null
              ? FontWeight.values[json['textStyle']['fontWeight']]
              : FontWeight.normal,
          color: json['textStyle']['color'] != null
              ? Color(json['textStyle']['color'])
              : Colors.black,
          fontFamily: json['textStyle']['fontFamily'],
        ) : null,
        imageFit: json['imageFit'] != null ? BoxFit.values.firstWhere((fit) => fit.name == json['imageFit']) : null,
      );
}

class JournalEntry {
  final String id;
  final String userId;
  final String title;
  final DateTime timestamp;
  final List<String> tags;
  final List<JournalElement> elements; // New customizable elements
  final String? backgroundColor; // Optional background color

  // Legacy support for simple text entries
  String get content => elements.where((e) => e.type == ElementType.text).map((e) => e.content).join('\n');

  JournalEntry({
    required this.id,
    required this.userId,
    required this.title,
    required this.timestamp,
    required this.tags,
    required this.elements,
    this.backgroundColor,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'timestamp': timestamp.toIso8601String(),
        'tags': tags,
        'elements': elements.map((e) => e.toJson()).toList(),
        'backgroundColor': backgroundColor,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] ?? '',
        userId: json['userId'] ?? '',
        title: json['title'] ?? 'Untitled',
        timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : DateTime.now(),
        tags: List<String>.from(json['tags'] ?? []),
        elements: (json['elements'] as List<dynamic>?)
            ?.map((e) => JournalElement.fromJson(e))
            .toList() ?? [],
        backgroundColor: json['backgroundColor'],
      );

  // Factory for creating legacy text-only entries
  factory JournalEntry.fromLegacy({
    required String id,
    required String userId,
    required String title,
    required String content,
    required DateTime timestamp,
    required List<String> tags,
  }) => JournalEntry(
        id: id,
        userId: userId,
        title: title,
        timestamp: timestamp,
        tags: tags,
        elements: [
          JournalElement(
            id: 'legacy_text',
            type: ElementType.text,
            position: const Offset(20, 20),
            size: const Size(300, 200),
            content: content,
            textStyle: const TextStyle(fontSize: 16, color: Colors.black),
          ),
        ],
      );
}