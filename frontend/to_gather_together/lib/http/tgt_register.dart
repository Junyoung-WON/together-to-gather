import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// 액세스 토큰을 내부 저장소에서 꺼내오는 함수
Future<String?> getTgtToken() async {
  var storage = FlutterSecureStorage();
  String? accessToken = await storage.read(key: 'access');
  print(accessToken);
  return accessToken;
}

// 액세스 토큰을 내부 저장소에서 꺼내오는 함수
Future<String?> getAuthType() async {
  var storage = FlutterSecureStorage();
  String? authType = await storage.read(key: 'auth');
  print(authType);
  return authType;
}

// Dio에 대한 옵션 설정 및 객체 생성 함수
Future<Dio?> initDio() async {
  String? accessToken = await getTgtToken() as String;
  String? authType = await getAuthType() as String;
  if (accessToken.isNotEmpty) {
    var options = BaseOptions(
      baseUrl: 'http://211.57.200.6:5000',
      headers: {
        HttpHeaders.authorizationHeader: 'Bearer $accessToken',
        'autyType' : authType
        },
      connectTimeout: 5000,
      receiveTimeout: 3000,
    );
    return Dio(options);
  } else {
    print('error : null access token');
    return null;
  }
}

// 동물등록번호와 사용자 정보를 투개더 서버로 보내 반려견 정보를 가져옴
Future<dynamic> getAnimalInfoReq(String regNo, String ownerName) async {
  // String serviceKey =
  //     'YA+ukx3XZMaIWy4wjnEJIdCj94eQtJdQIjz4SO95oT1ScO8eyBJVQIxvZZvBf07rQPMIsVeT1knarShG9t0pTA==';

  var dio = await initDio();

  var response = await dio!.post('/dogcheck', data: {
    // 동물 등록 번호
    'dog_reg_no': regNo,
    // 소유자 이름
    'owner_nm': ownerName,
  });

  print('status code : ${response.statusCode}');
  // 동물 등록 조회 성공 시
  if (response.statusCode == 200) {
    // var body = json.decode(response.data);
    // dio 라이브러리는 http와 다르게 json.decode를 해줄 필요가 없음
    var data = response.data;
    print('response.data : $data');
    return data;
  }
  return null;
}

// post, /dogreg