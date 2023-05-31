import 'package:flutter/material.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final List<String> _titleList = ['첫번째 글입니다.', '두번째 글입니다.', '세번째 글입니다.'];
  final List<String> _contentsList = ['안녕하세요?', '게시글 내용입니다.', '커뮤니티 테스트 중입니다.'];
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
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(width: 2, color: Colors.black45),
              ),
            ),
            height: 80,
            child: Center(
              child: Text('커뮤니티'),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: ListView.builder(
                itemCount: _contentCount,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_titleList[index]),
                    subtitle: Text(_contentsList[index]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
