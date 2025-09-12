


import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model_old.dart';
import '../../../../services/api_service.dart';

class MapViewModel extends ChangeNotifier {
  GoogleMapController? _mapController;
  LocationModel? _currentLocation;

  Set<Marker> _markers = {};
  Set<Polygon> _polygons = {};
  Set<Circle> _circles = {};
  Set<Marker> _polygonHandles = {};
  bool _isCircleMode = false;
  double _radius = 100.0;

  double searchRange = 200; // in meters
  List<LocationModel> nearbyPOIs = [];

  List<LatLng> _polygonPoints = [];
  List<LatLng> get polygonPoints => _polygonPoints;

  bool get isCircleMode => _isCircleMode;

  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;

  List<LocationModel> _dbSearchResults = [];
  List<LocationModel> get dbSearchResults => _dbSearchResults;
  String searchMode = 'google';

  bool get hasMoreData => _currentPage < _totalPages;
  bool get isLoading => _isLoadingMore;


  // Getters
  GoogleMapController? get mapController => _mapController;
  LocationModel? get currentLocation => _currentLocation;
  Set<Marker> get markers => _markers;
  Set<Polygon> get polygons => _polygons;
  Set<Circle> get circles => _circles;
  Set<Marker> get polygonHandles => _polygonHandles;
  double get radius => _radius;


  List<LocationModel> _filteredNearby = [];
  List<LocationModel> get filteredNearby => _filteredNearby;

  // LocationModel? _selectedStoppage;
  // LocationModel? get selectedStoppage => _selectedStoppage;
  // set selectedStoppage(LocationModel? value) {
  //   _selectedStoppage = value;
  //   notifyListeners();
  // }



  void setFilteredNearby(List<LocationModel> results) {
    _filteredNearby = results;
    notifyListeners();
  }


  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }



  Future<void> fetchCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    String name = "My Location";
    String address = 'Unknown location';
    String stoppageCode = '';
    int id = -1;

    if (searchMode == 'database') {
      // Fetch nearest stoppage from DB
      final nearest = await fetchNearestStoppageFromDB(
        position.latitude,
        position.longitude,
      );

      if (nearest != null) {
        name = nearest.name;
        address = nearest.address;
        stoppageCode = nearest.stoppageCode;
        id = nearest.id;
      }
    } else {
      // Google Mode: Reverse Geocoding for address/name
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final place = placemarks.first;
      name = place.name ?? place.street ?? 'Unknown place';
      address = '${place.street ?? ''}, ${place.locality ?? ''}'.trim();

      // Optionally: Fetch nearby POIs from Google Places API
      await fetchNearbyPOIsFromGoogle(
        LocationModel(
          latitude: position.latitude,
          longitude: position.longitude,
          address: address,
          name: name,
          stoppageCode: '',
          id: id,
        ),
      );
    }

    _currentLocation = LocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
      name: name,
      stoppageCode: stoppageCode,
      id: id,
    );

    _addMainMarker();
    notifyListeners();
  }




  // Future<LocationModel?> fetchNearestStoppageFromDB(double lat, double lng) async {
  //   try {
  //     final response = await ApiService().getRequest<Map<String, dynamic>>(
  //       'stoppage.php',
  //       queryParams: {'search': ''}, // You may update this based on your API
  //       includeTokenInQuery: true,
  //       onSuccess: (data) => data,
  //     );
  //
  //     if (response['status'] != 'success') return null;
  //
  //     LocationModel? nearest;
  //     double minDistance = double.infinity;
  //
  //     response.forEach((key, value) {
  //       if (int.tryParse(key) != null) {
  //         final stoppageLat = double.tryParse(value['latitude'].toString()) ?? 0.0;
  //         final stoppageLng = double.tryParse(value['longitude'].toString()) ?? 0.0;
  //
  //         final distance = _calculateDistance(lat, lng, stoppageLat, stoppageLng);
  //
  //         if (distance < minDistance) {
  //           minDistance = distance;
  //           nearest = LocationModel(
  //             id: int.tryParse(value['id'].toString()) ?? -1,
  //             latitude: stoppageLat,
  //             longitude: stoppageLng,
  //             name: value['name'] ?? 'Unknown',
  //             address: '', // API doesn't return it
  //             stoppageCode: value['stoppage_code'] ?? '',
  //           );
  //         }
  //       }
  //     });
  //
  //     return nearest;
  //   } catch (e) {
  //     print("Error fetching nearest stoppage: $e");
  //     return null;
  //   }
  // }

  Future<LocationModel?> fetchNearestStoppageFromDB(double lat, double lng) async {
    try {
      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppage.php',
        queryParams: {'search': ''},
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );

      if (response['status'] != 'success' || response['stoppages'] == null) return null;

      final List<dynamic> stoppages = response['stoppages'];
      LocationModel? nearest;
      double minDistance = double.infinity;

      for (var s in stoppages) {
        final stoppageLat = double.tryParse(s['latitude'].toString()) ?? 0.0;
        final stoppageLng = double.tryParse(s['longitude'].toString()) ?? 0.0;

        final distance = _calculateDistance(lat, lng, stoppageLat, stoppageLng);

        if (distance < minDistance) {
          minDistance = distance;
          nearest = LocationModel(
            id: int.tryParse(s['id'].toString()) ?? -1,
            latitude: stoppageLat,
            longitude: stoppageLng,
            name: s['name'] ?? 'Unknown',
            address: '', // API doesn't return it
            stoppageCode: s['stoppage_code'] ?? '',
          );
        }
      }

      return nearest;
    } catch (e) {
      print("Error fetching nearest stoppage: $e");
      return null;
    }
  }




  void _addMainMarker() {
    if (_currentLocation == null) return;

    _markers = {
      Marker(
        markerId: const MarkerId("current_location"),
        position:
        LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
        icon: BitmapDescriptor.defaultMarker,
      ),
    };
  }

  void showCircle() {
    _isCircleMode = true;
    _polygons.clear();
    _polygonHandles.clear();

    if (_currentLocation != null) {
      _circles = {
        Circle(
          circleId: const CircleId("circle"),
          center: LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
          radius: _radius,
          strokeColor: Colors.blue,
          fillColor: Colors.blue.withOpacity(0.2),
          strokeWidth: 2,
        ),
      };
    }
    notifyListeners();
  }

  void updateRadius(double value) {
    _radius = value;
    if (_isCircleMode) showCircle();
    notifyListeners();
  }

  Future<BitmapDescriptor> _createHandleIcon() async {
    final size = SizeConfig.adaptiveWidth(40).toInt(); // adaptive canvas size
    final radius = SizeConfig.adaptiveWidth(12); // adaptive dot radius

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..color = Colors.orange;

    // Draw bigger dot
    canvas.drawCircle(Offset(size / 2, size / 2), radius, paint);

    final picture = recorder.endRecording();
    final img = await picture.toImage(size, size);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(bytes);
  }

  void showPolygon() async {
    _isCircleMode = false;
    _circles.clear();
    _polygonHandles.clear();
    if (_currentLocation == null) return;

    final center = LatLng(_currentLocation!.latitude, _currentLocation!.longitude);
    const offset = 0.001;

    _polygonPoints = [
      LatLng(center.latitude + offset, center.longitude + offset),
      LatLng(center.latitude + offset, center.longitude - offset),
      LatLng(center.latitude - offset, center.longitude - offset),
      LatLng(center.latitude - offset, center.longitude + offset),
    ];

    _polygons = {
      Polygon(
        polygonId: const PolygonId("polygon"),
        points: _polygonPoints,
        strokeColor: Colors.red,
        fillColor: Colors.red.withOpacity(0.3),
        strokeWidth: 2,
      )
    };

    final icon = await _createHandleIcon();

    _polygonHandles = _polygonPoints.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;
      return Marker(
        markerId: MarkerId("handle_$index"),
        position: point,
        draggable: true,
        icon: icon,
        anchor: const Offset(0.5, 0.5),
        onDragEnd: (newPos) {
          _polygonPoints[index] = newPos;
          _updatePolygon();
        },
      );
    }).toSet();

    notifyListeners();
  }

  void _updatePolygon() {
    _polygons = {
      Polygon(
        polygonId: const PolygonId("polygon"),
        points: _polygonPoints,
        strokeColor: Colors.red,
        fillColor: Colors.red.withOpacity(0.3),
        strokeWidth: 2,
      )
    };

    notifyListeners();
  }


  Future<void> goToSearchLocation(LatLng target) async {
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, 16));

    String name = 'Selected Location';
    String address = 'Unknown location';
    String stoppageCode = '';
    int id = -1;

    final placemarks = await placemarkFromCoordinates(
      target.latitude,
      target.longitude,
    );

    final place = placemarks.first;
    address = '${place.street ?? ''}, ${place.locality ?? ''}'.trim();

    if (searchMode == 'database') {
      final nearest = await fetchNearestStoppageFromDB(
        target.latitude,
        target.longitude,
      );

      if (nearest != null) {
        name = nearest.name;
        stoppageCode = nearest.stoppageCode;
        id = nearest.id;
      }
    } else {
      // Use geocoded name in Google mode
      name = place.name ?? place.street ?? 'Selected Location';

      // Optionally: fetch POIs in Google mode
      await fetchNearbyPOIsFromGoogle(
        LocationModel(
          latitude: target.latitude,
          longitude: target.longitude,
          address: address,
          name: name,
          stoppageCode: '',
          id: -1,
        ),
      );
    }

    _currentLocation = LocationModel(
      latitude: target.latitude,
      longitude: target.longitude,
      address: address,
      name: name,
      stoppageCode: stoppageCode,
      id: id,
    );

    _addMainMarker();
    notifyListeners();
  }




  // List<LocationModel> _dbSearchResults = [];
  // List<LocationModel> get dbSearchResults => _dbSearchResults;
  //
  // String searchMode = 'google'; // default

  void setSearchMode(String mode) {
    searchMode = mode;
    notifyListeners();
  }

//Fetch from API and convert to List<LocationModel>
//   Future<void> fetchStoppagesFromDB(String query) async {
//     if (query.isEmpty) {
//       _dbSearchResults = [];
//       notifyListeners();
//       return;
//     }
//
//     try {
//       final response = await ApiService().getRequest<Map<String, dynamic>>(
//         'stoppage.php',
//         queryParams: {'search': query},
//         onSuccess: (data) => data,
//         includeTokenInQuery: true,
//       );
//
//       print("Raw API response: $response");
//
//       if (response['status'] == 'success') {
//         // Collect all numeric keys and convert to LocationModel
//         final List<LocationModel> results = [];
//         response.forEach((key, value) {
//           if (int.tryParse(key) != null) {
//             results.add(LocationModel(
//               id: int.tryParse(value['id'].toString()) ?? 0,
//               latitude: double.tryParse(value['latitude'].toString()) ?? 0.0,
//               longitude: double.tryParse(value['longitude'].toString()) ?? 0.0,
//               name: value['name'] ?? 'Unknown',
//               address: '', // address not in API
//               stoppageCode: value['stoppage_code'] ?? '', // address not in API
//             ));
//           }
//         });
//         _dbSearchResults = results;
//       } else {
//         _dbSearchResults = [];
//       }
//
//       print("DB results: $_dbSearchResults");
//
//       notifyListeners();
//     } catch (e) {
//       print("Error fetching DB results: $e");
//       _dbSearchResults = [];
//       notifyListeners();
//     }
//   }

  Future<void> fetchStoppagesFromDB(String query, {bool loadMore = false}) async {
    if (query.isEmpty) {
      _dbSearchResults = [];
      _currentPage = 1;
      _totalPages = 1;
      notifyListeners();
      return;
    }

    if (loadMore) {
      if (_isLoadingMore || !hasMoreData) return;
      _isLoadingMore = true;
      notifyListeners();
      _currentPage += 1;
    } else {
      _currentPage = 1;
      _totalPages = 1;
      _dbSearchResults.clear();  // 🧹 clear previous results
      notifyListeners();
    }


    try {
      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppage.php',
        queryParams: {
          'search': query,
          'page': _currentPage.toString(),
          'limit': '20',
        },
        onSuccess: (data) => data,
        includeTokenInQuery: true,
      );

      print("DB SEARCH RESPONSE: $response");

      List<LocationModel> newResults = [];

      if (response['status'] == 'success') {
        if (response.containsKey('stoppages')) {
          // ✅ New format with 'stoppages' list
          newResults = (response['stoppages'] as List)
              .map((item) => LocationModel(
            id: int.tryParse(item['id'].toString()) ?? 0,
            latitude: double.tryParse(item['latitude'].toString()) ?? 0.0,
            longitude: double.tryParse(item['longitude'].toString()) ?? 0.0,
            name: item['name'] ?? 'Unknown',
            address: '',
            stoppageCode: item['stoppage_code'] ?? '',
          ))
              .toList();

          _totalPages = response['pagination']?['total_pages'] ?? 1;
        } else {
          // ✅ Old format with numbered keys
          response.forEach((key, value) {
            if (int.tryParse(key) != null && value is Map<String, dynamic>) {
              newResults.add(LocationModel(
                id: int.tryParse(value['id'].toString()) ?? 0,
                latitude: double.tryParse(value['latitude'].toString()) ?? 0.0,
                longitude: double.tryParse(value['longitude'].toString()) ?? 0.0,
                name: value['name'] ?? 'Unknown',
                address: '',
                stoppageCode: value['stoppage_code'] ?? '',
              ));
            }
          });

          _totalPages = 1; // fallback
        }
      }

      _dbSearchResults.addAll(newResults);
      notifyListeners();
    } catch (e) {
      print("Error fetching stoppages: $e");
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }





  ///nearby stoppage



  Future<void> fetchNearbyStoppagesFromDB(
      LocationModel selectedStoppage, {
        required double searchRange, // ← Make sure to pass this when calling
        required Function(List<LocationModel>) onSuccess,
      }) async {
    try {
      final queryParams = {
        'stoppage_id': selectedStoppage.id.toString(),
      };

      print('Query Params: $queryParams');

      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppage.php',
        queryParams: queryParams,
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );

      print("API Response: $response");

      if (response['status'] != 'success' || response['nearby_stoppages'] == null) {
        print("No nearby stoppages found or request failed.");
        nearbyPOIs = [];
        notifyListeners();
        onSuccess([]);
        return;
      }

      final rawNearby = response['nearby_stoppages'];
      if (rawNearby is! List) {
        print("Unexpected data format for nearby_stoppages.");
        nearbyPOIs = [];
        notifyListeners();
        onSuccess([]);
        return;
      }

      final List<LocationModel> nearbyList = [];

      for (var s in rawNearby) {
        if (s is Map<String, dynamic>) {
          final lat = double.tryParse(s['latitude']?.toString() ?? '');
          final lng = double.tryParse(s['longitude']?.toString() ?? '');

          if (lat == null || lng == null) continue;

          final distanceKm = _calculateDistance(
            selectedStoppage.latitude,
            selectedStoppage.longitude,
            lat,
            lng,
          );

          if (distanceKm * 1000 <= searchRange) {
            nearbyList.add(LocationModel(
              id: int.tryParse(s['id']?.toString() ?? '') ?? 0,
              latitude: lat,
              longitude: lng,
              name: s['name'] ?? 'Unknown',
              address: '',
              stoppageCode: s['stoppage_code'] ?? '',
            ));
          }
        }
      }

      nearbyPOIs = nearbyList;
      _updatePOIMarkers();
      notifyListeners();
      print("Filtered Nearby Stoppages: ${nearbyList.length}");
      onSuccess(nearbyList);
    } catch (e, stacktrace) {
      print("Error fetching nearby stoppages: $e");
      print(stacktrace);
      nearbyPOIs = [];
      notifyListeners();
      onSuccess([]);
    }
  }




  Future<void> fetchNearbyPOIsFromGoogle(LocationModel location, {int radius = 200}) async {
    try {
      final query = "bus stop|landmark"; // keywords
      final radius = searchRange.toInt(); // in meters

      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];

      if (apiKey == null || apiKey.isEmpty) {
        print("Google Maps API key is missing in .env file.");
        nearbyPOIs = [];
        notifyListeners();
        return;
      }

      final url = Uri.parse(
        "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
            "?location=${location.latitude},${location.longitude}"
            "&radius=$radius"
            "&keyword=${Uri.encodeComponent(query)}"
            "&key=$apiKey",
      );

      final res = await http.get(url);

      if (res.statusCode != 200) {
        print("HTTP error: ${res.statusCode}");
        nearbyPOIs = [];
        notifyListeners();
        return;
      }

      final data = json.decode(res.body);

      if (data['status'] != 'OK') {
        print("Google Places API error: ${data['status']} - ${data['error_message'] ?? 'No message'}");
        nearbyPOIs = [];
        notifyListeners();
        return;
      }

      final List<LocationModel> poiList = [];

      for (var place in data['results']) {
        final loc = place['geometry']['location'];

        poiList.add(LocationModel(
          id: 0,
          latitude: loc['lat'],
          longitude: loc['lng'],
          name: place['name'] ?? 'Unknown',
          address: place['vicinity'] ?? '',
          stoppageCode: '', // Not applicable for Google POIs
        ));
      }

      nearbyPOIs = poiList;
      _updatePOIMarkers();
      notifyListeners();

    } catch (e) {
      print("Exception in fetchNearbyPOIsFromGoogle: $e");
      nearbyPOIs = [];
      notifyListeners();
    }
  }

  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371;
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a =
        (sin(dLat / 2) * sin(dLat / 2)) +
            cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) *
                (sin(dLng / 2) * sin(dLng / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _deg2rad(double deg) => deg * (pi / 180);

  void _updatePOIMarkers() {
    final BitmapDescriptor poiIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);

    Set<Marker> poiMarkers = nearbyPOIs.map((poi) {
      return Marker(
        markerId: MarkerId('poi_${poi.stoppageCode.isNotEmpty ? poi.stoppageCode : poi.name}'),
        position: LatLng(poi.latitude, poi.longitude),
        icon: poiIcon,
        infoWindow: InfoWindow(title: poi.name, snippet: poi.address),
      );
    }).toSet();

    _markers.removeWhere((m) => m.markerId.value.startsWith('poi_'));
    _markers.addAll(poiMarkers);
    notifyListeners();
  }



  void clearNearbyMarkers() {
    _markers.removeWhere((m) => m.markerId.value.startsWith('poi_'));
    nearbyPOIs = [];
    notifyListeners();
  }

}
