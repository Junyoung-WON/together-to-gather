import 'package:flutter/material.dart';

class FleaMarket extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('플리마켓', style: TextStyle(color: Colors.black)),
      ),
      body: ListView.builder(
        itemCount: 15, // 실제 데이터의 갯수로 변경해야 함
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(Icons.image), // 실제 이미지로 교체해야 함
            title: Text('상품명 $index'),
            subtitle: Text('상세 정보'),
            trailing: Text('${index + 1}만원'),
            onTap: () {
              // 상품 상세 페이지로 이동
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 글 추가 페이지 또는 다이얼로그로 이동
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
