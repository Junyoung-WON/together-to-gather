import 'package:flutter/material.dart';

class ContentPage extends StatefulWidget {
  const ContentPage({Key? key, required this.contentIdx}) : super(key: key);

  final int contentIdx;

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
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
    '테스트 중입니다.',
    '오늘 점심은',
    '뭐가 좋을까요?',
    '가성비 갑인',
    '김파사가 좋겠어요.',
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
        title: Text(_titleList[widget.contentIdx]),
        backgroundColor: Colors.white,
        ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Text(
                  _titleList[widget.contentIdx],
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
            
          ],
        ),
      ),
    );
  }
}
