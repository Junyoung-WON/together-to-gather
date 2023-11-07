import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:to_gather_together/http/tgt_register.dart';
import 'package:to_gather_together/pages/main_page.dart';

class RegProfilePage extends StatefulWidget {
  const RegProfilePage({Key? key, required this.regNo}) : super(key: key);

  final String regNo;

  @override
  State<RegProfilePage> createState() => _RegProfilePageState();
}

class _RegProfilePageState extends State<RegProfilePage> {
  final ImagePicker _picker = ImagePicker();
  XFile? selectImage;

  _getCameraImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        selectImage = pickedFile;
      });
    } else {
      print('이미지 선택 안됨');
    }
  }

  _getPhotoLibraryImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        selectImage = pickedFile;
      });
    } else {
      print('이미지 선택안함');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 40.0, bottom: 10.0),
                child: Text(
                  '프로필 사진을 등록합니다.',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        await _getPhotoLibraryImage();
                      },
                      child: Text('사진 선택하기'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        await _getCameraImage();
                        // selectImage = await _picker.pickImage(
                        //   //이미지를 선택
                        //   source: ImageSource.gallery, //위치는 갤러리
                        //   // maxHeight: 75,
                        //   // maxWidth: 75,
                        //   // imageQuality: 30, // 이미지 크기 압축을 위해 퀄리티를 30으로 낮춤.
                        // );
                      },
                      child: Text('사진 촬영하기'),
                    ),
                  ],
                ),
              ),
              if (selectImage != null)
                Container(
                  margin: EdgeInsets.only(bottom: 20),
                  height: 200,
                  width: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    border: Border.all(
                        width: 2, color: Theme.of(context).colorScheme.primary),
                    image: DecorationImage(
                        image: FileImage(File(selectImage!.path)),
                        fit: BoxFit.cover),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: ElevatedButton(
                  onPressed: () async {
                    if (selectImage != null) {
                      // 이미지의 값을 이미지의 경로로 변경
                      dynamic sendData = selectImage!.path;
                      // 데이터를 서버로 보내기 위해 FormData 형식으로 변경
                      // 'file'은 서버에서 요구하는 key값
                      print(widget.regNo);
                      var formData = FormData.fromMap({
                        'file': await MultipartFile.fromFile(sendData),
                        'dogRegNo': widget.regNo
                      });
                      var response = await sendProfileImage(formData);
                      if (response['check'] == 'success') {
                        // 이미지 업로드 성공
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('회원가입이 완료되었습니다.\n행복한 산책을 즐겨보세요!'),
                          duration: Duration(seconds: 4),
                        ));
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainPage(),
                            ));
                      } else if (response['check'] == 'fail') {
                        // 이미지 업로드 실패
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('회원가입이 거부되었습니다.\n다른 강아지 사진을 선택해주세요.'),
                          duration: Duration(seconds: 4),
                        ));
                      } else {
                        // error
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('오류가 발생하였습니다.\n잠시 후 다시 시도해주세요.'),
                          duration: Duration(seconds: 4),
                        ));
                      }
                    } else {
                      // 이미지 파일이 없음
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('이미지가 선택되지 않았습니다. 이미지를 선택해주세요.'),
                        duration: Duration(seconds: 4),
                      ));
                    }
                  },
                  child: Text('서버로 전송하기'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
