import 'package:flutter/material.dart';
import 'package:to_gather_together/http/community_req.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/http/my_page_req.dart';
import 'package:to_gather_together/models/post.dart';
import 'package:to_gather_together/models/user_profile.dart';
import 'package:to_gather_together/pages/my_page/change_profile_page.dart';
import 'package:to_gather_together/models/product.dart';
import 'package:to_gather_together/pages/flea_market/product_detail_view.dart';
import 'package:to_gather_together/pages/community/post_page.dart';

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
    print("in the dog, _stringToList Func: $str");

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
  late List<dynamic> _myPostsId = [];
  late List<dynamic> _myProductsId = [];
  late final List<Post> _myPosts = [];
  late final List<Product> _myProducts = [];
  bool _loadFailure = false;
  bool _dogInfoLoading = false;
  bool _postsLoading = false;
  bool _productsLoading = false;
  late List<int> _dogPersonal = [];
  final List<String> _personalityList = [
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
    setState(() {
      _dogInfoLoading = true;
    });
    var response = await getMyPageInfo();
    if (response.isNotEmpty) {
      setState(() {
        // print(response[1]);
        dog = DogInfo.fromJson(response[1]);
        _dogPersonal = dog.personalityList;
        _myPostsId = response[2]["posts"];
        _myProductsId = response[3]["markets"];
        // print(_myPostsId);
        // print(_myProductsId);
        // print(_loadFailure);
        _getPostsAndProducts(_myPostsId, _myProductsId);
      });
    } else {
      print("데이터 가져오기 실패");
      _loadFailure = true;
    }
    setState(() {
      _dogInfoLoading = false;
    });
  }

  void _getPostsAndProducts(List myPostsId, List myProductsId) async {
    setState(() {
      _postsLoading = true;
    });
    if (myPostsId.isNotEmpty) {
      for (int id in myPostsId) {
        var res = await viewPost(id);
        setState(() {
          if (res != null) {
            _myPosts.add(Post.fromJson(res[0]));
          } else {
            _myPosts.add(Post());
          }
        });
      }
    }
    setState(() {
      _postsLoading = false;
      _productsLoading = true;
    });
    if (myProductsId.isNotEmpty) {
      for (int id in myProductsId) {
        var res = await productDetaileView(id);
        setState(() {
          if (res != null) {
            _myProducts.add(Product.fromJson(res));
          } else {
            _myProducts.add(Product(
                category: "unknown",
                id: id,
                title: "untitled",
                price: 0,
                isSold: false,
                nickname: "unknown",
                timeStamp: "unknown"));
          }
        });
      }
    }
    setState(() {
      _productsLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          '마이 페이지',
          style: TextStyle(),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (_loadFailure)
                Text("프로필 정보를 불러오는데 실패했습니다.")
              else
                // 프로필 사진
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child: InkWell(
                    onTap: () {
                      // 사진 수정 페이지로 이동
                      if (dog.dogRegNo != "") {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    ChangeProfilePage(regNo: dog.dogRegNo)));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content:
                              Text('프로필 이미지를 수정할 수 없습니다.\n잠시 후에 다시 시도해주세요.'),
                          duration: Duration(seconds: 4),
                        ));
                      }
                    },
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            foregroundDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(
                                  color: Colors.orange, // 테두리 색상을 주황색으로 설정
                                  width: 5.0, // 테두리 두께 설정
                                  strokeAlign: BorderSide.strokeAlignCenter),
                            ),
                            child: Image.memory(
                              userProfile.imageBytes,
                              height: 200.0,
                              width: 200.0,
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
                                            height: 200.0,
                                            width: 200.0,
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
              // 사용자 닉네임
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Text(
                  userProfile.nickname,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // 강아지 정보
              Container(
                height: 150,
                child: Column(
                  children: [
                    if (_dogInfoLoading)
                      Expanded(
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                        ),
                        child: SizedBox(
                          height: 100,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text("이름"),
                                      SizedBox(
                                        width: 30,
                                      ),
                                      Text(
                                        dog.name,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 15,
                                  ),
                                  Row(
                                    children: [
                                      Text("견종"),
                                      SizedBox(
                                        width: 30,
                                      ),
                                      Text(
                                        dog.kind,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 15,
                                  ),
                                  Row(
                                    children: [
                                      Text("나이"),
                                      SizedBox(
                                        width: 30,
                                      ),
                                      Text(
                                        "${dog.age}",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text("성별"),
                                      SizedBox(
                                        width: 30,
                                      ),
                                      Text(
                                        dog.sex,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 15,
                                  ),
                                  Row(
                                    children: [
                                      Text("크기"),
                                      SizedBox(
                                        width: 30,
                                      ),
                                      Text(
                                        dog.size,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 5.0),
                      child: Row(
                        children: [
                          Text("성격"),
                          SizedBox(
                            width: 30,
                          ),
                          Expanded(
                            child: Container(
                              height: 40,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _dogPersonal.length,
                                itemBuilder: (context, index) {
                                  return Center(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.brown[50],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(7.0),
                                        child: Text(
                                          _personalityList[_dogPersonal[index]],
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder: (context, index) {
                                  return SizedBox(
                                    width: 12,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // 사용자의 게시글 리스트
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  height: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 상단 제목
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "${userProfile.nickname} 님의 게시글",
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      // 게시물 로딩 중
                      if (_postsLoading)
                        Expanded(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      // 로딩 후 게시물이 있다면
                      else if (_myPosts.isNotEmpty)
                        Expanded(
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _myPostsId.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Color.fromARGB(255, 255, 248, 210),
                                      borderRadius: BorderRadius.circular(10),
                                      // boxShadow: kElevationToShadow[1]
                                      boxShadow: [
                                        BoxShadow(
                                            blurRadius: 4,
                                            spreadRadius: 1,
                                            offset: Offset.fromDirection(7, 4),
                                            color: Colors.grey)
                                      ]),
                                  width: 200,
                                  height: 100,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: InkWell(
                                      onTap: () {
                                        // 해당 게시글로 이동
                                        print("$index번째 게시글 클릭");
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) => PostPage(
                                                    postId: _myPosts[index]
                                                        .postId)));
                                      },
                                      child: ListTile(
                                        title: Text(
                                          _myPosts[index].title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: SizedBox(
                                          height: 100,
                                          child: Column(
                                            children: [
                                              Text(
                                                _myPosts[index].content,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Expanded(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Icon(Icons.favorite,
                                                            color: Colors
                                                                .pink[300],
                                                            size: 16.0,
                                                            semanticLabel:
                                                                'the counts of likes'),
                                                        SizedBox(
                                                          width: 5,
                                                        ),
                                                        Text(
                                                            '${_myPosts[index].likes}')
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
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
                          ),
                        )
                      else
                        Expanded(
                            child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SizedBox(
                              height: 30,
                              child: Text("게시물이 없습니다."),
                            )
                          ],
                        )),
                    ],
                  ),
                ),
              ),
              // 사용자가 판매하는 상품
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  height: 300,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "${userProfile.nickname}님의 판매 상품",
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      // 상품 리스트 로딩 중
                      if (_productsLoading)
                        Expanded(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      // 로딩 후 판매 물품이 있다면
                      else if (_myProducts.isNotEmpty)
                        Expanded(
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _myProductsId.length,
                            itemBuilder: (context, index) {
                              String saleStatus =
                                  _myProducts[index].isSold ? "판매완료" : "판매중";
                              return Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Color.fromARGB(255, 251, 251, 251),
                                      borderRadius: BorderRadius.circular(10),
                                      // boxShadow: kElevationToShadow[1]
                                      boxShadow: [
                                        BoxShadow(
                                            blurRadius: 4,
                                            spreadRadius: 1,
                                            offset: Offset.fromDirection(7, 4),
                                            color: Colors.grey)
                                      ]),
                                  width: 180,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20.0, vertical: 10),
                                    child: InkWell(
                                        onTap: () {
                                          // 해당 판매글로 이동
                                          print("$index번째 판매글 클릭");
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      ProductDetailPage(
                                                          productDetail:
                                                              _myProducts[
                                                                  index])));
                                        },
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // 상품 사진
                                            Center(
                                              child: Image.memory(
                                                _myProducts[index].imageBytes,
                                                width: 130, // 이미지 크기 조정
                                                height: 130,
                                              ),
                                            ),
                                            // 여백
                                            // SizedBox(
                                            //   height: 5,
                                            // ),
                                            // 카테고리
                                            Expanded(
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    _myProducts[index].category,
                                                    style: TextStyle(
                                                      color: Colors.blue,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                  ),
                                                  SizedBox(
                                                    width: 10,
                                                  ),
                                                  Text(
                                                    saleStatus,
                                                    style: TextStyle(
                                                      color: _myProducts[index]
                                                              .isSold
                                                          ? Colors.red
                                                          : Colors.green,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // 상품 이름
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _myProducts[index].title,
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                    '${_myProducts[index].price}원'),
                                                Text(_myProducts[index]
                                                    .timeStamp),
                                              ],
                                            ),
                                          ],
                                        )),
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (context, index) {
                              return SizedBox(
                                width: 15,
                              );
                            },
                          ),
                        )
                      else
                        Expanded(
                            child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SizedBox(
                              height: 30,
                              child: Text("판매 중인 상품이 없습니다."),
                            )
                          ],
                        ))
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
