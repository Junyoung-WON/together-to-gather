import 'package:flutter/material.dart';
import 'package:to_gather_together/pages/calendar/calendar.dart';
import 'package:to_gather_together/models/user_profile.dart';
import 'package:to_gather_together/pages/community/community_page.dart';
import 'package:to_gather_together/pages/my_page/my_page.dart';
import 'package:to_gather_together/pages/walking/walk_together.dart';
import 'package:to_gather_together/widgets/bottom_nav.dart';
import 'package:to_gather_together/pages/flea_market/flea_market.dart';

class MainPage extends StatefulWidget {
  final int initialPageIndex;
  const MainPage({super.key, this.initialPageIndex = 2});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage>
    with SingleTickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
        vsync: this, length: 5, initialIndex: widget.initialPageIndex);
    getUserProfile();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void goToTab(int index) {
    _controller.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TabBarView(
        controller: _controller,
        physics: BouncingScrollPhysics(),
        children: <Widget>[
          CommunityPage(goToTab: goToTab),
          FleaMarket(),
          PolylineMap(), //walk
          PhotoCalendar(), // 다섯 번째 탭 컨텐츠
          MyPage(), // 네 번째 탭 컨텐츠
        ],
      ),
      bottomNavigationBar: Bottom(
        controller: _controller,
        onPageSelected: (index) {
          _controller.animateTo(index);
        },
      ),
    );
  }
}

// late UserProfile userProfile = UserProfile(nickname: '', imageUrl: '');
