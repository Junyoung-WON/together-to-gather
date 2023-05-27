import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';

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

  Future<void> _loadMapStyles() async {
    _mapStyle = await rootBundle.loadString('assets/map_styles.txt');
  }

  void getLocation() async {
    //처음 앱이 실행될 때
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
          locations.add({
            'latitude': position.latitude,
            'longitude': position.longitude,
          });
          print(locations);
          _addPolyline();

          // Animate the camera to the new position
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
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(35.838906, 128.751986), // Placeholder until user's location is determined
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
    );
  }
}
