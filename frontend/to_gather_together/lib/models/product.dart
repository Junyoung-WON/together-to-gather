import 'dart:convert';
import 'dart:typed_data';

class Product {
  String category;
  int id;
  String title;
  String description;
  int price;
  String imageUrl;
  bool isSold;
  String nickname;
  String timeStamp;
  bool? isOwner;
  String? contact;

  Product({
    required this.category,
    required this.id,
    required this.title,
    this.description = '',
    required this.price,
    this.imageUrl = '',
    required this.isSold,
    required this.nickname,
    required this.timeStamp,
    this.isOwner,
    this.contact,
  });

  // base64 문자열을 이미지로 변환하는 메소드
  Uint8List get imageBytes {
    return base64Decode(imageUrl);
  }

  // JSON 데이터를 Product 객체로 변환하는 팩토리 생성자
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
        category: json['category'],
        id: json['id'],
        title: json['title'],
        description: json['content'] as String? ??
            "", // 서버 데이터에 'description' 키가 없으므로 빈 문자열이나 null 처리가 필요
        price: json['price'],
        imageUrl: json['image'],
        isSold: json['is_sold'] == 1, // 0 또는 1 값을 bool로 변환
        nickname: json['nickname'],
        timeStamp: json['time_stamp'],
        isOwner: json['is_owner'],
        contact: json['contact']);
  }
  @override
  String toString() {
    // toString 메서드에서는 너무 긴 문자열이나, 이미지의 base64 문자열은 생략할 수 있습니다.
    return 'Product(id: $id, title: "$title", description: "${description.length > 50 ? description.substring(0, 50) + '...' : description}", price: $price, isSold: $isSold, nickname: "$nickname", timeStamp: "$timeStamp")';
  }
}
