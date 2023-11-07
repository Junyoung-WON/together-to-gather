import 'package:flutter/material.dart';

class FleaMarket extends StatelessWidget {
  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.local_dining),
              title: Text('사료'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: Icon(Icons.cookie),
              title: Text('간식'),
              onTap: () {
                Navigator.of(context).pop();
                // 가전/클래스 선택 시 수행할 작업
              },
            ),
            ListTile(
              leading: Icon(Icons.local_hospital_outlined),
              title: Text('건강/관리'),
              onTap: () {
                Navigator.of(context).pop();
                // 노스노트 선택 시 수행할 작업
              },
            ),
            ListTile(
              leading: Icon(Icons.house),
              title: Text('산책'),
              onTap: () {
                Navigator.of(context).pop();
                // 부동산 선택 시 수행할 작업
              },
            ),
            ListTile(
              leading: Icon(Icons.bubble_chart),
              title: Text('미용/목욕'),
              onTap: () {
                Navigator.of(context).pop();
                // 중고차 선택 시 수행할 작업
              },
            ),
            ListTile(
              leading: Icon(Icons.smart_toy_outlined),
              title: Text('장난감'),
              onTap: () {
                Navigator.of(context).pop();
                // 중고차 선택 시 수행할 작업
              },
            ),
            ListTile(
              leading: Icon(Icons.eco),
              title: Text('배변'),
              onTap: () {
                Navigator.of(context).pop();
                // 중고차 선택 시 수행할 작업
              },
            ),
            ListTile(
              leading: Icon(Icons.more_horiz),
              title: Text('기타'),
              onTap: () {
                Navigator.of(context).pop();
                // 중고차 선택 시 수행할 작업
              },
            ),
          ],
        );
      },
      shape: RoundedRectangleBorder(
        // 모서리가 둥근 테두리 설정
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      clipBehavior: Clip.antiAlias, // 테두리를 넘어서는 내용을 잘라냄
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('플리마켓', style: TextStyle(color: Colors.black)),
      ),
      body: ListView.separated(
        separatorBuilder: (context, index) {
          return Divider(
            height: 1,
            thickness: 1.5,
            indent: 10,
            endIndent: 10,
          );
        },
        itemCount: 15,
        itemBuilder: (context, index) {
          // 실제 데이터 모델을 사용하여 리스트 타일을 구성하세요.
          return ListTile(
            leading: Icon(Icons.image), // 여기에 실제 이미지 위젯을 사용하세요.
            title: Text('상품명 $index'), // 데이터에 따라 변경
            subtitle: Text('상세 정보'), // 데이터에 따라 변경
            trailing: Text('${index + 1}만원'), // 데이터에 따라 변경
            onTap: () {
              // TODO: 상품 상세 페이지로 이동하는 로직을 추가하세요.
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // 여기에 _showBottomSheet 함수를 호출하여 BottomSheet를 표시합니다.
          _showBottomSheet(context);
        },
        icon: Icon(Icons.add), // 버튼에 표시될 아이콘
        label: Text('글쓰기'), // 버튼 옆에 표시될 텍스트
        backgroundColor: Colors.orange,
      ),
    );
  }
}
