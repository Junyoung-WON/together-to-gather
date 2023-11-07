import 'package:flutter/material.dart';
import 'package:to_gather_together/pages/flea_market/product_registration.dart';

import 'package:to_gather_together/pages/walking/walk_together.dart';
import 'package:to_gather_together/widgets/bottom_nav.dart';
import 'package:to_gather_together/pages/flea_market/flea_market.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late TabController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: "test",
        home: DefaultTabController(
            length: 5,
            child: Scaffold(
              body: TabBarView(
                  physics: NeverScrollableScrollPhysics(),
                  children: <Widget>[
                    Container(),
                    FleaMarket(),
                    PolylineMap(), //walk
                    ProductRegistration(),
                    Container()
                  ]),
              bottomNavigationBar: Bottom(),
            )));
  }
}
