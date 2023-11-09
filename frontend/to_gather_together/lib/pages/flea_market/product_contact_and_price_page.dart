// 필요한 패키지를 임포트합니다.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/pages/flea_market/flea_market.dart';
import 'package:to_gather_together/pages/main_page.dart';

class ProductContactAndPricePage extends StatefulWidget {
  final String category, title, productName, description;
  final String? priceHint;
  ProductContactAndPricePage({
    required this.category,
    required this.title,
    required this.productName,
    required this.description,
    this.priceHint,
  });

  @override
  _ProductContactAndPricePageState createState() =>
      _ProductContactAndPricePageState();
}

class _ProductContactAndPricePageState
    extends State<ProductContactAndPricePage> {
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  final contactController = TextEditingController();
  final priceController = TextEditingController();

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

  @override
  void dispose() {
    contactController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('상품 등록', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: ListView(
          children: <Widget>[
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
            // 연락처 입력 필드
            TextField(
              controller: contactController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '연락처',
                hintText: '연락처를 입력해주세요',
              ),
              keyboardType: TextInputType.multiline,
            ),
            SizedBox(height: 20),
            // 가격 입력 필드
            TextField(
              controller: priceController,
              decoration: InputDecoration(
                hintText:
                    widget.priceHint ?? '가격을 입력해주세요', // hintText로 예상 가격을 표시하세요
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 40),
            // 등록 버튼
            ElevatedButton(
              onPressed: () async {
                int price = int.tryParse(priceController.text) ?? 0;

                if (_imageFile != null &&
                    contactController.text.isNotEmpty &&
                    widget.title.isNotEmpty &&
                    widget.description.isNotEmpty &&
                    price > 0) {
                  try {
                    var response = await sendProduct(
                      contactController.text,
                      widget.title,
                      widget.description,
                      widget.category,
                      price,
                      _imageFile!,
                      widget.productName,
                    );
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => MainPage(initialPageIndex: 1),
                      ),
                      (Route<dynamic> route) => false,
                    );
                  } catch (e) {
                    print('Failed to send product: $e');
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('모든 필드를 채워주세요!'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
                print('Category: ${widget.category}');
                print('Title: ${widget.title}');
                print('Product Name: ${widget.productName}');
                print('Description: ${widget.description}');
                print('Contact: ${contactController.text}');
                print('Price: ${priceController.text}');
              },
              child: Text('등록 완료'),
              // 버튼 스타일을 원하는 대로 설정하세요.
            ),
          ],
        ),
      ),
    );
  }
}
