import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/consts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;

class MapScreen extends StatefulWidget {
  final double destinationLatitude;
  final double destinationLongitude;

  const MapScreen({
    Key? key,
    required this.destinationLatitude,
    required this.destinationLongitude,
  }) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Set<Marker> _markers = {};
  Map<PolylineId, Polyline> _polylines = {};
  LatLng? _myLatLng;
  LatLng? _destinationLatLng;
  GoogleMapController? _mapController;
  double distanceInKm = 0.0;
  double estimatedTime = 0.0; 
  final String apiKey = GOOGLE_MAPS_APIKEY; 

  @override
  void initState() {
    super.initState();
    _destinationLatLng = LatLng(widget.destinationLatitude, widget.destinationLongitude);
    _initializeMapData();
  }

  Future<void> _initializeMapData() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("Location services are disabled.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("Location permissions are denied.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print("Location permissions are permanently denied. We cannot request permissions.");
      return;
    }

    try {
      Position myPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (mounted) {
        setState(() {
          _myLatLng = LatLng(myPosition.latitude, myPosition.longitude);
          _addMarkers();
        });
        
        _calculateDistance(_myLatLng!, _destinationLatLng!);
        
        List<LatLng> polylineCoordinates = await _getRoute();
        if (polylineCoordinates.isNotEmpty) {
          print("Polyline coordinates received: $polylineCoordinates");
          _addPolyline(polylineCoordinates);
        } else {
          print("Polyline coordinates list is empty.");
        }
      }
    } catch (e) {
      print("Error getting location: $e");
    }
  }


Future<List<LatLng>> _getRoute() async {
  if (_myLatLng == null || _destinationLatLng == null) {
    print("Source or destination coordinates are null. Cannot get route.");
    return [];
  }

  final String routesApiEndpoint = "https://routes.googleapis.com/directions/v2:computeRoutes";


  final Map<String, dynamic> requestBody = {
    "origin": {
      "location": {
        "latLng": {
          "latitude": _myLatLng!.latitude,
          "longitude": _myLatLng!.longitude,
        }
      }
    },
    "destination": {
      "location": {
        "latLng": {
          "latitude": _destinationLatLng!.latitude,
          "longitude": _destinationLatLng!.longitude,
        }
      }
    },
    "travelMode": "DRIVE",
    "routingPreference": "TRAFFIC_AWARE",
    "computeAlternativeRoutes": false,
    "languageCode": "en-US",
    "units": "METRIC"
  };

  
  final Map<String, String> headers = {
    'Content-Type': 'application/json',
    'X-Goog-Api-Key': apiKey,
    
    'X-Goog-FieldMask': 'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline,routes.legs.steps.navigationInstruction,routes.legs.steps.distanceMeters'
  };

  try {
    final response = await http.post(
      Uri.parse(routesApiEndpoint),
      headers: headers,
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final encodedPolyline = jsonResponse['routes'][0]['polyline']['encodedPolyline'];

      if (encodedPolyline != null) {
       
        PolylinePoints polylinePoints = PolylinePoints();
        List<PointLatLng> decodedPoints = polylinePoints.decodePolyline(encodedPolyline);
        return decodedPoints.map((p) => LatLng(p.latitude, p.longitude)).toList();
      }
    } else {
      print("Routes API Error: ${response.body}");
    }
  } catch (e) {
    print("Error calling Routes API: $e");
  }
  return [];
}
  void _addPolyline(List<LatLng> polylineCoordinates) {
    PolylineId id =  PolylineId("route");
    Polyline polyline = Polyline(
      polylineId: id,
      color: Colors.blue,
      width: 5,
      points: polylineCoordinates,
    );
    setState(() {
      _polylines[id] = polyline;
    });
  }

  void _addMarkers() {
    if (_myLatLng == null || _destinationLatLng == null) return;

    setState(() {
      _markers.add(
        Marker(
          markerId: const MarkerId("My Location"),
          position: _myLatLng!,
          infoWindow: const InfoWindow(title: "My Position"),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );

      _markers.add(
        Marker(
          markerId: const MarkerId("Destination"),
          position: _destinationLatLng!,
          infoWindow: const InfoWindow(title: "Destination"),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    });
  }

  void _calculateDistance(LatLng start, LatLng end) {
    double distance = Geolocator.distanceBetween(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    );
     print("Distance : $distance");
    setState(() {

      distanceInKm = distance /1000 ; 
      estimatedTime = (distanceInKm / 50) * 60; 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Current location'),
      ),
      body: _myLatLng == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _myLatLng!,
                    zoom: 14,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  markers: _markers,
                  polylines: Set<Polyline>.of(_polylines.values),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                ),
                Positioned(
                  bottom: 50,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Text(
                      "Distance: ${distanceInKm.toStringAsFixed(2)} KM\n"
                      "Estimated Time: ${estimatedTime.toStringAsFixed(1)} min",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}