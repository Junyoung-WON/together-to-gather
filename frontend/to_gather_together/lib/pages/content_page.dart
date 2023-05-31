import 'package:flutter/material.dart';

class ContentPage extends StatefulWidget {
  const ContentPage({Key? key, required this.contentId}) : super(key: key);

  final int contentId;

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
    '저는 돈가스 김밥과',
    '라면을 먹을래요.',
  ];
  String userNickname = "호두_1225";
  String regDate = "6월 1일";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _contentCount = _titleList.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleList[widget.contentId]),
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_circle,
                        size: 35,
                        ),
                      SizedBox(width: 10,),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userNickname,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold
                            ),
                            ),
                          Text(regDate),
                        ],
                      )
                    ],
                  )),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                    child: Text(
                      _contentsList[widget.contentId],
                      textAlign: TextAlign.start,
                    ),
                    )
            ],
          ),
        ),
      ),
    );
  }
}
