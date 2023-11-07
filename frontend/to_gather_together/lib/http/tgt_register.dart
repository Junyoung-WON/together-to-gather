import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// 액세스 토큰을 내부 저장소에서 꺼내오는 함수
Future<String?> getTgtToken() async {
  var storage = FlutterSecureStorage();
  String? accessToken = await storage.read(key: 'access');
  // print(accessToken);
  return accessToken;
}

// 액세스 토큰을 내부 저장소에서 꺼내오는 함수
Future<String?> getAuthType() async {
  var storage = FlutterSecureStorage();
  String? authType = await storage.read(key: 'auth');
  // print(authType);
  return authType;
}

// Dio에 대한 옵션 설정 및 객체 생성 함수
Future<Dio?> initDio() async {
  String? accessToken = await getTgtToken() as String;
  String? authType = await getAuthType() as String;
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

// 동물등록번호와 사용자 정보를 투개더 서버로 보내 반려견 정보를 가져옴
Future<dynamic> getAnimalInfoReq(String regNo, String ownerName) async {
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

// 동물 정보를 서버로 보냄
Future<dynamic> sendDogRegInfo(dynamic regInfo) async {
  var dio = await initDio();

  // for test
  // print('${regInfo['dogRegNo']} : ${regInfo['dogRegNo'].runtimeType}');
  // print('${regInfo['dogNm']} : ${regInfo['dogNm'].runtimeType}');
  // print('${regInfo['sexNm']} : ${regInfo['sexNm'].runtimeType}');
  // print('${regInfo['kindNm']} : ${regInfo['kindNm'].runtimeType}');
  // print('${regInfo['size']} : ${regInfo['size'].runtimeType}');
  // print('${regInfo['age']} : ${regInfo['age'].runtimeType}');
  // print('${regInfo['personality']} : ${regInfo['personality'].runtimeType}');

  var response = await dio!.post('/dogreg', data: {
    // 동물 등록 번호
    'dogRegNo': regInfo['dogRegNo'],
    // 강아지 이름
    'dogNm': regInfo['dogNm'],
    // 강아지 성별
    'sexNm': regInfo['sexNm'],
    // 견종
    'kindNm': regInfo['kindNm'],
    // 크기
    'size': regInfo['size'],
    // 나이
    'age': regInfo['age'],
    // 성격 리스트
    'personality': regInfo['personality'],
  });

  print('status code : ${response.statusCode}');
  // 동물 등록 조회 성공 시
  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    return data;
  }
  return null;
}

// 프로필 사진(반려견 사진)을 서버로 업로드, 객체 감지로 강아지인지 판별받아 true / false 리턴
Future<dynamic> sendProfileImage(dynamic imageFile) async {
  var dio = await initDio();
  try {
    dio!.options.contentType = 'multipart/form-data';
    dio.options.maxRedirects.isFinite;

    var response = await dio.post(
      '/profileSet',
      data: imageFile,
    );
    print('성공적으로 업로드했습니다');
    return response.data;
  } catch (error) {
    print('이미지 업로드에 실패하였습니다.');
    print(error);
  }
}
