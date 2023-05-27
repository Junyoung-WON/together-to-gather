import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:to_gather_together/http/http.dart';

class PolylineMap extends StatefulWidget {
  const PolylineMap({Key? key}) : super(key: key);

  @override
  State<PolylineMap> createState() => PolylineMapState();
}

class PolylineMapState extends State<PolylineMap> {
  // 지도 및 위치를 처리하는 데 필요한 변수들입니다.
  GoogleMapController? _controller;
  StreamSubscription<Position>? _positionStreamSubscription;
  String? _mapStyle;
  double? _currentLatitude;
  double? _currentLongitude;
  List<Map<String, dynamic>> locations = [];
  Set<Polyline> _polylines = {};
  bool _isWalking = false; // polyline 그리기를 시작할 때를 제어하는 변수

  // 파일에서 맵 스타일을 로드하는 함수입니다.
  Future<void> _loadMapStyles() async {
    _mapStyle = await rootBundle.loadString('assets/map_styles.txt');
  }

  // 현재 위치를 얻고 업데이트하는 함수입니다.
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
            zoom: 20,
          ),
        ),
      );
    }
  }

  // 위치 업데이트를 수신하도록 설정하는 함수입니다.
  void _toggleListening() {
    if (_positionStreamSubscription == null) {
      final positionStream = Geolocator.getPositionStream();
      _positionStreamSubscription = positionStream.handleError((error) {
        _positionStreamSubscription?.cancel();
        _positionStreamSubscription = null;
      }).listen((position) {
        print(position);
        setState(() {
          _currentLatitude = position.latitude;
          _currentLongitude = position.longitude;

          // 사용자가 걷기 시작하면 위치를 저장하고 polyline을 그립니다.
          if (_isWalking) {
            locations.add({
              'latitude': position.latitude,
              'longitude': position.longitude,
            });
            print(locations);
            _addPolyline();
          }

          // 카메라를 새 위치로 이동합니다.
          _controller?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(position.latitude, position.longitude),
                zoom: 20,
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

  // 지도에 polyline을 그리는 함수입니다.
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

  // 초기화시 맵 스타일을 로드하고 현재 위치를 얻으며 위치 업데이트를 수신합니다.
  @override
  void initState() {
    super.initState();
    _loadMapStyles();
    getLocation();
    _toggleListening();
  }

  // 위젯이 해제될 때 위치 업데이트 수신을 취소합니다.
  @override
  void dispose() {
    super.dispose();
    _positionStreamSubscription?.cancel();
  }

  // 위젯 트리를 구성하는 함수입니다.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(35.838906, 128.751986),
          zoom: 20,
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
              setState(() {
                _isWalking = !_isWalking;

                // If the walk ends, print out the locations.
                if (!_isWalking) {
                  print('The walk has ended. The saved locations are:');
                  for (var location in locations) {
                    print(
                        'Latitude: ${location['latitude']}, Longitude: ${location['longitude']}');
                  }

                  print("@@@@@@@@@@여기까지가 저장된 기록@@@@@@@@@@@@@@@@@@");

                  sendLocations(locations);

                  locations.clear();
                  print("@@@@@@@@@@@@@@location 초기화 성공@@@@@@@@@@@");
                }
              });
            },
            label: Text(_isWalking ? '산책 종료' : '산책 시작'),
            icon: Icon(Icons.directions_walk),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
