import 'package:flutter_naver_login/flutter_naver_login.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:dio/dio.dart';
import 'dart:io';

enum LoginPlatform {
  kakao,
  naver,
  // apple,
  // google,
  // facebook,
  none, // logout
}

// 카카오 소셜 로그인 : 로그인 성공 시 카카오톡의 인증 토큰을 발급받음
Future<dynamic> signInWithKakao() async {
  try {
    // 카카오톡 앱 설치 유무 확인
    bool installed = await isKakaoTalkInstalled();
    // 앱이 설치되어 있다면 어플을 통해 로그인, 아니라면 웹으로 로그인하여 인증 토큰 받기
    OAuthToken token = installed
        ? await UserApi.instance.loginWithKakaoTalk()
        : await UserApi.instance.loginWithKakaoAccount();
    print('token : $token');

    // Dio 옵션 설정
    var options = BaseOptions(
      headers: {
        HttpHeaders.authorizationHeader: token.accessToken,
      },
    );
    var dio = Dio(options);

    // 투개더 서버에 카카오 인증 토큰 전달
    const String kakaoOauthUrl = 'http://211.57.200.6:5001/user/kakao_oauth';
    var response = await dio.post(
      kakaoOauthUrl,
    );
    print('response status code: ${response.statusCode}');
    print("카카오 로그인으로 인증 성공");
    print(response.data);
    var responseList = response.data;
    return responseList;
  } catch (error) {
    print('카카오 로그인 인증 실패');
    print(error.toString());
    return null;
  }
}

// 네이버 소셜 로그인
Future<dynamic> signInWithNaver() async {
  try {
    final NaverLoginResult result = await FlutterNaverLogin.logIn();
    NaverAccessToken token = await FlutterNaverLogin.currentAccessToken;

    if (result.status == NaverLoginStatus.loggedIn) {
      print('accessToken = ${token.accessToken}');
      print('expireTime = ${token.expiresAt}');
      print('refreshToken = ${token.refreshToken}');
      print('tokenType = ${token.tokenType}');
      print('\nid = ${result.account.id}');
      print('email = ${result.account.email}');
      print('name = ${result.account.name}');

      var options = BaseOptions(
        headers: {
          HttpHeaders.authorizationHeader: token.accessToken,
        },
      );
      var dio = Dio(options);
      const String naverOauthUrl = 'http://211.57.200.6:5001/user/naver_oauth';
      var response = await dio.post(
        naverOauthUrl,
      );
      print('response status code: ${response.statusCode}');
      print(response.data);
      var responseList = response.data;
      return responseList;
    }
    return null;
  } catch (error) {
    print('네이버 로그인 실패');
    print(error.toString());
    return null;
  }
}
