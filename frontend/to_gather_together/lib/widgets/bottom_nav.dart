import 'package:flutter/material.dart';

class Bottom extends StatelessWidget {
  final TabController controller;
  final Function(int) onPageSelected;
  const Bottom({
    super.key,
    required this.controller,
    required this.onPageSelected, // 페이지 변경 콜백을 생성자를 통해 받습니다.
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color.fromRGBO(255, 253, 247, 1),
      child: Container(
        height: 80, // 바텀바의 높이를 70으로 변경
        child: TabBar(
          controller: controller,
          labelColor: Colors.orange,
          unselectedLabelColor: Colors.black,
          indicatorColor: Colors.transparent,
          labelStyle:
              TextStyle(fontFamily: "Gowun", fontWeight: FontWeight.bold),
          onTap: (index) {
            onPageSelected(index);
          },
          tabs: const <Widget>[
            Tab(
              icon: Icon(
                Icons.forum,
                size: 18,
              ),
              child: Text(
                '커뮤니티',
                style: TextStyle(fontSize: 9),
              ),
            ),
            Tab(
              icon: Icon(
                Icons.shopping_basket,
                size: 18,
              ),
              child: Text(
                '장터',
                style: TextStyle(fontSize: 9),
              ),
            ),
            Tab(
              icon: Icon(
                Icons.pets,
                size: 18,
              ),
              child: Text(
                '산책',
                style: TextStyle(fontSize: 9),
              ),
            ),
            Tab(
              icon: Icon(
                Icons.calendar_month_sharp,
                size: 18,
              ),
              child: Text(
                '달력',
                style: TextStyle(fontSize: 9),
              ),
            ),
            Tab(
              icon: Icon(
                Icons.info_outline,
                size: 18,
              ),
              child: Text(
                '마이페이지',
                style: TextStyle(fontSize: 9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
