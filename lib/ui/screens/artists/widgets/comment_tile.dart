import 'package:flutter/material.dart';
import '../../../../model/artist/comment.dart';

class CommentTile extends StatelessWidget {
  final Comment comment;

  const CommentTile({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(comment.content),
        subtitle: Text(comment.createdAt.toString().split('.')[0]),
        leading: const Icon(Icons.comment),
      ),
    );
  }
}
