import 'package:flutter/material.dart';

class CommentWidget extends StatefulWidget {
  const CommentWidget({Key? key, required this.contentId, this.commentsData})
      : super(key: key);

  final int contentId;
  final dynamic commentsData;

  @override
  State<CommentWidget> createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  bool hasComments = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.commentsData != null) {
      hasComments = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 댓글을 출력시키는 위젯, 댓글이 없으면 댓글이 없다는 텍스트 출력
        Visibility(
          visible: hasComments,
          child: ListView(),
          replacement: Center(
            child: Text('아직 댓글이 없습니다!'),
          ),
        ),
        // 댓글을 입력할 수 있는 텍스트 필드
      ],
    );
  }
}
