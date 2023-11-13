import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/pages/walking/star_rating_page.dart';
import 'package:to_gather_together/widgets/checkbox_list.dart';
import 'package:to_gather_together/widgets/custom_button.dart';

List<List<double>> coordinates = [];

List<LatLng> suggestionMap = coordinates
    .map((coordinate) => LatLng(coordinate[0], coordinate[1]))
    .toList();

class PolylineMap extends StatefulWidget {
  const PolylineMap({Key? key}) : super(key: key);

  @override
  State<PolylineMap> createState() => PolylineMapState();
}

class PolylineMapState extends State<PolylineMap> {
  String? selectedTrailId;
  GoogleMapController? _controller;
  StreamSubscription<Position>? _positionStreamSubscription;
  String? _mapStyle;
  List<Map<String, dynamic>> locations = [];
  Set<Polyline> _polylines = {};
  bool _isWalking = false;
  List<int> trailIdList = [];
  List<String> newkeywordList = [];
  List<String> keywords = [];
  bool hasUserSelectedPath = false; //사용자가 추천경로 버튼을 눌렀는지 확인
  List<Map<String, dynamic>> mylocation = [];
  Map<String, bool> keywordList = {
    '도로': false,
    '큰도로': false,
    '숲': false,
    '공원': false,
    '운동장': false,
    '주거지역': false,
    '물': false,
    '건물': false,
    '학교': false,
  };
  Future<void> _loadMapStyles() async {
    _mapStyle = await rootBundle.loadString('assets/map_styles.txt');
  }

  Future<void> processResponseData(dynamic data) async {
    List<dynamic> recommendedPaths = data['recommended'];
    List<int> pathNumbers = [];
    List<List<String>> pathKeywords = [];

    for (var path in recommendedPaths) {
      int trailId = path[0];
      pathNumbers.add(trailId);

      List<String> keywords = [];
      for (int i = 1; i < path.length; i++) {
        keywords.add(path[i]);
      }
      pathKeywords.add(keywords);

      trailIdList.add(trailId);
      newkeywordList.add(keywords[0]);
    }

    print('Trail IDs: $trailIdList');
    print('First keyword of each path: $keywordList');
  }

  Future<void> getCurrentLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      mylocation.add({
        'latitude': position.latitude,
        'longitude': position.longitude,
      });
    }
  }

  void getLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      print(position);

      _controller?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 18.5,
          ),
        ),
      );
    }
  }

  void _toggleListening() {
    if (_positionStreamSubscription == null) {
      final positionStream = Geolocator.getPositionStream();
      _positionStreamSubscription = positionStream.handleError((error) {
        _positionStreamSubscription?.cancel();
        _positionStreamSubscription = null;
      }).listen((position) {
        print(position);
        setState(() {
          if (_isWalking) {
            locations.add({
              'latitude': position.latitude,
              'longitude': position.longitude,
            });
            print(locations);
            _addPolyline();
          }

          _controller?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(position.latitude, position.longitude),
                zoom: 18.5,
              ),
            ),
          );
        });
      });
    } else {
      _positionStreamSubscription?.cancel();
      _positionStreamSubscription = null;
    }
  }

  void _addPolyline() {
    List<LatLng> polylineCoordinates = locations
        .map((location) => LatLng(location['latitude'], location['longitude']))
        .toList();

    Polyline polyline = Polyline(
        polylineId: PolylineId("poly"),
        color: Color.fromARGB(255, 40, 122, 198),
        points: polylineCoordinates);

    setState(() {
      _polylines.add(polyline);
    });
  }

  void updateCoordinates(String trailId) async {
    var trailData = await viewRecommendedTrail(trailId, mylocation);
    print('@@@@@@@@@@@제발 좀  동작해라 $trailData');
    if (trailData != null) {
      selectedTrailId = trailId;
      setState(() {
        // Added setState() here
        hasUserSelectedPath = true;
        coordinates = trailData
            .map((e) => e.cast<double>())
            .toList()
            .cast<List<double>>();

        print('@@@@@@@@@@@ 하나하나 다 확인해보자 $coordinates');
        suggestionMap = coordinates
            .map((coordinate) => LatLng(coordinate[0], coordinate[1]))
            .toList();
        print('@@@@@@@@@@@ 이 중에 하나는 나오겠지 $suggestionMap');
        _addSuggestedPolyline();
      });
    }
  }

  // This function draws a suggested polyline on the map.
  void _addSuggestedPolyline() {
    Polyline polyline = Polyline(
      polylineId: PolylineId("suggestedPoly"),
      color: Colors.orange, // Changed color to orange
      points: suggestionMap, // Changed to use suggestionMap
    );

    print('진짜 이게 똑바로 맞으면 동기화 문제일 수도 ? $polyline');
    setState(() {
      _polylines.add(polyline);
    });
  }

  @override
  void initState() {
    super.initState();
    _loadMapStyles();
    getLocation();
    _toggleListening();
  }

  @override
  void dispose() {
    super.dispose();
    _positionStreamSubscription?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: <Widget>[
          TextButton(
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                        title: Text('키워드 선택'),
                        content: SizedBox(
                          height: 250,
                          child: SingleChildScrollView(
                            child: CheckboxList(
                              initialKeywords: keywordList,
                              onSelectedKeywordsChange: (selectedKeywords) {
                                keywords = selectedKeywords;
                              },
                            ),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              keywords = [];
                              for (var key in keywordList.keys) {
                                if (keywordList[key]!) {
                                  keywords.add(key);
                                }
                              }
                              await getCurrentLocation();
                              await sendKeyword(
                                  keywords, mylocation, processResponseData);
                              setState(() {});
                              Navigator.pop(context);
                            },
                            child: Text('확인'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, '닫기'),
                            child: Text('닫기'),
                          ),
                        ],
                      ));
            },
            child: Text(
              '산책 키워드 선택',
              style: TextStyle(color: Colors.black),
            ),
          ),
          TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('추천경로'),
                  content: Column(
                    children: [
                      SizedBox(height: 40),
                      CustomButton(
                        onPressed: () async {
                          print("Button pressed");
                          await getCurrentLocation();
                          updateCoordinates(trailIdList[0].toString());
                          Navigator.pop(context);
                        },
                        text: newkeywordList.length > 0
                            ? newkeywordList[0]
                            : '버튼',
                      ),
                      SizedBox(height: 40),
                      CustomButton(
                        onPressed: () async {
                          print("Button pressed");
                          await getCurrentLocation();
                          updateCoordinates(trailIdList[1].toString());
                          Navigator.pop(context);
                        },
                        text: newkeywordList.length > 1
                            ? newkeywordList[1]
                            : 'Pupton',
                      ),
                      SizedBox(height: 40),
                      CustomButton(
                        onPressed: () async {
                          print("Button pressed");
                          await getCurrentLocation();
                          updateCoordinates(trailIdList[2].toString());
                          Navigator.pop(context);
                        },
                        text: newkeywordList.length > 2
                            ? newkeywordList[2]
                            : 'Pupton',
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, 'Close'),
                      child: Text('Close'),
                    ),
                  ],
                ),
              );
            },
            child: Text(
              '산책로 추천',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(35.838906, 128.751986),
          zoom: 18.5,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        mapType: MapType.normal,
        onMapCreated: (GoogleMapController controller) {
          _controller = controller;
          if (_mapStyle != null) {
            controller.setMapStyle(_mapStyle!);
          }
          getLocation();
        },
        polylines: _polylines,
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 30),
        child: SizedBox(
          child: FloatingActionButton.extended(
            onPressed: () {
              if (_isWalking) {
                _addSuggestedPolyline();
              }
              setState(() {
                _isWalking = !_isWalking;
                if (!_isWalking) {
                  print('The walk has ended. The saved locations are:');
                  for (var location in locations) {
                    print(
                        'Latitude: ${location['latitude']}, Longitude: ${location['longitude']}');
                  }
                  print(
                      "@@@@@@@@@@Records saved up to this point@@@@@@@@@@@@@@@@@");
                  sendLocations(locations);
                  locations.clear();
                  print(
                      "@@@@@@@@@@@@@@location initialization successful@@@@@@@@@@@");
                  _polylines.clear();
                }
              });
              if (!_isWalking && hasUserSelectedPath) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          StarRatingPage(trailId: selectedTrailId ?? "")),
                );
                hasUserSelectedPath = false;
              }
            },
            label: Text(_isWalking ? '산책 종료' : '산책 시작'),
            icon: Icon(Icons.directions_walk),
            backgroundColor: _isWalking ? Colors.red : Colors.orange,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
