import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// 액세스 토큰을 내부 저장소에서 꺼내오는 함수
Future<List<String?>> getTgtToken() async {
  var storage = FlutterSecureStorage();
  String? accessToken = await storage.read(key: 'access');
  String? authType = await storage.read(key: 'auth');
  // print(accessToken);
  return <String?>[accessToken, authType];
}

// Dio에 대한 옵션 설정 및 객체 생성 함수
Future<Dio?> initDio() async {
  List results = await getTgtToken() as List<String>;
  String? accessToken = results[0] as String;
  String? authType = results[1] as String;
  if (accessToken.isNotEmpty && authType.isNotEmpty) {
    var options = BaseOptions(
      baseUrl: 'http://211.57.200.6:5001',
      headers: {
        HttpHeaders.authorizationHeader: 'Bearer $accessToken',
        'authType': authType
      },
      // connectTimeout: 5000,
      // receiveTimeout: 3000,
    );
    return Dio(options);
  } else {
    print('error : null access token');
    return null;
  }
}
