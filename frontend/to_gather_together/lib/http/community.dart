import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// 액세스 토큰을 내부 저장소에서 꺼내오는 함수
Future<List<String?>> getTgtToken() async {
  var storage = FlutterSecureStorage();
  String? accessToken = await storage.read(key: 'access');
  String? authType = await storage.read(key: 'auth');
  print(accessToken);
  print(authType);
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

// 게시물을 로딩하기 위한 요청(무한스크롤)
Future<dynamic> getPosts(int postId, [String? search]) async {
  var dio = await initDio();

  // 게시물 조회 get 요청
  var response = await dio!.get('/community/get_post',
      queryParameters: {'post_id': postId, 'search': search});

  print('status code : ${response.statusCode}');
  // 게시물 조회 성공 시
  var data = response.data;
  print('response.data : $data');
  if (response.statusCode == 200) {
    return data;
  }
  return null;
}

// 선택한 게시물 조회
Future<dynamic> viewPost(int postId) async {
  var dio = await initDio();

  // 선택한 게시물 조회 post 요청
  var response = await dio!.post('/community/view_post', data: {
    'post_id': postId,
  });

  print('status code : ${response.statusCode}');
  var data = response.data;
  if (response.statusCode == 200) {
    print("게시물 조회 성공");
    print('response.data : $data');
    // [{게시글}, [{댓글1}, {댓글2}]] 형태
  } else if (response.statusCode == 400) {
    // 삭제되거나 없는 게시물을 조회 시 Exception 발생
    throw Exception("게시물 조회 실패");
  } else {
    // 그 외의 서버 에러 발생 시
    throw Exception("서버 에러 발생");
  }
  return data;
}

// 작성한 게시물 등록
Future<dynamic> uploadPost(String title, String content) async {
  var dio = await initDio();

  // 게시물 조회 get 요청
  var response = await dio!
      .post('/community/posting', data: {'title': title, 'content': content});

  print('status code : ${response.statusCode}');
  var data = response.data;
  print('response.data : $data');
  //{'check': 'success'} 또는 {'check': 'error'}
  if (response.statusCode == 200) {
    // 정상적인 요청이 수행되면 응답을 반환
    return data;
  }
  return null;
}

// 작성한 댓글 등록
Future<dynamic> registerComment(int postId, String content) async {
  var dio = await initDio();

  // 게시물 조회 get 요청
  var response = await dio!.post('/community/commenting',
      data: {'post_id': postId, 'content': content});

  print('status code : ${response.statusCode}');
  var data = response.data;
  print('response.data : $data');
  if (response.statusCode == 200) {
    // 정상적인 요청이 수행되면 응답을 반환
    return data;
  }
  return null;
}
