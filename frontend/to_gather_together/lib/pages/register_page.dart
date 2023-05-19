import 'package:flutter/material.dart';
import 'package:to_gather_together/widgets/custom_text_form_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Text('내 아이의 정보를 입력해주세요!'),
            Form(
              child: Column(
                children: [
                  Text('강아지 사진 업로드'),
                  CustomTextFormField(
                    label: 'label'
                    ),
                  Text('강아지 성격(드롭박스 형태)')
                ],
              )
              ),
          ],
        ),
      ),
    );
  }
}