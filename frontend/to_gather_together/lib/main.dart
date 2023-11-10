import 'package:flutter/material.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:to_gather_together/pages/register/dog_info_page.dart';
import 'package:to_gather_together/pages/main_page.dart';
import 'package:to_gather_together/pages/register/reg_profile_page.dart';
import 'package:to_gather_together/pages/splsh_screen.dart';
import 'package:to_gather_together/pages/walking/star_rating_page.dart';
import 'package:to_gather_together/pages/walking/walk_together.dart';

// for test
import 'package:to_gather_together/pages/register/dog_info_page.dart';
import 'package:to_gather_together/pages/register/register_page.dart';

void main() {
  KakaoSdk.init(
    nativeAppKey: '46e40015e8e72eda888968a754148647',
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '투개더',
      // 테스트를 위해 home 속성을 변경하게 될 텐데, import할 패키지와 함께 잘 확인하고 정리해주시기 바랍니다.
      // home: GetDogInfoPage(),
      // home: RegisterPage(),
      // home: RegProfilePage(),
      home: SplashScreen(),
    );
  }
}
