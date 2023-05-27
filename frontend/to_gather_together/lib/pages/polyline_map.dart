import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:to_gather_together/http/http.dart';
import 'package:to_gather_together/widgets/custom_button.dart';

List<List<double>> coordinates = [
  [35.8389002, 128.7519774],
  [35.8388531, 128.7519054],
  [35.8388555, 128.7518975],
  [35.8388598, 128.7518993],
  [35.8388585, 128.7518928],
  [35.8388585, 128.7518927],
  [35.838852, 128.7518107],
  [35.8389249, 128.7519999]
];

List<LatLng> suggestionMap = coordinates
    .map((coordinate) => LatLng(coordinate[0], coordinate[1]))
    .toList();

class PolylineMap extends StatefulWidget {
  const PolylineMap({Key? key}) : super(key: key);

  @override
  State<PolylineMap> createState() => PolylineMapState();
}

class PolylineMapState extends State<PolylineMap> {
  GoogleMapController? _controller;
  StreamSubscription<Position>? _positionStreamSubscription;
  String? _mapStyle;
  double? _currentLatitude;
  double? _currentLongitude;
  List<Map<String, dynamic>> locations = [];
  Set<Polyline> _polylines = {};
  bool _isWalking = false;

  Future<void> _loadMapStyles() async {
    _mapStyle = await rootBundle.loadString('assets/map_styles.txt');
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
            zoom: 20,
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
          _currentLatitude = position.latitude;
          _currentLongitude = position.longitude;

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

  // This function draws a suggested polyline on the map.
  void _addSuggestedPolyline() {
    Polyline polyline = Polyline(
      polylineId: PolylineId("suggestedPoly"),
      color: Colors.orange, // Changed color to orange
      points: suggestionMap, // Changed to use suggestionMap
    );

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
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: <Widget>[
          TextButton(
            onPressed: () {
              print("Recommended trails button pressed");
              _addSuggestedPolyline();
            },
            child: Text(
              'Recommendations for trails',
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
                        onPressed: () {
                          print("Button pressed");
                        },
                        text: 'Pupton',
                      ),
                      SizedBox(height: 40),
                      CustomButton(
                        onPressed: () {
                          print("Button pressed");
                        },
                        text: 'Pupton',
                      ),
                      SizedBox(height: 40),
                      CustomButton(
                        onPressed: () {
                          print("Button pressed");
                        },
                        text: 'Pupton',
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
              'Recommend',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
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
            },
            label: Text(_isWalking ? 'End of walk' : 'Start of walk'),
            icon: Icon(Icons.directions_walk),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
