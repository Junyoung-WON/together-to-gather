import 'package:to_gather_together/http/set_dio.dart';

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
    print("동물 등록 번호( ${regInfo['dogRegNo']} ) 조회 성공.");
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
