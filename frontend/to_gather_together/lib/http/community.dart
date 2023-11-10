import 'dart:convert';

import 'package:to_gather_together/http/set_dio.dart';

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

// 사용자의 닉네임과 프로필 사진을 불러오기
Future<dynamic> getProfile() async {
  var dio = await initDio();

  // 프로필 정보 요청
  var response = await dio!.get('/community/get_profile');

  print('status code : ${response.statusCode}');
  var data = response.data;
  // print('response.data : $data');
  // 정상적인 요청이 수행되면
  if (response.statusCode == 200) {
    return data;
  }
  return null;
}

Future<dynamic> likeRequest(int postId, String type) async {
  var dio = await initDio();

  // 좋아요 조회(check) 또는 누르기(push) 요청 보내기
  var response = await dio!
      .post('/community/push_like', data: {"post_id": postId, "type": type});

  print('status code : ${response.statusCode}');
  var data = response.data;
  print('response.data : $data');
  // "islike": true/false(사용자가 좋아요를 누른 상태)
  // "likes": 1(개수)
  
  // 정상적인 요청이 수행되면
  if (response.statusCode == 200) {
    print("좋아요 조회 성공");
  } else if (response.statusCode == 400) {
    throw Exception("좋아요 조회 실패");
  }
  return data;
}
