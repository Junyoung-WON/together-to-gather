import 'package:flutter/material.dart';
import 'package:smooth_star_rating/smooth_star_rating.dart';
import 'package:to_gather_together/pages/main_page.dart';
import 'package:to_gather_together/pages/walkTogether.dart';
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
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => PolylineMap()),
    );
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
            SmoothStarRating(
              allowHalfRating: true,
              onRated: (v) {
                setState(() {
                  rating = v;
                });
              },
              starCount: 5,
              rating: rating,
              size: 40.0,
              isReadOnly: false,
              color: Colors.yellow,
              borderColor: Colors.yellow,
              spacing: 0.0,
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
