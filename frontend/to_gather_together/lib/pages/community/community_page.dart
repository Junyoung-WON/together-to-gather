import 'package:flutter/material.dart';
import 'package:to_gather_together/http/community_req.dart';
import 'package:to_gather_together/pages/community/post_page.dart';
import 'package:to_gather_together/pages/community/write_post.dart';
import 'package:to_gather_together/models/post.dart';
import 'package:to_gather_together/models/user_profile.dart' as user;

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key, required this.goToTab});

  final Function(int) goToTab;

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  int _lastPostId = 0;
  late List<Post> _posts = [];

  @override
  void initState() {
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
    if (response.length > 0) {
      // 데이터 가져오기가 완료되면, 리스트에 새 데이터를 추가합니다.
      setState(() {
        _posts.addAll(List<Post>.generate(
            response.length, (index) => Post.fromJson(response[index])));
        _lastPostId = _posts.last.postId;
      });
      setState(() {
        _isLoading = false;
      });
    }
  }

  void reloadPost(int postId) async {
    var response = await viewPost(postId);
    print(response);
    _posts.asMap().forEach((index, post) {
      if (post.postId == response[0]['post_id']) {
        print('find it!');
        setState(() {
          _posts[index] = Post.fromJson(response[0]);
        });
      }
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
              // 마이페이지로 이동
              widget.goToTab(4);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                user.userProfile.imageBytes.isEmpty
                    ? CircularProgressIndicator()
                    : CircleAvatar(
                        backgroundImage:
                            MemoryImage(user.userProfile.imageBytes),
                        backgroundColor: Colors.black26,
                        onBackgroundImageError: (exception, stackTrace) {
                          print(exception);
                          print(stackTrace);
                        },
                        radius: 16,
                      ),
                SizedBox(width: 8), // 여백
                Text(
                  user.userProfile.nickname,
                  style: TextStyle(
                      fontFamily: "Gowun",
                      color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(width: 16), // 공백
        ],
        title: Text(
          '커뮤니티',
        ),
        centerTitle: true,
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
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _posts[index].content,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.favorite,
                              color: Colors.pink[300],
                              size: 16.0,
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text('${_posts[index].likes}')
                          ],
                        )
                      ],
                    ),
                    onTap: () {
                      // 클릭 시 해당 게시글 페이지로 이동
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: ((context) => PostPage(
                                    postId: _posts[index].postId,
                                    reloadPost: reloadPost,
                                  ))));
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
        backgroundColor: Colors.orange,
      ),
    );
  }
}
