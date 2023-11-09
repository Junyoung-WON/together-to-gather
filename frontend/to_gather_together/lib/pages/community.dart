import 'dart:io';

import 'package:flutter/material.dart';
import 'package:to_gather_together/http/community.dart';
import 'package:to_gather_together/pages/post_page.dart';
import 'package:to_gather_together/pages/write_post.dart';

class PostTile {
  int postId;
  String title;
  String writer;
  String content;
  String timeStamp;
  String userId;
  int likes;

  PostTile(this.postId, this.title, this.writer, this.content, this.timeStamp,
      this.userId, this.likes);
}

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final ScrollController _scrollController = ScrollController();
  static const int _postCount = 20;
  bool _isLoading = false;
  int _lastPostId = 0;
  late List<PostTile> _posts;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _posts = [];
    _lastPostId = 0;
    _loadMorePosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // 스크롤이 거의 끝에 도달했고, 현재 로딩 중이 아닐 때 새로운 데이터를 로드합니다.
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent &&
        !_isLoading) {
      _loadMorePosts();
    }
  }

  Future<void> _loadMorePosts() async {
    setState(() {
      _isLoading = true;
    });

    // 여기서 서버로부터 데이터를 비동기적으로 가져오는 로직을 구현합니다.
    var response = await getPosts(_lastPostId);

    // 데이터 가져오기가 완료되면, 리스트에 새 데이터를 추가합니다.
    setState(() {
      _posts.addAll(List<PostTile>.generate(
          response.length,
          (index) => PostTile(
              response[index]['post_id'],
              response[index]['title'],
              response[index]['writer'],
              response[index]['content'],
              response[index]['timeStamp'],
              response[index]['user_id'],
              response[index]['likes'])));
      _isLoading = false;
      _lastPostId = _posts.last.postId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          InkWell(
            onTap: () {
              // 마이페이지로 이동하는 로직을 추후에 구현
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (context) => MyPage()),
              // );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const <Widget>[
                CircleAvatar(
                  backgroundImage:
                      AssetImage('assets/images/togather_logo.png'),
                  backgroundColor: Colors.black45,
                  radius: 16, // Adjust the size
                ),
                SizedBox(width: 8), // For spacing
                Text('닉네임'),
              ],
            ),
          ),
          SizedBox(width: 16), // For spacing
          // IconButton(onPressed: () {}, icon: Icon(Icons.search)),
        ],
        title: Text(
          '커뮤니티',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              separatorBuilder: (context, index) {
                return Divider(
                  height: 1,
                  thickness: 1.5,
                  indent: 10,
                  endIndent: 10,
                );
              },
              controller: _scrollController,
              itemCount: _posts.length,
              itemBuilder: (context, index) {
                if (index < _posts.length) {
                  return ListTile(
                    title: Text(_posts[index].title),
                    subtitle: Text(
                      _posts[index].content,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    onTap: () {
                      // 클릭 시 해당 게시글 페이지로 이동
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: ((context) =>
                                  PostPage(postId: _posts[index].postId))));
                    },
                  );
                } else if (_isLoading) {
                  // 마지막 아이템에 로딩 인디케이터를 표시합니다.
                  return Center(
                    child: CircularProgressIndicator(),
                  );
                } else {
                  return Container();
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context,
              MaterialPageRoute(builder: ((context) => WritePostPage())));
        },
        child: Icon(Icons.edit),
      ),
    );
  }
}
