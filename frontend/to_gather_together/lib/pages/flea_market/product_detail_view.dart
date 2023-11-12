import 'package:flutter/material.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/models/product.dart';
import 'package:to_gather_together/pages/main_page.dart';

class ProductDetailPage extends StatefulWidget {
  ProductDetailPage({super.key, required this.productDetail});
  
  final Product productDetail;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool _isButtonDisabled = false;

  void _toggleSalesStatus() async {
    if (_isButtonDisabled) return;
    setState(() {
      _isButtonDisabled =
          true; // Disable the button until the operation is complete
    });

    var result = await productSalesStatus(widget.productDetail.id);
    if (result != null) {
      setState(() {
        // Check if isSold is null, use false if it is, otherwise toggle the boolean value.
        widget.productDetail.isSold = !(widget.productDetail.isSold ?? false);
      });
    }

    setState(() {
      _isButtonDisabled = false; // Re-enable the button
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => MainPage(initialPageIndex: 1),
              ),
              (Route<dynamic> route) => false,
            );
          },
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Chip(
              label: Text(widget.productDetail.category),
              backgroundColor: Colors.lightBlueAccent,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Image.memory(
              widget.productDetail.imageBytes,
              height: 250.0,
              fit: BoxFit.cover,
            ),
            SizedBox(height: 8.0),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.productDetail.title,
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.0), // 상하 여백 추가
                  Text(
                    widget.productDetail.description, // 가정된 내용 필드 'content'
                    style: TextStyle(
                      fontSize: 18.0, // 'title'보다 작은 폰트 사이즈
                      fontWeight: FontWeight.normal, // 'title'보다 덜 두껍게
                    ),
                  ),
                ],
              ),
            ),
            Divider(),
            Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person, color: Colors.lightBlueAccent),
                  title: Text(widget.productDetail.nickname),
                  subtitle: Text(widget.productDetail.contact ?? "정보 없음"),
                  trailing: ElevatedButton(
                    onPressed: widget.productDetail.isOwner != true ||
                            _isButtonDisabled
                        ? null // This will disable the button
                        : _toggleSalesStatus, // This will be the function called on press if the button is enabled
                    child: Text(
                      widget.productDetail.isSold ?? false ? '판매완료' : '판매중',
                    ),
                    style: ElevatedButton.styleFrom(
                      primary: widget.productDetail.isSold ?? false
                          ? Colors.grey
                          : Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            Divider(),
            // ... 기존 코드
      
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                widget.productDetail.description,
                style: TextStyle(height: 1.5, fontSize: 16),
              ),
            ),
            SizedBox(height: 16.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '₩${widget.productDetail.price.toString()}',
                    style: TextStyle(
                      fontSize: 20.0,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.productDetail.timeStamp,
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Divider(),
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            ),
          ],
        ),
      ),
    );
  }
}
