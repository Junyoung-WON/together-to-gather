import 'package:flutter/material.dart';
import 'package:to_gather_together/models/comment.dart';

class CommentWidget extends StatefulWidget {
  const CommentWidget({Key? key, required this.comment}) : super(key: key);

  final Comment comment;

  @override
  State<CommentWidget> createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.all(Radius.circular(10.0))
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 프로필 사진과 이름
                  Text(
                    widget.comment.user,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
            
                  // 댓글 내용
                  Text(
                    widget.comment.content,
                    style: TextStyle(fontSize: 12),
                  ),
            
                  // 등록 시간과 좋아요 개수
                  Text(
                    widget.comment.regDate,
                    style: TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
