import 'package:flutter/material.dart';
import 'package:to_gather_together/widgets/custom_text_form_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage(
    {Key? key,
    required this.authType,
    required this.dogData,}
  ) : super(key: key);

  // authType이랑 동물등록번호 조회로 받은 데이터 Map을 받아야함!
  final String authType;
  final dynamic dogData;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  Map<String, bool> personalityList = {
    '안지랄맞음': false,
    '좀지랄맞음': false,
    '개지랄맞음': false,
    '조용함': false,
    '애교많음': false,
  };
  final Map<String, String> _sizeList = {
    'unknown': 'unknown',
    '대형': 'big',
    '중형': 'middle',
    '소형': 'small',
  };

  List<int> personalityValues = [];
  String sizeValue = 'unknown';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              '내 아이의 정보를 입력해주세요!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Form(
                child: SizedBox(
              height: 600,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  CustomTextFormField(
                    label: '강아지 이름',
                    initialValue: '토리',
                    readOnly: true,
                  ),

                  Text('강아지 크기'),
                  DropdownButton<String>(
                    value: sizeValue, // DropdownButton에 기본적으로 설정된 값
                    // 옵션을 선택하면 DropdownButton값을 선택한 옵션으로 바꾸는 기능
                    onChanged: (String? newValue) {
                      setState(() {
                        sizeValue = newValue!;
                      });
                    },
                    // DropdownButton을 클릭하면 나오는 여러 옵션들
                    items: _sizeList.keys
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),

                  CustomTextFormField(
                    label: '견종',
                    initialValue: '믹스',
                    readOnly: true,
                  ),

                  CustomTextFormField(label: '나이'),

                  Text('강아지 성격(체크박스 형태)'),
                  SingleChildScrollView(
                    child: SizedBox(
                      height: 200,
                      child: ListView(
                        children: personalityList.keys.map((String key) {
                          return CheckboxListTile(
                              title: Text(key),
                              value: personalityList[key],
                              onChanged: (value) {
                                setState(() {
                                  personalityList[key] = value!;
                                });
                                print(personalityList);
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
