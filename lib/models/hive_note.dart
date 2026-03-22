// lib/models/hive_note.dart

class HiveNote {
  final String id;
  final String title;
  final String content;
  final String categoryId;
  final bool isPinned;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  HiveNote({
    required this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.isPinned = false,
    this.tags = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  HiveNote copyWith({
    String? id,
    String? title,
    String? content,
    String? categoryId,
    bool? isPinned,
    List<String>? tags,
    DateTime? updatedAt,
  }) {
    return HiveNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      categoryId: categoryId ?? this.categoryId,
      isPinned: isPinned ?? this.isPinned,
      tags: tags ?? this.tags,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'categoryId': categoryId,
        'isPinned': isPinned,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory HiveNote.fromMap(Map<String, dynamic> map) => HiveNote(
        id: map['id'],
        title: map['title'],
        content: map['content'],
        categoryId: map['categoryId'],
        isPinned: map['isPinned'] ?? false,
        tags: List<String>.from(map['tags'] ?? []),
        createdAt: DateTime.parse(map['createdAt']),
        updatedAt: DateTime.parse(map['updatedAt']),
      );
}
