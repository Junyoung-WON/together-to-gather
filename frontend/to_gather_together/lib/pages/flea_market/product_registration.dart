import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/pages/flea_market/Product.dart';
import 'package:to_gather_together/pages/flea_market/product_contact_and_price_page.dart';

class ProductRegistration extends StatefulWidget {
  final String category;

  ProductRegistration({required this.category});
  @override
  _ProductRegistrationState createState() => _ProductRegistrationState();
}

class _ProductRegistrationState extends State<ProductRegistration> {
  ButtonStyle buttonStyle = ElevatedButton.styleFrom(
      padding: EdgeInsets.symmetric(horizontal: 100, vertical: 20));

  final titleController = TextEditingController();
  final productNameController = TextEditingController();
  final descriptionController = TextEditingController();
  int? price;

  @override
  void dispose() {
    titleController.dispose();
    productNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('상품 등록', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          // SingleChildScrollView를 사용해서 키보드가 올라와도 UI가 잘리지 않게 합니다.
          children: <Widget>[
            // 카메라 버튼과 사진 등록 부분

            // 제목 입력 필드
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '제목',
                hintText: '제목을 입력해주세요', // 힌트 텍스트 추가
              ),
            ),
            SizedBox(height: 20),

            TextField(
              controller: productNameController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '제품명',
                hintText: '제품명을 입력해주세요', // 힌트 텍스트 추가
              ),
            ),
            SizedBox(height: 20),
            // 내용 입력 필드
            Container(
              margin: EdgeInsets.only(bottom: 20),
              child: TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: '내용',
                    hintText: '내용을 입력해주세요', // 힌트 텍스트 추가
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 40.0, horizontal: 10.0)),
                keyboardType: TextInputType.multiline,
                maxLines: null,
              ),
            ),
            SizedBox(height: 20),
            // 작성 완료 버튼
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  // 입력한 데이터를 두 번째 페이지로 전달하고 이동합니다.
                  if (titleController.text.isNotEmpty &&
                      descriptionController.text.isNotEmpty &&
                      productNameController.text.isNotEmpty) {
                    try {
                      price = await pricePredictor(
                          widget.category,
                          titleController.text,
                          productNameController.text,
                          descriptionController.text);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('데이터 전송에 실패했습니다: $e')));
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ProductContactAndPricePage(
                          category: widget.category,
                          title: titleController.text,
                          productName: productNameController.text,
                          description: descriptionController.text,
                          priceHint: price != null ? '예상 가격: $price' : null,
                        ),
                      ),
                    );
                  } else {
                    // 필수 입력 필드가 누락되었을 때 처리
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('모든 필드를 채워주세요!'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  }
                },
                child: Text('다음 페이지'),
                style: buttonStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
