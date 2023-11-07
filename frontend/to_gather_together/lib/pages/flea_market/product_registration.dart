import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/pages/flea_market/Product.dart';

class ProductRegistration extends StatefulWidget {
  final String category;
  final dynamic predictedPrice;

  ProductRegistration({Key? key, required this.category, this.predictedPrice})
      : super(key: key);
  @override
  _ProductRegistrationState createState() => _ProductRegistrationState();
}

class _ProductRegistrationState extends State<ProductRegistration> {
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;

  // 이미지를 선택하는 함수
  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      setState(() {
        _imageFile = pickedFile;
      });
    } catch (e) {
      // 에러 처리
    }
  }

  ButtonStyle buttonStyle = ElevatedButton.styleFrom(
      padding: EdgeInsets.symmetric(horizontal: 100, vertical: 20));

  final titleController = TextEditingController();
  final productNameController = TextEditingController();
  final contactController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void dispose() {
    titleController.dispose();
    productNameController.dispose();
    contactController.dispose();
    priceController.dispose();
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
            Center(
              child: Column(
                children: <Widget>[
                  IconButton(
                    icon: Icon(Icons.camera_alt),
                    onPressed: _pickImage,
                  ),
                  if (_imageFile != null) // 선택한 이미지가 있으면 표시
                    Image.file(File(_imageFile!.path)),
                ],
              ),
            ),
            SizedBox(height: 20),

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
            TextField(
              controller: contactController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '연락처',
                hintText: '연락처를 입력해주세요', // 힌트 텍스트 추가
              ),
            ),
            SizedBox(height: 20),

            // 가격 입력 필드
            TextField(
              controller: priceController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '가격',
                hintText: '추천 가격: ${widget.predictedPrice}원', // 힌트 텍스트 추가
              ),
              keyboardType: TextInputType.number,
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
                  // 모든 입력 필드가 유효한지 확인
                  if (_imageFile != null &&
                      titleController.text.isNotEmpty &&
                      priceController.text.isNotEmpty &&
                      descriptionController.text.isNotEmpty) {
                    try {
                      // 서버로 데이터를 보내는 함수 호출
                      await sendProduct(
                          contactController.text, // 연락처 정보 입력 필요
                          titleController.text,
                          descriptionController.text,
                          widget.category,
                          int.tryParse(priceController.text) ?? 0,
                          _imageFile!,
                          productNameController
                              .text // 제품명 입력 필드에 대한 TextEditingController가 없어서 임시로 제목을 사용합니다.
                          );
                      // 성공 시 처리
                    } catch (e) {
                      // 에러 처리
                      print("상품 등록에 실패했습니다: $e");
                    }
                  } else {
                    // 필수 입력 필드가 누락되었을 때 처리
                    print("모든 필드를 채워주세요");
                  }
                },
                child: Text('작성 완료'),
                style: buttonStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
