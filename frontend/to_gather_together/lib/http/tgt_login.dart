import 'dart:io';

import 'package:dio/dio.dart';

// Dio에 대한 옵션 설정 및 객체 생성
var options = BaseOptions(baseUrl: 'http://211.57.200.6:5001/user');
var dio = Dio(options);

// 투개더 토큰으로 서버 로그인 시도
Future<dynamic> loginWithToken(String tgtAccessToken, String authType) async {
  tgtAccessToken = "Bearer $tgtAccessToken";
  var result = {
    'isLogin': false,
    'checkCode': 0,
  };
  try {
    dio.options.headers.addAll(<String, dynamic>{
      HttpHeaders.authorizationHeader: tgtAccessToken,
      'authType': authType,
    });
    var response = await dio.post(
      '/verify',
    );
    // 액세스 토큰으로 로그인 가능
    if (response.statusCode == 200) {
      result['isLogin'] = true;
      result['checkCode'] = response.data['check'];
    }
    return result;
  } catch (error) {
    return result;
  }
}

// 액세스 토큰 만료 시, 리프레시 토큰으로 액세스 토큰 재발급
Future<String> getAccessToken(String tgtRefreshToken) async {
  tgtRefreshToken = "Bearer $tgtRefreshToken";
  String newAccessToken = "";
  try {
    dio.options.headers.addAll(
        <String, String>{HttpHeaders.authorizationHeader: tgtRefreshToken}
    );
    Response response = await dio.post('/refresh');
    var responseData = response.data;
    // 리프레시 토큰으로 로그인 성공
    if (response.statusCode == 200) {
      newAccessToken = responseData['access_token'];
    } else if (response.statusCode == 401) {}
    return newAccessToken;
  } catch (error) {
    return "";
  }
}
