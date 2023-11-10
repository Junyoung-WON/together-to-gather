import 'package:flutter/material.dart';
import 'package:to_gather_together/http/community.dart';

class CommentInputWidget extends StatefulWidget {
  CommentInputWidget({Key? key, required this.postId}) : super(key: key);

  final int postId;

  @override
  State<CommentInputWidget> createState() => _CommentInputWidgetState();
}

class _CommentInputWidgetState extends State<CommentInputWidget> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _commentController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: InputDecoration(
                hintText: '댓글을 입력하세요',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.send),
            onPressed: () async {
              // 댓글 전송 로직을 구현
              String content = _commentController.text;
              var response = await registerComment(widget.postId, content);
              if (response['check'] == 'success') {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('댓글을 등록했습니다!'),
                  duration: Duration(seconds: 4),
                ));
                _commentController.clear();
              } else if (response['check'] == 'error') {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('댓글 등록에 실패했습니다.\n잠시 후 다시 시도해주세요.'),
                  duration: Duration(seconds: 4),
                ));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('서버 에러가 발생했습니다.\n잠시 후 다시 시도해주세요.'),
                  duration: Duration(seconds: 4),
                ));
              }
            },
          ),
        ],
      ),
    );
  }
}
