import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/pages/main_page.dart';

class AddPhotoPage extends StatefulWidget {
  final DateTime selectedDay;

  const AddPhotoPage({Key? key, required this.selectedDay}) : super(key: key);

  @override
  State<AddPhotoPage> createState() => _AddPhotoPageState();
}

class _AddPhotoPageState extends State<AddPhotoPage> {
  late TextEditingController _textEditingController;
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _textEditingController = TextEditingController();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      setState(() {
        _imageFile = pickedFile;
      });
    } catch (e) {
      // 에러 처리, 사용자에게 메시지 표시 등
      print('Image picker error: $e');
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('사진 추가'),
      ),
      body: SingleChildScrollView(
        // 이미지가 큰 경우 스크롤 가능하도록 변경
        child: Column(
          children: [
            IconButton(
              onPressed: _pickImage,
              icon: Icon(Icons.camera_alt),
            ),
            if (_imageFile != null) // 선택한 이미지가 있으면 표시
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.file(File(_imageFile!.path)),
              ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _textEditingController,
                decoration: InputDecoration(
                  labelText: '내용',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 40.0, horizontal: 10.0),
                ),
                maxLines: null, // 글 내용이 여러 줄이 될 수 있도록 변경
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_imageFile != null &&
                    _textEditingController.text.isNotEmpty) {
                  String formattedDate =
                      DateFormat('yyyy-MM-dd').format(widget.selectedDay);
                  // 서버로 사진과 정보를 전송하고 성공적으로 완료되면 메인 페이지로 이동합니다.
                  await sendCalendarPhoto(
                    _textEditingController.text,
                    _imageFile!,
                    formattedDate,
                  ).then((_) {
                    // sendCalendarPhoto가 성공적으로 완료되면 MainPage로 이동합니다.
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) =>
                            MainPage(initialPageIndex: 4), // Calendar 탭으로 이동
                      ),
                      (Route<dynamic> route) => false,
                    );
                  }).catchError((error) {
                    // 에러가 발생하면 사용자에게 알립니다.
                    print('사진 업로드에 실패했습니다: $error');
                  });
                } else {
                  print('이미지를 선택하고 설명을 입력해주세요.');
                }
              },
              child: Text('등록하기'),
            ),
          ],
        ),
      ),
    );
  }
}
