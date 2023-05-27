import 'package:dio/dio.dart';
import 'dart:io';

/*
  반환할 Map의 구성
  {
    'login success' : (int)success code,    // 200(성공), 401(액세스 토큰 만료),
    'accessToken' : (String)access token,   // 리프레시 토큰으로 재발급받은 액세스 토큰
  }
 */
// 이렇게 할까 아니면
/*
  액세스 토큰 로그인 메소드 따로,
  액세스 토큰 만료 시 리프레시 토큰을 통한 액세스 토큰 재발급 매소드 따로 구현할까
 */
// 우선 따로 구현해보자

// Dio에 대한 옵션 설정 및 객체 생성
var options = BaseOptions(baseUrl: 'http://211.57.200.6:5000/user');
var dio = Dio(options);

// 투개더 토큰으로 서버 로그인 시도
Future<dynamic> loginWithToken(String tgtAccessToken, String authType) async {
  tgtAccessToken = "Bearer $tgtAccessToken";
  print(tgtAccessToken);
  var result = {
    'isLogin': false,
    'isExist': false,
  };
  try {
    print("투개더 토큰으로 투개더 서버 로그인 시도");
    dio.options.headers.addAll(<String, dynamic>{
      HttpHeaders.authorizationHeader: tgtAccessToken,
      'authType': authType,
    });
    var response = await dio.post(
      '/verify',
    );
    print('response status code: ${response.statusCode}');
    // 액세스 토큰으로 로그인 가능
    if (response.statusCode == 200) {
      print("투개더 로그인 성공");
      print(response.data);
      result['isLogin'] = true;
      result['isExist'] = response.data['check'];
      return result;
    }
    print("투개더 로그인 실패");
    print(response.data);
    return result;
  } catch (error) {
    print('투개더 로그인 실패');
    print(error.toString());
    return result;
  }
}

// 액세스 토큰 만료 시, 리프레시 토큰으로 액세스 토큰 재발급
Future<String> getAccessToken(String tgtRefreshToken) async {
  tgtRefreshToken = "Bearer $tgtRefreshToken";
  String newAccessToken = "";
  try {
    print("액세스 토큰 만료, 리프레시 토큰으로 토큰 재발급");
    dio.options.headers.addAll(
        <String, dynamic>{HttpHeaders.authorizationHeader: tgtRefreshToken});
    var response = await dio.post(
      '/refresh',
    );
    print('response status code: ${response.statusCode}');
    var responseData = response.data;
    print(responseData);
    // 리프레시 토큰으로 로그인 성공
    if (response.statusCode == 200) {
      print("액세스 토큰 재발급 성공");
      newAccessToken = responseData['access_token'];
    } else if (response.statusCode == 401) {
      print("리프레시 토큰 만료, 액세스 토큰 재발급 실패");
    }
    return newAccessToken;
  } catch (error) {
    print("액세스 토큰 재발급 실패");
    print(error.toString());
    return "";
  }
}
