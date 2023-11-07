import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void dispose() {
    titleController.dispose();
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
                onPressed: () {
                  // newProduct 변수를 if 문 바깥으로 이동
                  Product? newProduct;

                  if (_imageFile != null &&
                      titleController.text.isNotEmpty &&
                      priceController.text.isNotEmpty &&
                      descriptionController.text.isNotEmpty) {
                    newProduct = Product(
                        title: titleController.text,
                        description: descriptionController.text,
                        price: int.parse(priceController.text),
                        imageUrl: _imageFile!.path);

                    // 상품 정보가 모두 입력되었으므로 Navigator.pop을 호출합니다.
                    Navigator.pop(context, newProduct);
                  } else {
                    print(titleController.text);
                    print(descriptionController.text);
                    print(priceController.text);
                    // 사용자에게 필드를 모두 채울 것을 알립니다.
                    print("모든 필드를 채워주세요");
                    // 여기서는 콘솔에 출력하지만 실제 앱에서는 사용자에게 보이는 메시지나 알림으로 처리해야 합니다.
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
