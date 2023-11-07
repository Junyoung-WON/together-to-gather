import 'dart:io';

import 'package:flutter/material.dart';
import 'package:to_gather_together/pages/content_page.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final List<String> _titleList = [
    '첫번째 글입니다.',
    '두번째 글입니다.',
    '세번째 글입니다.',
    '네번째 글입니다.',
    '다섯번째 글입니다.',
    '여섯번째 글입니다.',
    '일곱번째 글입니다.',
    '여덟번째 글입니다.',
    '아홉번째 글입니다.',
    '열번째 글입니다.',
  ];
  final List<String> _contentsList = [
    '안녕하세요?',
    '게시글 내용입니다.',
    '커뮤니티 페이지',
    '테스트 중입니다. 정말 긴 내용을가지고 있다고가정한다면 어떻게 될까요??',
    '오늘 점심은',
    '뭐가 좋을까요?',
    '가성비 갑인',
    '김파사가 좋겠어요.',
    '저는 돈가스 김밥과',
    '라면을 먹을래요.',
  ];
  int _contentCount = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _contentCount = _titleList.length;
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
                    backgroundImage: AssetImage('assets/images/togather_logo.png'),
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
          // Icon(Icons.search)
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
          // Container(
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     border: Border(
          //       bottom: BorderSide(width: 2, color: Colors.black45),
          //     ),
          //   ),
          //   height: 80,
          //   child: Center(
          //     child: Text(
          //       '커뮤니티',
          //       style: TextStyle(
          //         fontSize: 24,
          //         fontWeight: FontWeight.bold,
          //       ),
          //     ),
          //   ),
          // ),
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
              itemCount: _contentCount,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_titleList[index]),
                  subtitle: Text(
                    _contentsList[index],
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    ),
                  onTap: () {
                    // 클릭 시 해당 게시글 페이지로 이동
                    Navigator.push(context, MaterialPageRoute(builder: ((context) => ContentPage(contentId:index))));
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: Icon(Icons.edit),
        ),
    );
  }
}
