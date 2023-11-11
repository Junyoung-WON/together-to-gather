import 'package:flutter/material.dart';
import 'package:to_gather_together/http/my.dart';
import 'package:to_gather_together/models/user_profile.dart';

class DogInfo {
  int age;
  String name;
  String kind;
  String dogRegNo;
  String personality;
  String sex;
  String size;

  DogInfo(
      {this.age = 0,
      this.name = "",
      this.dogRegNo = "",
      this.kind = "",
      this.personality = "",
      this.sex = "수컷",
      this.size = "unknown"});

  List<int> _stringToList(String str) {
    // 대괄호 제거
    String numbersStr = str.substring(1, str.length - 1);

    // 쉼표로 분리하여 숫자만 추출
    List<String> numbersStrList = numbersStr.split(',');

    // 각 문자열을 정수로 변환
    List<int> numbers = numbersStrList.map((s) => int.parse(s.trim())).toList();

    return numbers;
  }

  List<int> get personalityList {
    return _stringToList(personality);
  }

  factory DogInfo.fromJson(Map<String, dynamic> json) {
    return DogInfo(
      age: json['age'],
      name: json['dogNm'],
      dogRegNo: json['dogRegNo'],
      kind: json['kindNm'],
      personality: json['personality'],
      sex: json['sexNm'],
      size: json['size'],
    );
  }
}

class MyPage extends StatefulWidget {
  const MyPage({super.key});

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  late DogInfo dog = DogInfo();
  late List<dynamic> _myPosts = [];
  late List<dynamic> _myProducts = [];
  bool _loadFailure = false;
  List<String> personalityList = [
    '얌전해요',
    '장난꾸러기에요',
    '호기심이 많아요',
    '낯을 좀 가려요',
    '애교 많아요',
  ];

  @override
  void initState() {
    super.initState();
    _getMyPageInfo();
  }

  void _getMyPageInfo() async {
    var response = await getMyPageInfo();
    // print(response);
    if (response.isNotEmpty) {
      setState(() {
        dog = DogInfo.fromJson(response[1]);
        _myPosts = response[2]["posts"];
        _myProducts = response[3]["markets"];
        print(_myProducts);
        print(_loadFailure);
        print(_myPosts);
      });
    } else {
      print("데이터 가져오기 실패");
      _loadFailure = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          '마이 페이지',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: InkWell(
                  onTap: () {
                    // 사진 수정 페이지로 이동
                  },
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          foregroundDecoration: BoxDecoration(
                            // borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: Colors.orange, // 테두리 색상을 주황색으로 설정
                              width: 5.0, // 테두리 두께 설정
                            ),
                          ),
                          child: Image.memory(
                            userProfile.imageBytes,
                            height: 250.0,
                            fit: BoxFit.cover,
                            frameBuilder: (
                              BuildContext context,
                              Widget child,
                              int? frame,
                              bool wasSynchronouslyLoaded,
                            ) {
                              if (wasSynchronouslyLoaded) {
                                // 이미지가 동기적으로 로드되었으면 바로 이미지를 표시
                                return child;
                              } else {
                                // 이미지 로딩 중에는 로딩 스피너를 표시
                                return AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 500),
                                  child: frame == null
                                      ? SizedBox(
                                          height: 250.0,
                                          child: Center(
                                              child:
                                                  CircularProgressIndicator()),
                                        )
                                      : child,
                                );
                              }
                            },
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(6.0),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Icon(Icons.edit, color: Colors.white),
                              )),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Padding(
              //   padding: const EdgeInsets.only(bottom: 10.0),
              //   child: Text(
              //     userProfile.nickname,
              //     style: TextStyle(
              //       fontSize: 20,
              //       fontWeight: FontWeight.bold,
              //     ),
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.symmetric(
              //     horizontal: 50,
              //   ),
              //   child: SizedBox(
              //     height: 100,
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //       children: [
              //         Column(
              //           mainAxisAlignment: MainAxisAlignment.start,
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Row(
              //               children: [
              //                 Text("이름"),
              //                 SizedBox(
              //                   width: 30,
              //                 ),
              //                 Text(
              //                   dog.name,
              //                   style: TextStyle(fontWeight: FontWeight.bold),
              //                 ),
              //               ],
              //             ),
              //             SizedBox(
              //               height: 15,
              //             ),
              //             Row(
              //               children: [
              //                 Text("견종"),
              //                 SizedBox(
              //                   width: 30,
              //                 ),
              //                 Text(
              //                   dog.kind,
              //                   style: TextStyle(fontWeight: FontWeight.bold),
              //                 ),
              //               ],
              //             ),
              //             SizedBox(
              //               height: 15,
              //             ),
              //             Row(
              //               children: [
              //                 Text("나이"),
              //                 SizedBox(
              //                   width: 30,
              //                 ),
              //                 Text(
              //                   "${dog.age}",
              //                   style: TextStyle(fontWeight: FontWeight.bold),
              //                 ),
              //               ],
              //             ),
              //           ],
              //         ),
              //         Column(
              //           mainAxisAlignment: MainAxisAlignment.start,
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Row(
              //               children: [
              //                 Text("성별"),
              //                 SizedBox(
              //                   width: 30,
              //                 ),
              //                 Text(
              //                   dog.sex,
              //                   style: TextStyle(fontWeight: FontWeight.bold),
              //                 ),
              //               ],
              //             ),
              //             SizedBox(
              //               height: 15,
              //             ),
              //             Row(
              //               children: [
              //                 Text("크기"),
              //                 SizedBox(
              //                   width: 30,
              //                 ),
              //                 Text(
              //                   dog.size,
              //                   style: TextStyle(fontWeight: FontWeight.bold),
              //                 ),
              //               ],
              //             ),
              //           ],
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
              // Padding(
              //   padding:
              //       const EdgeInsets.symmetric(horizontal: 50, vertical: 5.0),
              //   child: Row(
              //     children: [
              //       Text("성격"),
              //       SizedBox(
              //         width: 30,
              //       ),
              //       Expanded(
              //         child: Container(
              //           height: 40,
              //           child: ListView.separated(
              //               scrollDirection: Axis.horizontal,
              //               itemBuilder: (context, index) {
              //                 return Center(
              //                   child: Container(
              //                     // height: 30,
              //                     decoration: BoxDecoration(
              //                       borderRadius: BorderRadius.circular(5),
              //                       color: Colors.brown[50],
              //                     ),
              //                     child: Padding(
              //                       padding: const EdgeInsets.all(7.0),
              //                       child: Text(
              //                         personalityList[
              //                             dog.personalityList[index]],
              //                         style: TextStyle(
              //                             fontWeight: FontWeight.bold,
              //                             fontSize: 12),
              //                       ),
              //                     ),
              //                   ),
              //                 );
              //               },
              //               separatorBuilder: (context, index) {
              //                 return SizedBox(
              //                   width: 12,
              //                 );
              //               },
              //               itemCount: dog.personalityList.length),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  height: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "나의 게시글",
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Visibility(
                        visible: _myPosts.isEmpty,
                        replacement: Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 30,
                                  child: Text("게시물이 없습니다."),
                                )
                              ],
                            )),
                        child: Expanded(
                          child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: InkWell(
                                    onTap: () {
                                      // 해당 게시글로 이동
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Color.fromARGB(255, 255, 248, 206),
                                        borderRadius: BorderRadius.circular(10),
                                        // boxShadow: kElevationToShadow[1]
                                        boxShadow: [BoxShadow(blurRadius: 4, spreadRadius: 1, offset: Offset.fromDirection(7,4),color: Colors.grey)]
                                      ),
                                      width: 200,
                                      child: ListTile(
                                        title: Text("test"),
                                        subtitle: Text("testtset"),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return SizedBox(
                                  width: 15,
                                );
                              },
                              itemCount: 5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  height: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "${userProfile.nickname}님의 관심 상품",
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Visibility(
                        visible: _myPosts.isEmpty,
                        replacement: Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 30,
                                  child: Text("게시물이 없습니다."),
                                )
                              ],
                            )),
                        child: Expanded(
                          child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: InkWell(
                                    onTap: () {
                                      // 해당 게시글로 이동
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Color.fromARGB(255, 251, 251, 251),
                                        borderRadius: BorderRadius.circular(10),
                                        // boxShadow: kElevationToShadow[1]
                                        boxShadow: [BoxShadow(blurRadius: 4, spreadRadius: 1, offset: Offset.fromDirection(7,4),color: Colors.grey)]
                                      ),
                                      width: 200,
                                      child: ListTile(
                                        title: Text("test"),
                                        subtitle: Text("testtset"),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return SizedBox(
                                  width: 15,
                                );
                              },
                              itemCount: 5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
