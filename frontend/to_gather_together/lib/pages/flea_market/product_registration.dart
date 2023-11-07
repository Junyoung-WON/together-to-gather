import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProductRegistration extends StatefulWidget {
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
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '제목',
                hintText: '제목을 입력해주세요', // 힌트 텍스트 추가
              ),
            ),
            SizedBox(height: 20),

            // 가격 입력 필드
            TextField(
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '가격',
                hintText: '가격을 입력해주세요', // 힌트 텍스트 추가
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),

            // 내용 입력 필드
            Container(
              margin: EdgeInsets.only(bottom: 20),
              child: TextField(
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
                onPressed: () {
                  // 작성 완료 로직을 여기에 추가하세요.
                  // 예를 들어, 입력한 데이터를 서버에 전송하거나 로컬 데이터베이스에 저장할 수 있습니다.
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
