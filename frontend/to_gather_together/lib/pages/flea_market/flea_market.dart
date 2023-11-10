import 'package:flutter/material.dart';

class FleaMarket extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('플리마켓', style: TextStyle(color: Colors.black)),
      ),
      body: ListView.builder(
        itemCount: 15, // 실제 데이터의 갯수로 변경해야 함
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(Icons.image), // 실제 이미지로 교체해야 함
            title: Text('상품명 $index'),
            subtitle: Text('상세 정보'),
            trailing: Text('${index + 1}만원'),
            onTap: () {
              // 상품 상세 페이지로 이동
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 글 추가 페이지 또는 다이얼로그로 이동
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.orange,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/pages/flea_market/product_detail_view.dart';
import 'package:to_gather_together/pages/flea_market/product_registration.dart';
import 'Product.dart';
import 'package:intl/intl.dart';

class FleaMarket extends StatefulWidget {
  @override
  _FleaMarketState createState() => _FleaMarketState();
}

class _FleaMarketState extends State<FleaMarket> {
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _loadProducts();
  }

  Future<List<Product>> _loadProducts() async {
    var response = await productsView(); // productsView 함수로부터 데이터를 받아옴
    print('서버 응답: $response'); // 서버 응답 로그 출력
    if (response != null) {
      // 서버에서 받은 데이터를 사용하여 _products 리스트를 생성하고 반환합니다.
      var products = List<Product>.from(
        response.map((item) => Product.fromJson(item)).toList(),
      );
      print('생성된 _products 리스트: $products'); // 생성된 _products 리스트 로그 출력
      return products;
    } else {
      print('서버에서 null 응답을 받음, 빈 리스트 반환'); // 서버로부터 null 응답을 받았을 경우 로그 출력
    }
    return []; // 에러가 발생하면 빈 리스트를 반환할 수 있습니다.
  }

  void _onCategoryTap(String category) async {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => ProductRegistration(
              category: category,
            )));
  }

  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.local_dining),
              title: Text('사료'),
              onTap: () => _onCategoryTap('사료'),
            ),
            ListTile(
              leading: Icon(Icons.cookie),
              title: Text('간식'),
              onTap: () => _onCategoryTap('간식'),
            ),
            ListTile(
              leading: Icon(Icons.local_hospital_outlined),
              title: Text('건강/관리'),
              onTap: () => _onCategoryTap('건강/관리'),
            ),
            ListTile(
              leading: Icon(Icons.house),
              title: Text('산책'),
              onTap: () => _onCategoryTap('산책'),
            ),
            ListTile(
              leading: Icon(Icons.bubble_chart),
              title: Text('미용/목욕'),
              onTap: () => _onCategoryTap('미용/목욕'),
            ),
            ListTile(
              leading: Icon(Icons.smart_toy_outlined),
              title: Text('장난감'),
              onTap: () => _onCategoryTap('장난감'),
            ),
            ListTile(
              leading: Icon(Icons.eco),
              title: Text('배변'),
              onTap: () => _onCategoryTap('배변'),
            ),
            ListTile(
              leading: Icon(Icons.more_horiz),
              title: Text('기타'),
              onTap: () => _onCategoryTap('기타'),
            ),
          ],
        );
      },
      shape: RoundedRectangleBorder(
        // 모서리가 둥근 테두리 설정
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      clipBehavior: Clip.antiAlias, // 테두리를 넘어서는 내용을 잘라냄
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('플리마켓', style: TextStyle(color: Colors.black)),
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture, // FutureBuilder에 Future를 연결합니다.
        builder: (BuildContext context, AsyncSnapshot<List<Product>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // 데이터 로딩 중인 경우 로딩 인디케이터를 표시합니다.
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // 에러가 발생한 경우 에러 메시지를 표시합니다.
            return Center(child: Text('오류가 발생했습니다: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            // 데이터가 없는 경우 메시지를 표시합니다.
            return Center(child: Text('상품이 없습니다.'));
          } else {
            // 데이터가 있는 경우 ListView를 빌드합니다.
            return ListView.separated(
              separatorBuilder: (context, index) => Divider(
                height: 1,
                thickness: 1.5,
                indent: 10,
                endIndent: 10,
              ),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final product = snapshot.data![index];
                String saleStatus = product.isSold ? "판매완료" : "판매중";

                return InkWell(
                  onTap: () async {
                    var productDetailData =
                        await productDetaileView(product.id);

                    if (productDetailData != null) {
                      Product productDetail =
                          Product.fromJson(productDetailData);
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) =>
                            ProductDetailPage(productDetail: productDetail),
                      ));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("상품의 상세 정보를 불러오는 데 실패했습니다."),
                        ),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: <Widget>[
                        // 이미지 표시
                        Image.memory(
                          product.imageBytes,
                          width: 100, // 이미지 크기 조정
                          height: 100,
                        ),
                        // 가로 간격
                        SizedBox(width: 10),
                        // 상품 정보 표시
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                product.title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('${product.price}원'),
                              Text(product.timeStamp),
                              Text(
                                saleStatus,
                                style: TextStyle(
                                  color: product.isSold
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          product.category,
                          style: TextStyle(
                            color: Colors.blue,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // 여기에 _showBottomSheet 함수를 호출하여 BottomSheet를 표시합니다.
          _showBottomSheet(context);
        },
        icon: Icon(Icons.add), // 버튼에 표시될 아이콘
        label: Text('글쓰기'), // 버튼 옆에 표시될 텍스트
        backgroundColor: Colors.orange,
      ),
    );
  }
}
