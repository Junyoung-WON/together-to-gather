import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart'; // MediaType을 사용하기 위해 필요함
import 'package:dio/dio.dart'; // Dio를 사용하기 위해 필요함

// 액세스 토큰을 내부 저장소에서 꺼내오는 함수
Future<String?> getTgtToken() async {
  var storage = FlutterSecureStorage();
  String? accessToken = await storage.read(key: 'access');
  print(accessToken);
  return accessToken;
}

Dio testDioReturn() {
  var options = BaseOptions(
    baseUrl: 'http://211.57.200.6:5001',
    // headers: {HttpHeaders.authorizationHeader: 'Bearer $accessToken'},
    // connectTimeout: 5000,
    // receiveTimeout: 3000,
  );
  return Dio(options);
}

// Dio에 대한 옵션 설정 및 객체 생성 함수
Future<Dio?> initDio() async {
  String? accessToken = await getTgtToken() as String;
  if (accessToken.isNotEmpty) {
    var options = BaseOptions(
      baseUrl: 'http://211.57.200.6:5001',
      headers: {HttpHeaders.authorizationHeader: 'Bearer $accessToken'},
      connectTimeout: 5000,
      receiveTimeout: 3000,
    );
    return Dio(options);
  } else {
    print('error : null access token');
    return null;
  }
}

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
    return data['response']['body'];
  }
  return null;
}

/// 서버로 사용자의 산책 경로를 전송해주는 http
Future<dynamic> sendLocations(dynamic locations) async {
  List locationsList = [];
  for (var location in locations) {
    List item = [];
    item.add(location['latitude']);
    item.add(location['longitude']);
    locationsList.add(item);
  }
  print(locationsList);

  var dio = testDioReturn();

  var response = await dio
      .post('/walkingTrail/register', data: {"coordinatesList": locationsList});

  print('status code : ${response.statusCode}');
  // 전송 성공 시
  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    return data;
  }
  return null;
}

// 산책로 추천을 받은 특정 경로에 대한 정보를 조회(trailId, latitude, longitude) 이걸 맵에 표시
Future<dynamic> viewRecommendedTrail(String trail, dynamic myLocation) async {
  var dio = testDioReturn();
  var trailId = int.parse(trail);
  var latitude = (myLocation[0]['latitude']);
  var longitude = (myLocation[0]['longitude']);
  print("$trailId : $myLocation");
  var response = await dio.get('/walkingTrail/view', queryParameters: {
    "trailId": trailId,
    "latitude": latitude,
    "longitude": longitude,
  });

  print('status code : ${response.statusCode}');
  // 전송 성공 시
  if (response.statusCode == 200) {
    var data = response.data;
    print("@@@@@@@@@@@@@@이게 데이터 온거임@@@@@@@@@@@@@@@");
    print('response.data : $data');
    return data['coordinateList'];
  }
  return null;
}

// 사용자가 요구하는 산책로 추천 키워드를 서버로 전송하는 http
Future<dynamic> sendKeyword(
    dynamic keywords, dynamic myLocation, Function processResponseData) async {
  var dio = testDioReturn();
  var latitude = (myLocation[0]['latitude']);
  var longitude = (myLocation[0]['longitude']);
  var response = await dio.post('/walkingTrail/recommend', data: {
    "keywords": keywords,
    "latitude": latitude,
    "longitude": longitude
  });
  print('status code : ${response.statusCode}');
  // 전송 성공 시
  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    await processResponseData(data);
    return data['coordinate_list'];
  }
  return null;
}

// 사용자가 추천 산책로를 사용한 후 평점을 서버로 전송하는 http
Future<dynamic> sendStarRating(String trailId, double rating) async {
  var dio = testDioReturn();
  var response = await dio
      .post('/walkingTrail/eval', data: {"trailId": trailId, "vote": rating});
  print('status code : ${response.statusCode}');
  // 전송 성공 시
  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    return data['coordinate_list'];
  }
  return null;
}

Future<dynamic> pricePredictor(
    String category, String title, String product_name, String content) async {
  var dio = testDioReturn();
  FormData formData = FormData.fromMap({
    "category": category,
    "title": title,
    "product_name": product_name,
    'content': content,
  });
  var response = await dio.post('/flea/get_price', data: formData);
  print('status code : ${response.statusCode}');

  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    return data['price'];
  }
  return null;
}

Future<dynamic> sendProduct(String contact, String title, String content,
    String category, int price, XFile item_image, String product_name) async {
  // 토큰이 포함된 Dio 인스턴스를 가져옵니다.
  var dio = await initDio();
  if (dio == null) {
    throw Exception('Dio initialization failed due to null access token');
  }

  String fileName = item_image.name; // 파일의 이름을 가져옴

  // 이미지를 MultipartFile로 변환
  MultipartFile multipartFile = await MultipartFile.fromFile(
    item_image.path,
    filename: fileName,
    contentType: MediaType('image', 'png'), // PNG 형식을 지정
  );

  // FormData 생성
  FormData formData = FormData.fromMap({
    "contact": contact,
    "title": title,
    "content": content,
    "category": category,
    "price": price,
    "item_image": multipartFile, // MultipartFile 추가
    "product_name": product_name,
  });

  // 서버에 POST 요청
  var response = await dio.post('/flea/upload_flea', data: formData);
  print('status code : ${response.statusCode}');

  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    return data; // 서버 응답 반환
  } else {
    throw Exception('Failed to upload product');
  }
}

Future<dynamic> productsView() async {
  var dio = testDioReturn();
  var response = await dio.get('/flea/get_fleas');
  print('status code : ${response.statusCode}');
  if (response.statusCode == 200) {
    var data = response.data;
    //print('response.data : $data');
    print('data[\'data\']: ${data['fleas']}');
    return data['fleas'];
  }
  return null;
}

Future<dynamic> productDetaileView(int id) async {
  var dio = await initDio();
  if (dio == null) {
    throw Exception('Dio initialization failed due to null access token');
  }

  var response = await dio.get('/flea/get_flea_by_id', queryParameters: {
    "id": id,
  });
  print('status code : ${response.statusCode}');
  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data: $data');
    return data;
  }
  return null;
}

Future<dynamic> productSalesStatus(int id) async {
  var dio = testDioReturn();

  FormData formData = FormData.fromMap({
    "id": id,
  });
  var response = await dio.post('/flea/soldout_flea', data: formData);
  print('status code : ${response.statusCode}');

  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    return data['message'];
  }
  return null;
}

Future<dynamic> viewCalendarList() async {
  var dio = await initDio(); // await 키워드를 추가하여 완료를 기다립니다.
  if (dio != null) {
    // Dio 객체가 null이 아닌 경우에만 요청을 진행합니다.
    var response = await dio.get('/calendar/get');
    if (response.statusCode == 200) {
      print("성공");
      return response.data;
    }
  } else {
    print('Dio 객체가 null입니다. 토큰을 확인하세요.');
  }
  return null; // 오류가 발생하거나 Dio 객체가 null인 경우 null을 반환합니다.
}

Future<dynamic> sendCalendarPhoto(
    String content, XFile image, String time_stamp) async {
  // 토큰이 포함된 Dio 인스턴스를 가져옵니다.
  var dio = await initDio();
  if (dio == null) {
    throw Exception('Dio initialization failed due to null access token');
  }

  String fileName = image.name; // 파일의 이름을 가져옴

  // 이미지를 MultipartFile로 변환
  MultipartFile multipartFile = await MultipartFile.fromFile(
    image.path,
    filename: fileName,
    contentType: MediaType('image', 'png'), // PNG 형식을 지정
  );

  // FormData 생성
  FormData formData = FormData.fromMap({
    "content": content,
    "image": multipartFile, // MultipartFile 추가
    "time_stamp": time_stamp,
  });

  // 서버에 POST 요청
  var response = await dio.post('/calendar/upload', data: formData);
  print('status code : ${response.statusCode}');

  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data : $data');
    return data; // 서버 응답 반환
  } else {
    throw Exception('Failed to upload product');
  }
}

Future<dynamic> viewDetailCalendar(String time_stamp) async {
  var dio = await initDio();
  if (dio == null) {
    throw Exception('Dio initialization failed due to null access token');
  }

  var response = await dio.get('/calendar/get_by_timestamp', queryParameters: {
    "time_stamp": time_stamp,
  });
  print('status code : ${response.statusCode}');
  if (response.statusCode == 200) {
    var data = response.data;
    print('response.data: $data');
    return data;
  }
  return null;
}
