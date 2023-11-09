import 'package:flutter/material.dart';
import 'package:to_gather_together/widgets/comment.dart';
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
    // TODO: implement initState
    super.initState();
    createCommentsList();
  }

  @override
  void didUpdateWidget(covariant CommentsViewWidget oldWidget) {
    // TODO: implement didUpdateWidget
    super.didUpdateWidget(oldWidget);
    createCommentsList();
    if (comments.isNotEmpty) {
      hasComments = true;
    }
  }

  void createCommentsList() {
    print(widget.commentsData);
    setState(() {
      for (var comment in widget.commentsData) {
        comments.add(Comment(
          comment['comment_id'],
          comment['nickname'],
          comment['content'],
          comment['timeStamp'],
        ));
      }
      print(comments);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 댓글을 출력시키는 위젯, 댓글이 없으면 댓글이 없다는 텍스트 출력
        Visibility(
          visible: hasComments,
          replacement: Center(
            child: Text('아직 댓글이 없습니다!'),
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
        ),
      ],
    );
  }
}
