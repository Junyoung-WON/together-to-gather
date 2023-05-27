import 'package:flutter/material.dart';
import 'package:to_gather_together/widgets/custom_text_form_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  // authType이랑 동물등록번호 조회로 받은 데이터 Map을 받아야함!

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  Map<String, bool> personalityValues = {
    '안지랄맞음': false,
    '좀지랄맞음': false,
    '개지랄맞음': false,
    '조용함': false,
    '애교많음': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              '내 아이의 정보를 입력해주세요!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold
              ),
            ),
            Form(
                child: SizedBox(
                  height: 600,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                  Text('강아지 사진 업로드'),
                  CustomTextFormField(label: 'label'),
                  // 생각해보니 드롭다운은 하나의 옵션만 선택이 가능하니 부적합할 것 같다.
                  // 여러 개의 성격 태그를 중복 선택할 수 있어야 하니 다른 위젯을 사용하자.
                  Text('강아지 성격(체크박스 형태)'),
                  SingleChildScrollView(
                    child: SizedBox(
                      height: 200,
                      child: ListView(
                        children: personalityValues.keys.map((String key) {
                          return CheckboxListTile(
                              title: Text(key),
                              value: personalityValues[key],
                              onChanged: (value) {
                                setState(() {
                                  personalityValues[key] = value!;
                                });
                                print(personalityValues);
                              });
                        }).toList(),
                      ),
                    ),
                  ),
                  // DropdownButton<String>(
                  //   value: dropdownValue, // DropdownButton에 기본적으로 설정된 값
                  //   // 옵션을 선택하면 DropdownButton값을 선택한 옵션으로 바꾸는 기능
                  //   onChanged: (String? newValue) {
                  //     setState(() {
                  //       dropdownValue = newValue!;
                  //     });
                  //   },
                  //   // DropdownButton을 클릭하면 나오는 여러 옵션들
                  //   items: _personalityTagList
                  //       .map<DropdownMenuItem<String>>((String value) {
                  //     return DropdownMenuItem<String>(
                  //       value: value,
                  //       child: Text(value),
                  //     );
                  //   }).toList(),
                  // ),
                              ],
                            ),
                )),
          ],
        ),
      ),
    );
  }
}
