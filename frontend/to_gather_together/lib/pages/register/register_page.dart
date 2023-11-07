import 'package:flutter/material.dart';
import 'package:to_gather_together/http/tgt_register.dart';
import 'package:to_gather_together/pages/register/reg_profile_page.dart';
import 'package:to_gather_together/widgets/custom_text_form_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({
    Key? key,
    required this.authType,
    required this.dogData,
  }) : super(key: key);

  // authType이랑 동물등록번호 조회로 받은 데이터 Map을 받아야함!
  final String authType;
  final dynamic dogData;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  Map<String, bool> personalityList = {
    '얌전해요': false,
    '장난꾸러기에요': false,
    '호기심이 많아요': false,
    '낯을 좀 가려요': false,
    '애교 많아요': false,
  };
  final Map<String, String> _sizeList = {
    'unknown': 'unknown',
    '대형': 'big',
    '중형': 'middle',
    '소형': 'small',
  };

  Map<String, dynamic> regData = {};
  List<int> personalityValues = [];
  String sizeValue = '';
  String ageValue = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      regData = widget.dogData;
      personalityValues = [];
      sizeValue = regData['size'];
      ageValue = '0';
    });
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
                key: _formKey,
                child: SizedBox(
                  height: 600,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      CustomTextFormField(
                        label: '강아지 이름',
                        initialValue: regData['dogNm'],
                        readOnly: true,
                      ),
                      Text('강아지 크기'),
                      DropdownButton<String>(
                        // DropdownButton에 기본적으로 설정된 값
                        value: sizeValue,
                        // 옵션을 선택하면 DropdownButton값을 선택한 옵션으로 바꾸는 기능
                        onChanged: (String? newValue) {
                          setState(() {
                            sizeValue = newValue!;
                            print('sizeValue = $sizeValue');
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
                        initialValue: regData['kindNm'],
                        readOnly: true,
                      ),
                      CustomTextFormField(
                        label: '나이',
                        onSaved: (value) {
                          setState(() {
                            ageValue = value;
                            print('ageValue = $ageValue');
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '강아지 나이를 입력하세요.';
                          }
                          if (!RegExp(r'^\d{1,}$').hasMatch(value) ||
                              int.parse(value) < 0) {
                            return '올바른 나이를 입력하세요.';
                          }
                          return null;
                        },
                      ),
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
                                    print('personalityList = $personalityList');
                                  });
                            }).toList(),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            // regData를 업데이트
                            regData['size'] = _sizeList[sizeValue];
                            regData['age'] = ageValue;
                            personalityValues.clear();
                            int i = 0;
                            for (String personality in personalityList.keys) {
                              if (personalityList[personality]!) {
                                personalityValues.add(i);
                              }
                              i++;
                            }
                            regData['personality'] = '$personalityValues';
                            print('regData : $regData');
                            var response = await sendDogRegInfo(regData);
                            if (response['check'] == 'success') {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(
                                content:
                                    Text('동물 프로필 정보 전송 완료!\n프로필 이미지를 업로드합니다.'),
                                duration: Duration(seconds: 4),
                              ));
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RegProfilePage(regNo: this.regData['dogRegNo']),
                                  ));
                            } else {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(
                                content: Text('에러가 발생했습니다.\n잠시 후 다시 시도해주세요.'),
                                duration: Duration(seconds: 4),
                              ));
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('올바른 형식을 작성해주세요.'),
                              duration: Duration(seconds: 4),
                            ));
                          }
                        },
                        child: Text('가입'),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
