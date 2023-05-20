import 'package:flutter/material.dart';
import 'package:to_gather_together/widgets/custom_text_form_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  List<String> dropdownList = ['안지랄맞음', '좀지랄맞음', '개지랄맞음'];
  String dropdownValue = '안지랄맞음';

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
                CustomTextFormField(label: 'label'),
                Text('강아지 성격(드롭박스 형태)'),
                DropdownButton<String>(
                  value: dropdownValue,   // DropdownButton에 기본적으로 설정된 값  
                  // 옵션을 선택하면 DropdownButton값을 선택한 옵션으로 바꾸는 기능
                  onChanged: (String? newValue) {
                    setState(() {
                      dropdownValue = newValue!;
                    });
                  },
                  // DropdownButton을 클릭하면 나오는 여러 옵션들
                  items: dropdownList
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }
}
