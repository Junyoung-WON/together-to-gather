import 'dart:async';
import 'package:dio/dio.dart';

Future<dynamic> getWeatherReq() async {
  var dio = Dio();

  String serviceKey =
      'YA+ukx3XZMaIWy4wjnEJIdCj94eQtJdQIjz4SO95oT1ScO8eyBJVQIxvZZvBf07rQPMIsVeT1knarShG9t0pTA==';

  var response = await dio.get(
    'http://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getVilageFcst',
    queryParameters: {
      // 서비스키
      'serviceKey': serviceKey,
      // 페이지번호
      'pageNo': '1',
      // 한 페이지 결과 수
      'numOfRows': '120',
      // 데이터 타입(XML / JSON)
      'dataType': 'JSON',
      // 발표 일자
      'base_date': '20230323',
      // 발표 시각
      'base_time': '1700',
      // 예보지점 x좌표
      'nx': '92',
      // 예보지점 y좌표
      'ny': '90'
    },
  );

  if (response.statusCode == 200) {
    print('status code : 200');
    print('response.data : ');
    print(response.data);
    return response.data;
  }
  return null;
}

Future<dynamic> getAnimalInfoReq(
    String regNo, String ownerName, String ownerBirth) async {
  var options = BaseOptions(
    baseUrl: 'http://apis.data.go.kr',
    connectTimeout: 5000,
    receiveTimeout: 3000,
  );
  var dio = Dio(options);

  String serviceKey =
      'YA+ukx3XZMaIWy4wjnEJIdCj94eQtJdQIjz4SO95oT1ScO8eyBJVQIxvZZvBf07rQPMIsVeT1knarShG9t0pTA==';

  var response =
      await dio.get('/1543061/animalInfoSrvc/animalInfo', queryParameters: {
    // 서비스키
    'serviceKey': serviceKey,
    // 동물 등록 번호
    'dog_reg_no': regNo,
    // 또는 RFID 코드
    // 'rfid_cd': '',
    // 소유자 이름
    'owner_nm': ownerName.isEmpty ? null : ownerName,
    // 또는 소유자 생년월일
    'owner_birth': ownerBirth.isEmpty ? null : ownerBirth,
    // 응답형태 (XML / JSON)
    '_type': 'json'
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
