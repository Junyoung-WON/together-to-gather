import 'package:flutter/material.dart';
import 'package:to_gather_together/models/comment.dart';
import 'package:to_gather_together/widgets/comment_widget.dart';

class CommentsViewWidget extends StatefulWidget {
  const CommentsViewWidget({Key? key, required this.commentsData})
      : super(key: key);

  final List<dynamic> commentsData;

  @override
  State<CommentsViewWidget> createState() => _CommentsViewWidgetState();
}

class _CommentsViewWidgetState extends State<CommentsViewWidget> {
  late List<Comment> comments = [];
  bool hasComments = false;

  @override
  void initState() {
    super.initState();
    createCommentsList();
  }

  @override
  void didUpdateWidget(covariant CommentsViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    createCommentsList();
    if (comments.isNotEmpty) {
      hasComments = true;
    }
  }

  void createCommentsList() {
    print(widget.commentsData);
    setState(() {
      comments = [];
      for (var comment in widget.commentsData) {
        comments.add(Comment(
          comment['comment_id'],
          comment['nickname'],
          comment['content'],
          comment['timeStamp'],
        ));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: hasComments,
      replacement: SizedBox(
        height: 300,
        child: Center(
          child: Text('아직 댓글이 없습니다!'),
        ),
      ),
      child: Column(
          children: comments.map((comment) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommentWidget(comment: comment),
            Divider(
              height: 1,
              thickness: 1,
              indent: 10,
              endIndent: 10,
            ),
          ],
        );
      }).toList()),
    );
  }
}
