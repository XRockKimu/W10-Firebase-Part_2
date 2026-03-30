import '../../model/artist/comment.dart';

class CommentDto {
  static const String contentKey = 'content';
  static const String createdAtKey = 'createdAt';

  static Comment fromJson(String id, Map<String, dynamic> json) {
    return Comment(
      id: id,
      content: json[contentKey] ?? '',
      createdAt: DateTime.parse(json[createdAtKey] ?? DateTime.now().toIso8601String()),
    );
  }

  static Map<String, dynamic> toJson(Comment comment) {
    return {
      contentKey: comment.content,
      createdAtKey: comment.createdAt.toIso8601String(),
    };
  }
}
