import 'package:flutter/material.dart';

class FleaMarket extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('당근마켓'),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              // 검색 기능 구현
            },
          ),
          IconButton(
            icon: Icon(Icons.notifications_none),
            onPressed: () {
              // 알림 기능 구현
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: 10, // 실제 데이터의 갯수로 변경해야 함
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
    );
  }
}
