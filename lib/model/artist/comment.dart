class Comment {
  final String id;
  final String content;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.content,
    required this.createdAt,
  });

  @override
  String toString() {
    return 'Comment(id: $id, content: $content, createdAt: $createdAt)';
  }
}
