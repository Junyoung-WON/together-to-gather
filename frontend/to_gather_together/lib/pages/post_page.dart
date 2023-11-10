import 'package:flutter/material.dart';
import 'package:to_gather_together/http/community.dart';
import 'package:to_gather_together/widgets/comment_input_widget.dart';
import 'package:to_gather_together/widgets/comments_view.dart';
import 'package:to_gather_together/widgets/comment_widget.dart';

class PostPage extends StatefulWidget {
  const PostPage({Key? key, required this.postId}) : super(key: key);

  final int postId;

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late String title = "";
  late String content = "";
  late String writer = "";
  late String regDate = "";
  late List<dynamic> commentsData = [];
  bool loadFailure = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadFailure = false;
    getPost();
  }

  void getPost() async {
    var response;
    try {
      response = await viewPost(widget.postId);
      var postInfo = response[0];
      // response의 첫번째 요소는 게시글 정보
      // 두번째 요소는 댓글 정보 리스트
      setState(() {
        title = postInfo['title'];
        writer = postInfo['nickname'];
        content = postInfo['content'];
        regDate = postInfo['timeStamp'];
        commentsData = response[1];
        // print(commentsData);
      });
    } catch (error) {
      print("에러가 발생했습니다.\n$error");
      setState(() {
        loadFailure = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          foregroundColor: Colors.black,
          backgroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
                    child: Visibility(
                      visible: !loadFailure,
                      replacement: Center(
                          child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const <Widget>[
                          Text(
                            "게시물을 조회할 수 없습니다!",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "게시물이 삭제되었거나 존재하지 않는 게시물입니다.",
                            style: TextStyle(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 제목
    
                          // 작성자 및 작성일자
                          Row(
                            children: [
                              // 프로필 이미지
                              Icon(
                                Icons.account_circle,
                                size: 35,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    writer,
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    regDate,
                                    style: TextStyle(
                                        fontSize: 10,
                                    ),
                                  ),
                                ]
                              )
                            ],
                          ),
    
                          // 작성한 글 내용
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10, horizontal: 15),
                            child: Text(
                              content,
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 16
                              ),
                              ),
                          ),
    
                          // 좋아요 버튼
                          
                          Divider(
                            height: 1,
                            thickness: 2,
                          ),
                          // 댓글 내용
                          CommentsViewWidget(commentsData: commentsData)
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              CommentInputWidget(postId: widget.postId, reloadPost: getPost)
            ],
          ),
        ),
        resizeToAvoidBottomInset: true,
      ),
    );
  }
}
