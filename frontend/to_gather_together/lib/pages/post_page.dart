import 'package:flutter/material.dart';
import 'package:to_gather_together/http/community.dart';
import 'package:to_gather_together/widgets/comment_input_widget.dart';
import 'package:to_gather_together/widgets/comments_view.dart';
import 'package:to_gather_together/widgets/comment_widget.dart';

class PostPage extends StatefulWidget {
  const PostPage({Key? key, required this.postId, required this.reloadPost})
      : super(key: key);

  final int postId;
  final Function(int) reloadPost;

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late String title = "";
  late String content = "";
  late String writer = "";
  late String regDate = "";
  late int likes = 0;
  late bool isLike = false;
  late List<dynamic> commentsData = [];
  bool postLoadFailure = false;
  bool likeLoadFailure = false;

  @override
  void initState() {
    super.initState();
    getPost();
    getLikes();
  }

  void getPost() async {
    var response;
    try {
      response = await viewPost(widget.postId);
      var postInfo = response[0];
      // response의 첫번째 요소는 게시글 정보
      // 두번째 요소는 댓글 정보 리스트
      setState(() {
        postLoadFailure = false;
        title = postInfo['title'];
        writer = postInfo['nickname'];
        content = postInfo['content'];
        regDate = postInfo['timeStamp'];
        likes = postInfo['likes'];
        commentsData = response[1];
      });
    } catch (error) {
      print("에러가 발생했습니다.\n$error");
      setState(() {
        postLoadFailure = true;
      });
    }
  }

  void getLikes() async {
    try {
      var response = await likeRequest(widget.postId, 'check');
      setState(() {
        likeLoadFailure = false;
        likes = response['likes'];
        isLike = response['islike'];
      });
    } catch (error) {
      print("에러가 발생했습니다.\n$error");
      setState(() {
        likeLoadFailure = true;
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
                      visible: !postLoadFailure,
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

                          // 작성자 및 작성 날짜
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
                              // 작성자와 작성 날짜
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
                                  ])
                            ],
                          ),

                          // 작성한 글 내용
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10, horizontal: 15),
                            child: Text(
                              content,
                              textAlign: TextAlign.start,
                              style: TextStyle(fontSize: 16),
                            ),
                          ),

                          // 좋아요 버튼
                          Container(
                            padding: EdgeInsets.all(5.0),
                            decoration: BoxDecoration(
                                color: isLike
                                    ? Colors.grey[300]
                                    : Colors.grey[100],
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0))),
                            child: InkWell(
                              onTap: () async {
                                // 좋아요 누르기
                                try {
                                  var response =
                                      await likeRequest(widget.postId, 'push');
                                  setState(() {
                                    likeLoadFailure = false;
                                    likes = response['likes'];
                                    isLike = response['islike'];
                                  });
                                  widget.reloadPost(widget.postId);
                                } catch (error) {
                                  print("에러가 발생했습니다.\n$error");
                                  setState(() {
                                    likeLoadFailure = true;
                                  });
                                }
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                      isLike
                                          ? Icons.favorite
                                          : Icons.favorite_outline,
                                      color: Colors.pink[300],
                                      size: 16.0,
                                      semanticLabel:
                                          'Text to announce in accessibility modes'),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Text('$likes')
                                ],
                              ),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.only(top: 10.0),
                            child: Divider(
                              height: 1,
                              thickness: 2,
                            ),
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
