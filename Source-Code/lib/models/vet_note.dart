class VetNote {
  final String id;
  final String petId;
  final DateTime createdAt;
  final String author;
  final String content;
  final bool isPrivate;
  final List<String> tags;

  const VetNote({
    required this.id,
    required this.petId,
    required this.createdAt,
    required this.author,
    required this.content,
    this.isPrivate = false,
    this.tags = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'createdAt': createdAt.toIso8601String(),
        'author': author,
        'content': content,
        'isPrivate': isPrivate,
        'tags': tags,
      };

  factory VetNote.fromJson(Map<String, dynamic> json) => VetNote(
        id: json['id'] as String,
        petId: json['petId'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        author: json['author'] as String,
        content: json['content'] as String,
        isPrivate: (json['isPrivate'] as bool?) ?? false,
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
      );
}
