import 'dart:convert';
import 'dart:typed_data';

import 'package:to_gather_together/http/community.dart';

class UserProfile {
  String nickname;
  String imageUrl;

  UserProfile({this.nickname = "", this.imageUrl = ""});

  // base64 문자열을 이미지로 변환하는 메소드
  Uint8List get imageBytes {
    return base64Decode(imageUrl);
  }

  // JSON 데이터를 Product 객체로 변환하는 팩토리 생성자
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(nickname: json['nickname'], imageUrl: json['image']);
  }
}

UserProfile userProfile = UserProfile();

void getUserProfile() async {
  var response = await getProfile();
  if (response != null) {
    userProfile = UserProfile.fromJson(response);
    print("사용자 정보 불러오기 성공!");
  } else {
    print("사용자 정보를 불러오기 실패\n서버 에러입니다.");
  }
}
