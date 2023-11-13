import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:to_gather_together/pages/main_page.dart';
import 'package:to_gather_together/pages/walking/walk_together.dart';
import 'package:to_gather_together/http/http.dart';

class StarRatingPage extends StatefulWidget {
  final String trailId;
  StarRatingPage({Key? key, required this.trailId}) : super(key: key);
  @override
  _StarRatingPageState createState() => _StarRatingPageState();
}

class _StarRatingPageState extends State<StarRatingPage> {
  double rating = 0.0;

  Future<void> sendRatingAndNavigate() async {
    String trailId = widget.trailId; // Use the trailId from the widget
    await sendStarRating(trailId, rating); // Call the sendStarRating function
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String expression;
    if (rating * 2 <= 3.0) {
      expression = '😞';
    } else if (rating * 2 <= 7.0) {
      expression = '🙂';
    } else {
      expression = '🤗';
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            RatingBar.builder(
              initialRating: rating,
              minRating: 1,
              allowHalfRating: true,
              itemCount: 5,
              itemBuilder: (context, _) => Icon(
                Icons.star,
                color: Colors.amber,
              ),
              onRatingUpdate: (rating) {
                setState(() {
                  this.rating = rating;
                });
              },
            ),
            SizedBox(height: 20.0),
            Text(
              '별점: ${rating * 2}', // 별 반개당 1점이므로 총 점수를 표시하기 위해선 2를 곱해야 합니다.
              style: TextStyle(fontSize: 30.0),
            ),
            SizedBox(height: 20.0),
            Text(
              '$expression',
              style: TextStyle(fontSize: 50.0),
            ),
            SizedBox(
              height: 20,
            ),
            ElevatedButton(
              onPressed: () {
                sendRatingAndNavigate(); // sendRatingAndNavigate 함수 호출
              },
              child: Text('확인'),
            ),
          ],
        ),
      ),
    );
  }
}
