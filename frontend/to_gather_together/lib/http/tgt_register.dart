import 'package:dio/dio.dart';
// import 'dart:io';

// Dio에 대한 옵션 설정 및 객체 생성
var options = BaseOptions(
  baseUrl: 'http://211.57.200.6:5000',
  connectTimeout: 5000,
  receiveTimeout: 3000,
);
var dio = Dio(options);

// 동물등록번호와 사용자 정보를 투개더 서버로 보내 반려견 정보를 가져옴
Future<dynamic> getAnimalInfoReq(
    String regNo, String ownerName, String ownerBirth) async {
  // String serviceKey =
  //     'YA+ukx3XZMaIWy4wjnEJIdCj94eQtJdQIjz4SO95oT1ScO8eyBJVQIxvZZvBf07rQPMIsVeT1knarShG9t0pTA==';

  var response =
      await dio.get('/dogcheck', queryParameters: {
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
    print('response[\'body\'] : ${data['response']['body']}');
    return data['response']['body'];
  }
  return null;
}