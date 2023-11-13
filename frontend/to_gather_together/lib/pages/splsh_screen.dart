import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:to_gather_together/pages/register/dog_info_page.dart';
import 'package:to_gather_together/pages/login_page.dart';
import 'package:to_gather_together/http/tgt_login.dart';
import 'package:to_gather_together/pages/main_page.dart';
import 'package:to_gather_together/pages/register/reg_profile_page.dart';

// 어플 시작 시 첫 로딩 화면(인트로 화면)
// 로고, 어플 이름
// 필요한 정보를 로드할 수 있음

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final String imageLogo = 'assets/images/togather_logo.png';
  static final storage = FlutterSecureStorage();
  String? accessToken = '';
  String? refreshToken = '';
  String? authType = '';
  bool isLogin = false;
  bool isLoginError = false;
  int checkCode = 0;

  @override
  void initState() {
    super.initState();
    // 비동기(async-await)로 flutter secure storage 정보를 불러오는 작업 수행
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tgtLogin();
    });

    // 2초 후 화면이동
    Timer(Duration(milliseconds: 2500), () {
      if (isLoginError) {
        exit(0);
      }

      // 로그인에 성공 시
      if (isLogin) {
        if (checkCode == 2) {
          // DB에 존재하는 사용자, 자동 로그인 진행
          print("로그인 토큰으로 로그인에 성공하였습니다. 잠시 후 메인페이지로 이동합니다.");
          // 로그인에 성공한 후 메인 페이지로 이동
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) => MainPage()), // Calendar 탭으로 이동
            (Route<dynamic> route) => false, // 모든 이전 페이지를 제거
          );
        } else {
          // DB에는 아직 없는(회원가입 절차 미완) 신규 사용자, 회원가입 진행
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: ((context) => GetDogInfoPage(
                        authType: authType!,
                      ))));
        }
        // else if (checkCode == 1) {
        //   // 프로필 사진 등록(회원가입 절차 마지막 단계)이 미완료된 회원
        //   print("사진 등록이 안된 사용자, 사진 업로드 화면으로 이동합니다.");
        //   Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //           builder: ((context) => RegProfilePage())));
        // }
      }
      // 로그인 실패 시
      else {
        // 토큰이 없거나(신규 사용자) 만료됨(기존 사용자), 토큰 발급을 위해 소셜 로그인 진행
        print("투개더 로그인에 실패하였습니다. 소셜 로그인을 진행합니다.");
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: ((context) => LoginPage())),
          (Route<dynamic> route) => false, // 모든 이전 라우트를 제거
        );
      }
    });
  }

  _tgtLogin() async {
    // await storage.deleteAll();  //테스트 용 코드

    // 투개더 액세스, 리프레시 토큰을 SecureStorage에서 불러옴
    accessToken = (await storage.read(key: 'access'));
    refreshToken = (await storage.read(key: 'refresh'));
    authType = (await storage.read(key: 'auth'));

    // 내부 저장소에 access token이 없는 경우 -> 새로운 사용자
    if (accessToken == null || accessToken!.isEmpty) {
      // 로그인 페이지로 이동
      setState(() {
        isLogin = false;
        checkCode = 0;
      });
    }
    // 내부 저장소에 access token이 있는 경우
    else {
      // 토큰으로 로그인 시도
      var result = await loginWithToken(accessToken!, authType!);
      // 로그인 결과에 따라 state 업데이트
      setState(() {
        isLogin = result['isLogin'];
        checkCode = result['checkCode'];
      });
      if (!isLogin) {
        // 액세스 토큰 만료, 리프레시 토큰으로 새로운 토큰 받기
        print("액세스 토큰이 만료, 리프레시 토큰으로 새로운 액세스 토큰 발급");
        accessToken = await getAccessToken(refreshToken!);
        if (accessToken!.isNotEmpty) {
          await storage.write(key: 'access', value: accessToken);
          result = await loginWithToken(accessToken!, authType!);
          setState(() {
            isLogin = result['isLogin'];
            checkCode = result['checkCode'];
          });
        }
        // 리프레시 토큰도 만료, 소셜 로그인 필요

        // print("로그인에 실패하였습니다. 네트워크 문제일 가능성이 높습니다.\n앱이 종료됩니다. 잠시 후 다시 시도해주세요.");
        // setState(() {
        //   isLoginError = true;
        // });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
              width: 150,
              child: Image.asset(
                imageLogo,
                fit: BoxFit.fitWidth,
              ),
            ),
            Text('내 아이와 함께, 투개더!')
          ]),
        ),
      ),
    );
  }
}
