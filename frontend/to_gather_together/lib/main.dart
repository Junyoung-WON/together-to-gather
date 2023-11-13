import 'package:flutter/material.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:to_gather_together/pages/calendar/calendar.dart';
import 'package:to_gather_together/pages/flea_market/flea_market.dart';
import 'package:to_gather_together/pages/my_page/my_page.dart';
import 'package:to_gather_together/pages/register/dog_info_page.dart';
import 'package:to_gather_together/pages/main_page.dart';
import 'package:to_gather_together/pages/register/reg_profile_page.dart';
import 'package:to_gather_together/pages/splsh_screen.dart';
import 'package:to_gather_together/pages/walking/star_rating_page.dart';
import 'package:to_gather_together/pages/walking/walk_together.dart';
import 'package:to_gather_together/pages/register/dog_info_page.dart';
import 'package:to_gather_together/pages/register/register_page.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  KakaoSdk.init(
    nativeAppKey: '46e40015e8e72eda888968a754148647',
  );
  await initializeDateFormatting();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '투개더',
      theme: ThemeData(
        fontFamily: "Bori",
        scaffoldBackgroundColor: Color.fromRGBO(255, 253, 247, 1),
        appBarTheme: AppBarTheme(
          elevation: 0,
          color: Color.fromRGBO(255, 253, 247, 1),
          titleTextStyle: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          iconTheme: IconThemeData(color: Colors.black),
        ),
      ),
      home: SplashScreen(),
    );
  }
}
