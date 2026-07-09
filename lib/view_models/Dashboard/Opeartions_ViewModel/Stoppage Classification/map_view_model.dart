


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
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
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

  LatLng? _selectedPosition;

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
  LatLng? get selectedPosition => _selectedPosition;


  List<LocationModel> _filteredNearby = [];
  List<LocationModel> get filteredNearby => _filteredNearby;


  void setFilteredNearby(List<LocationModel> results) {
    _filteredNearby = results;
    notifyListeners();
  }


  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void updateMarkerPosition(LatLng newPosition) {
    _selectedPosition = newPosition;
    notifyListeners();
  }

  void setRadius(double radius) {
    _radius = radius;
    notifyListeners();
  }

  void updateCircleRadius(double newRadius) {
    _radius = newRadius;
    showCircle(); // redraw the circle
  }

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  bool isInsideRadius(LatLng center, LatLng point, double radiusMeters) {
    final distance = Geolocator.distanceBetween(
      center.latitude, center.longitude,
      point.latitude, point.longitude,
    );
    return distance <= radiusMeters;
  }

///working code
//   Future<void> fetchCurrentLocation() async {
//     final position = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//
//     String name = "My Location";
//     String address = 'Unknown location';
//     String stoppageCode = '';
//     int id = -1;
//
//     if (searchMode == 'database') {
//       // Fetch nearest stoppage from DB
//       final nearest = await fetchNearestStoppageFromDB(
//         position.latitude,
//         position.longitude,
//       );
//
//       if (nearest != null) {
//         name = nearest.name;
//         address = nearest.address;
//         stoppageCode = nearest.stoppageCode;
//         id = nearest.id;
//         _currentLocation = nearest;
//       }
//     } else {
//       // Google Mode: Reverse Geocoding for address/name
//       final placemarks = await placemarkFromCoordinates(
//         position.latitude,
//         position.longitude,
//       );
//
//       final place = placemarks.first;
//       name = place.name ?? place.street ?? 'Unknown place';
//       address = '${place.street ?? ''}, ${place.locality ?? ''}'.trim();
//
//       // Optionally: Fetch nearby POIs from Google Places API
//       await fetchNearbyPOIsFromGoogle(
//         LocationModel(
//           id: id,
//           name: name,
//           stoppageCategory: 'Unknown', // default
//           radius: 0,
//           stoppageCode: '',
//           suffix: '', // default
//           parentId: 0, // default
//           parentName: null,
//           latitude: position.latitude,
//           longitude: position.longitude,
//           address: address,
//           districtRegion: '', // default
//           districtCode: '', // default
//           stateCode: null,
//           towardsDirections: '', // default
//           nearbyLandmarks: '', // default
//           stoppageDescription: null,
//           bqsType: '', // default
//           noOfBqs: 0, // default
//           alias: '', // default
//           newCode: '', // default
//           wheelchairAccessible: '', // default
//           stoppageStatus: '', // default
//           SurveyStatus: '',
//           ApprovedStatus: '',
//           shapeType: '',
//           shapeCoordinates: '', // default
//           images: '', // default
//           planner: null,
//         ),
//       );
//     }
//
//     // _currentLocation = LocationModel(
//     //   latitude: position.latitude,
//     //   longitude: position.longitude,
//     //   address: address,
//     //   name: name,
//     //   stoppageCode: stoppageCode,
//     //   id: id,
//     //   radius: radius,
//     //   ApprovedStatus: '',
//     //   SurveyStatus: '',
//     //   shapeType: '',
//     _currentLocation = LocationModel(
//       id: id,
//       name: name,
//       stoppageCategory: 'Unknown', // default value
//       radius: radius,
//       stoppageCode: stoppageCode,
//       suffix: '', // default
//       parentId: 0, // default
//       parentName: null,
//       latitude: position.latitude,
//       longitude: position.longitude,
//       address: address,
//       districtRegion: '', // default
//       districtCode: '', // default
//       stateCode: null,
//       towardsDirections: '', // default
//       nearbyLandmarks: '', // default
//       stoppageDescription: null,
//       bqsType: '', // default
//       noOfBqs: 0, // default
//       alias: '', // default
//       newCode: '', // default
//       wheelchairAccessible: '', // default
//       stoppageStatus: '', // default
//       SurveyStatus: '',
//       ApprovedStatus: '',
//       shapeType: '',
//       shapeCoordinates: '', // default
//       images: '', // default
//       planner: null,
//     );
//
//     _addMainMarker();
//
//     // _currentLocation = poi;
//     notifyListeners();
//   }

  Future<void> fetchCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    LocationModel? location;

    if (searchMode == 'database') {
      // Fetch nearest stoppage from DB
      final nearest = await fetchNearestStoppageFromDB(
        position.latitude,
        position.longitude,
      );

      if (nearest != null) {
        location = nearest; // Use DB-fetched stoppage directly
      }
    }

    if (location == null) {
      // Google Mode or fallback
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final place = placemarks.first;
      final name = place.name ?? place.street ?? 'My Location';
      final address = '${place.street ?? ''}, ${place.locality ?? ''}'.trim();

      location = LocationModel(
        id: -1,
        name: name,
        stoppageCategory: 'Unknown',
        radius: radius,
        stoppageCode: '',
        suffix: '',
        parentId: 0,
        parentName: null,
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
        districtRegion: '',
        districtCode: '',
        stateCode: null,
        towardsDirections: '',
        nearbyLandmarks: '',
        stoppageDescription: null,
        bqsType: '',
        noOfBqs: 0,
        alias: '',
        newCode: '',
        wheelchairAccessible: '',
        stoppageStatus: '',
        SurveyStatus: '',
        ApprovedStatus: '',
        shapeType: '',
        shapeCoordinates: '',
        images: '',
        planner: null,
      );

      // Optionally fetch nearby POIs
      await fetchNearbyPOIsFromGoogle(location, radius: searchRange.toInt());
    }

    _currentLocation = location;
    _addMainMarker();
    notifyListeners();
  }


  Future<LocationModel?> fetchNearestStoppageFromDB(double lat, double lng) async {
    try {
      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppageNew.php',
        queryParams: {'search': ''}, // You may update this based on your API
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );

      if (response['status'] != 'success') return null;

      LocationModel? nearest;
      double minDistance = double.infinity;

      double parseDouble(dynamic val) {
        if (val == null) return 0.0;
        if (val is int) return val.toDouble();
        if (val is double) return val;
        return double.tryParse(val.toString()) ?? 0.0;
      }

      response.forEach((key, value) {
        if (int.tryParse(key) != null) {
          final stoppageLat = parseDouble(value['latitude'].toString()) ?? 0.0;
          final stoppageLng = parseDouble(value['longitude'].toString()) ?? 0.0;
          final stoppageRadius = parseDouble(value['radius']);

          final distance = _calculateDistance(lat, lng, stoppageLat, stoppageLng);

          if (distance < minDistance) {
            minDistance = distance;
            nearest = LocationModel(
              id: int.tryParse(value['id'].toString()) ?? -1,
              name: value['name'] ?? 'Unknown',
              stoppageCategory: value['stoppage_category'] ?? 'Unknown',
              radius: stoppageRadius,
              stoppageCode: value['stoppage_code'] ?? '',
              suffix: value['suffix'] ?? '',
              parentId: int.tryParse(value['parent_id']?.toString() ?? '0') ?? 0,
              parentName: value['parent_name'],
              latitude: stoppageLat,
              longitude: stoppageLng,
              address: value['stoppage_code'] ?? '', // or '' if you want
              districtRegion: value['district_region'] ?? '',
              districtCode: value['district_code'] ?? '',
              stateCode: value['state_code'],
              towardsDirections: value['towards_directions'] ?? '',
              nearbyLandmarks: value['nearby_landmarks'] ?? '',
              stoppageDescription: value['stoppage_description'],
              bqsType: value['bqs_type'] ?? '',
              noOfBqs: int.tryParse(value['no_of_bqs']?.toString() ?? '0') ?? 0,
              alias: value['alias'] ?? '',
              newCode: value['new_code'] ?? '',
              wheelchairAccessible: value['wheelchair_accessible'] ?? '',
              stoppageStatus: value['stoppage_status'] ?? '',
              SurveyStatus: value['survey_status'] ?? '',
              ApprovedStatus: value['approval_status'] ?? '',
              shapeType: value['shape_type'] ?? '',
              shapeCoordinates: value['shape_coordinates'] ?? '',
              images: (value['images'] is List)
                  ? jsonEncode(value['images'])
                  : '[]',
              planner: value['planner'],
            );

          }
        }
      });

      return nearest;
    } catch (e) {
      print("Error fetching nearest stoppage: $e");
      return null;
    }
  }

  Future<void> _addMainMarker() async {
    if (_currentLocation == null) return;

    final BitmapDescriptor amberIcon =
    BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    final BitmapDescriptor greenIcon =
    BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
    final BitmapDescriptor violetIcon =
    BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);

    BitmapDescriptor poiIcon;

    // Conditional logic
    if (searchMode == 'database') {
      if (_currentLocation!.SurveyStatus == 'Surveyed' &&
          _currentLocation!.ApprovedStatus == 'Pending') {
        poiIcon = amberIcon;
      } else if (_currentLocation!.SurveyStatus == 'Surveyed' &&
          _currentLocation!.ApprovedStatus == 'Approved') {
        poiIcon = greenIcon;
      } else if (_currentLocation!.SurveyStatus == 'Pending' &&
          _currentLocation!.ApprovedStatus == 'Pending') {
        // Use black PNG marker
        poiIcon = await BitmapDescriptor.asset(
          const ImageConfiguration(size: Size(48, 48)), // small PNG size
          'assets/images/map_pointer.png',
        );
      } else {
        poiIcon = BitmapDescriptor.defaultMarker;
      }
    } else if (searchMode == 'google') {
      poiIcon = BitmapDescriptor.defaultMarker;
    } else {
      poiIcon = BitmapDescriptor.defaultMarker;
    }


    _markers = {
      Marker(
        markerId: const MarkerId("current_location"),
        position: LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
        icon: poiIcon,
      ),
    };

// Notify listeners if using ChangeNotifier
    notifyListeners();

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


///working code
//   Future<void> goToSearchLocation({
//     required LatLng target,
//     String? name,
//     String? address,
//     String stoppageCode = '',
//     int id = -1,
//   }) async {
//     _mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, 16));
//
//     String finalName = name ?? 'Selected Location';
//     String finalAddress = address ?? 'Unknown location';
//     String finalCode = stoppageCode;
//     int finalId = id;
//     // ✅ Default values
//     double finalradius = radius;
//     String finalApproval = '';
//     String finalSurveyed = '';
//     String finalShapeType = '';
//
//
//     if (searchMode == 'google') {
//       // Use Google Place API to get exact name & address
//       final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
//       if (key != null) {
//         final url = Uri.https(
//           'maps.googleapis.com',
//           '/maps/api/geocode/json',
//           {
//             'latlng': '${target.latitude},${target.longitude}',
//             'key': key,
//           },
//         );
//
//         try {
//           final res = await http.get(url);
//           final data = json.decode(res.body);
//           // if (data['status'] == 'OK' && data['results'].isNotEmpty) {
//           //   final result = data['results'][0];
//           //   finalName = result['formatted_address'] ?? finalName;
//           //   finalAddress = result['formatted_address'] ?? finalAddress;
//           // }
//           if (data['status'] == 'OK' && data['results'].isNotEmpty) {
//             final result = data['results'][0];
//             final formattedAddress = result['formatted_address'] ?? '';
//
//             String extractedName = '';
//
//             // Prioritize sublocality_level_1 first, then other types
//             final preferredTypes = [
//               'sublocality_level_1', // Neighborhood (highest priority)
//               'establishment',       // Stores, buildings, landmarks
//               'point_of_interest',   // POI
//               'premise',             // Premises
//               'locality'             // City/Town
//             ];
//
//             final components = result['address_components'] as List<dynamic>;
//             for (var type in preferredTypes) {
//               for (var comp in components) {
//                 final types = comp['types'] as List<dynamic>;
//                 if (types.contains(type)) {
//                   extractedName = comp['long_name'] as String;
//                   break;
//                 }
//               }
//               if (extractedName.isNotEmpty) break;
//             }
//
//             // Fallback: first part of formatted address
//             if (extractedName.isEmpty && formattedAddress.isNotEmpty) {
//               extractedName = formattedAddress.split(',').first;
//             }
//
//             finalName = extractedName;       // Specific place name (sublocality1 preferred)
//             finalAddress = formattedAddress; // Full formatted address
//           }
//
//
//
//
//         } catch (e) {
//           print("Error fetching Google Place info: $e");
//         }
//
//         // Fetch nearby POIs in Google mode
//         await fetchNearbyPOIsFromGoogle(
//             LocationModel(
//               id: -1,
//               name: finalName,
//               stoppageCategory: 'Unknown',       // default
//               latitude: target.latitude,
//               longitude: target.longitude,
//               stoppageCode: '',
//               suffix: '',                        // default
//               parentId: 0,                       // default
//               parentName: null,                  // default
//               address: finalAddress,
//               districtRegion: '',                // default
//               districtCode: '',                  // default
//               stateCode: null,                   // default
//               towardsDirections: '',             // default
//               nearbyLandmarks: '',               // default
//               stoppageDescription: null,         // default
//               bqsType: '',                       // default
//               noOfBqs: 0,                        // default
//               alias: '',                          // default
//               newCode: '',                        // default
//               wheelchairAccessible: '',           // default
//               stoppageStatus: 'Active',           // default
//               SurveyStatus: '',
//               ApprovedStatus: '',
//               radius: 0.0,
//               shapeType: '',
//               shapeCoordinates: '',               // default
//               images: '',                         // default
//               planner: null,                      // default
//             ),
//             radius: searchRange.toInt(),
//         );
//
//         notifyListeners();
//       }
//     } else if (searchMode == 'database') {
//       // Use DB to get nearest stoppage
//       final nearest = await fetchNearestStoppageFromDB(target.latitude, target.longitude);
//       if (nearest != null) {
//         finalName = nearest.name;
//         finalCode = nearest.stoppageCode;
//         finalId = nearest.id;
//         finalradius = nearest.radius;
//         finalApproval =nearest.ApprovedStatus;
//         finalSurveyed = nearest.SurveyStatus;
//         finalShapeType = nearest.shapeType;
//       }
//     }
//
//     // _currentLocation = LocationModel(
//     //   latitude: target.latitude,
//     //   longitude: target.longitude,
//     //   address: finalCode,
//     //   name: finalName,
//     //   stoppageCode: finalCode,
//     //   id: finalId,
//     //   radius: finalradius,
//     //   ApprovedStatus: finalApproval,
//     //   SurveyStatus: finalSurveyed,
//     //   shapeType: finalShapeType,
//     // );
//     _currentLocation = LocationModel(
//       id: finalId,
//       name: finalName,
//       stoppageCategory: 'Unknown',      // default value
//       latitude: target.latitude,
//       longitude: target.longitude,
//       stoppageCode: finalCode,
//       suffix: '',                        // default value
//       parentId: 0,                       // default value
//       parentName: null,                  // default value
//       address: finalAddress,
//       districtRegion: '',                // default value
//       districtCode: '',                  // default value
//       stateCode: null,                   // default value
//       towardsDirections: '',             // default value
//       nearbyLandmarks: '',               // default value
//       stoppageDescription: null,         // default value
//       bqsType: '',                       // default value
//       noOfBqs: 0,                        // default value
//       alias: '',                          // default value
//       newCode: '',                        // default value
//       wheelchairAccessible: '',           // default value
//       stoppageStatus: 'Active',           // default value
//       SurveyStatus: finalSurveyed,
//       ApprovedStatus: finalApproval,
//       radius: finalradius,
//       shapeType: finalShapeType,
//       shapeCoordinates: '',               // default value
//       images: '',                         // default value
//       planner: null,                      // default value
//     );
//
//
//     _addMainMarker();
//     notifyListeners();
//   }


  // List<LocationModel> _dbSearchResults = [];
  // List<LocationModel> get dbSearchResults => _dbSearchResults;
  //
  // String searchMode = 'google'; // default

  Future<void> goToSearchLocation({
    required LatLng target,
    String? name,
    String? address,
    String stoppageCode = '',
    int id = -1,
  }) async {
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, 16));

    String finalName = name ?? 'Selected Location';
    String finalAddress = address ?? 'Unknown location';
    String finalCode = stoppageCode;
    int finalId = id;
    double finalRadius = radius;
    String finalApproval = '';
    String finalSurveyed = '';
    String finalShapeType = '';

    LocationModel? location;

    if (searchMode == 'google') {
      // Google Place API
      final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
      if (key != null) {
        final url = Uri.https(
          'maps.googleapis.com',
          '/maps/api/geocode/json',
          {
            'latlng': '${target.latitude},${target.longitude}',
            'key': key,
          },
        );

        try {
          final res = await http.get(url);
          final data = json.decode(res.body);

          if (data['status'] == 'OK' && data['results'].isNotEmpty) {
            final result = data['results'][0];
            final formattedAddress = result['formatted_address'] ?? '';

            String extractedName = '';
            final preferredTypes = [
              'sublocality_level_1',
              'establishment',
              'point_of_interest',
              'premise',
              'locality'
            ];

            final components = result['address_components'] as List<dynamic>;
            for (var type in preferredTypes) {
              for (var comp in components) {
                final types = comp['types'] as List<dynamic>;
                if (types.contains(type)) {
                  extractedName = comp['long_name'] as String;
                  break;
                }
              }
              if (extractedName.isNotEmpty) break;
            }

            if (extractedName.isEmpty && formattedAddress.isNotEmpty) {
              extractedName = formattedAddress.split(',').first;
            }

            finalName = extractedName;
            finalAddress = formattedAddress;
          }
        } catch (e) {
          print("Error fetching Google Place info: $e");
        }
      }

      // Build location for Google mode
      location = LocationModel(
        id: -1,
        name: finalName,
        stoppageCategory: 'Unknown',
        latitude: target.latitude,
        longitude: target.longitude,
        stoppageCode: '',
        suffix: '',
        parentId: 0,
        parentName: null,
        address: finalAddress,
        districtRegion: '',
        districtCode: '',
        stateCode: null,
        towardsDirections: '',
        nearbyLandmarks: '',
        stoppageDescription: null,
        bqsType: '',
        noOfBqs: 0,
        alias: '',
        newCode: '',
        wheelchairAccessible: '',
        stoppageStatus: 'Active',
        SurveyStatus: '',
        ApprovedStatus: '',
        radius: 0.0,
        shapeType: '',
        shapeCoordinates: '',
        images: '',
        planner: null,
      );

      // Fetch nearby POIs
      await fetchNearbyPOIsFromGoogle(location, radius: searchRange.toInt());
    } else if (searchMode == 'database') {
      // Database mode
      final nearest = await fetchNearestStoppageFromDB(target.latitude, target.longitude);
      if (nearest != null) {
        location = nearest;
      } else {
        // fallback if DB has no result
        location = LocationModel(
          id: finalId,
          name: finalName,
          stoppageCategory: 'Unknown',
          latitude: target.latitude,
          longitude: target.longitude,
          stoppageCode: finalCode,
          suffix: '',
          parentId: 0,
          parentName: null,
          address: finalAddress,
          districtRegion: '',
          districtCode: '',
          stateCode: null,
          towardsDirections: '',
          nearbyLandmarks: '',
          stoppageDescription: null,
          bqsType: '',
          noOfBqs: 0,
          alias: '',
          newCode: '',
          wheelchairAccessible: '',
          stoppageStatus: 'Active',
          SurveyStatus: finalSurveyed,
          ApprovedStatus: finalApproval,
          radius: finalRadius,
          shapeType: finalShapeType,
          shapeCoordinates: '',
          images: '',
          planner: null,
        );
      }
    }

    _currentLocation = location!;
    _addMainMarker();
    notifyListeners();
  }


  void setSearchMode(String mode) {
    searchMode = mode;
    notifyListeners();
  }

// Fetch from API and convert to List<LocationModel>
  Future<void> fetchStoppagesFromDB(String query) async {
    if (query.isEmpty) {
      _dbSearchResults = [];
      notifyListeners();
      return;
    }

    try {
      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppageNew.php',
        queryParams: {'search': query},
        onSuccess: (data) => data,
        includeTokenInQuery: false,
      );

      print("Raw API response: $response");

      if (response['status'] == 'success') {
        // Collect all numeric keys and convert to LocationModel
        final List<LocationModel> results = [];
        response.forEach((key, value) {
          if (int.tryParse(key) != null) {
            results.add(LocationModel(
            //   id: int.tryParse(value['id'].toString()) ?? 0,
            //   latitude: double.tryParse(value['latitude'].toString()) ?? 0.0,
            //   longitude: double.tryParse(value['longitude'].toString()) ?? 0.0,
            //   name: value['name'] ?? 'Unknown',
            //   address: '', // address not in API
            //   stoppageCode: value['stoppage_code'] ?? '', // address not in API
            //   radius: (value['radius'] is num) ? (value['radius'] as num).toDouble() : 0.0,
            //   // address not in API
            //   ApprovedStatus: value['approval_status'] ?? '', // address not in API
            //   SurveyStatus: value['survey_status'] ?? '', // address not in API
            //   shapeType: value['shape_type'] ?? '', // address not in API
            // ));
              id: int.tryParse(value['id']?.toString() ?? '') ?? 0,
              name: value['name'] ?? 'Unknown',
              address: '',
              stoppageCategory: value['stoppage_category'] ?? '',
              radius: (value['radius'] is num) ? (value['radius'] as num).toDouble() : 0.0,
              stoppageCode: value['stoppage_code'] ?? '',
              suffix: value['suffix'] ?? '',
              parentId: int.tryParse(value['parent_id']?.toString() ?? '0') ?? 0,
              parentName: value['parent_name'] ?? '',
              latitude: double.tryParse(value['latitude']?.toString() ?? '0.0') ?? 0.0,
              longitude: double.tryParse(value['longitude']?.toString() ?? '0.0') ?? 0.0,
              districtRegion: value['district_region'] ?? '',
              districtCode: value['district_code'] ?? '',
              stateCode: value['state_code'] ?? '',
              towardsDirections: value['towards_directions'] ?? '',
              nearbyLandmarks: value['nearby_landmarks'] ?? '',
              stoppageDescription: value['stoppage_description'] ?? '',
              bqsType: value['bqs_type'] ?? '',
              noOfBqs: value['no_of_bqs'] ?? 0,
              alias: value['alias'] ?? '',
              newCode: value['new_code'] ?? '',
              wheelchairAccessible: value['wheelchair_accessible'] ?? '',
              stoppageStatus: value['stoppage_status'] ?? '',
              ApprovedStatus: value['approval_status'] ?? '',
              SurveyStatus: value['survey_status'] ?? '',
              shapeType: value['shape_type'] ?? '',
              shapeCoordinates: value['shape_coordinates'] ?? '',
              images: (value['images'] is List)
                  ? jsonEncode(value['images'])
                  : '[]',
              planner: value['planner'],
            ));
          }
        });
        _dbSearchResults = results;
      } else {
        _dbSearchResults = [];
      }

      print("DB results: $_dbSearchResults");

      notifyListeners();
    } catch (e) {
      print("Error fetching DB results: $e");
      _dbSearchResults = [];
      notifyListeners();
    }
  }







  ///nearby stoppage


///working code
  Future<void> fetchNearbyStoppagesFromDB(
      LocationModel selectedStoppage, {
        required double searchRange, // ← Make sure to pass this when calling
        required Function(List<LocationModel>) onSuccess,
      }) async {
    try {
      final queryParams = {
        'stoppage_id': selectedStoppage.id.toString(),
        'range': (searchRange / 1000).toString(),
      };

      print('Query Params: $queryParams');

      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppageNew.php',
        queryParams: queryParams,
        includeTokenInQuery: false,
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
            // nearbyList.add(LocationModel(
            //   id: int.tryParse(s['id']?.toString() ?? '') ?? 0,
            //   latitude: lat,
            //   longitude: lng,
            //   name: s['name'] ?? 'Unknown',
            //   address: '',
            //   stoppageCode: s['stoppage_code'] ?? '',
            //   radius: (s['radius'] is num) ? (s['radius'] as num).toDouble() : 0.0,
            //   ApprovedStatus: s['approval_status'] ?? '',
            //   SurveyStatus: s['survey_status'] ?? '',
            //   shapeType: s['shape_type'] ?? '',
            // ));
            nearbyList.add(LocationModel(
              id: int.tryParse(s['id']?.toString() ?? '') ?? 0,
              name: s['name'] ?? 'Unknown',
              stoppageCategory: s['stoppage_category'] ?? 'Unknown', // default if missing
              radius: (s['radius'] is num) ? (s['radius'] as num).toDouble() : 0.0,
              stoppageCode: s['stoppage_code'] ?? '',
              suffix: s['suffix'] ?? '',
              parentId: int.tryParse(s['parent_id']?.toString() ?? '0') ?? 0,
              parentName: s['parent_name'],
              latitude: lat,
              longitude: lng,
              address: s['address'] ?? '',
              districtRegion: s['district_region'] ?? '',
              districtCode: s['district_code'] ?? '',
              stateCode: s['state_code'],
              towardsDirections: s['towards_directions'] ?? '',
              nearbyLandmarks: s['nearby_landmarks'] ?? '',
              stoppageDescription: s['stoppage_description'],
              bqsType: s['bqs_type'] ?? '',
              noOfBqs: int.tryParse(s['no_of_bqs']?.toString() ?? '0') ?? 0,
              alias: s['alias'] ?? '',
              newCode: s['new_code'] ?? '',
              wheelchairAccessible: s['wheelchair_accessible'] ?? '',
              stoppageStatus: s['stoppage_status'] ?? '',
              SurveyStatus: s['survey_status'] ?? '',
              ApprovedStatus: s['approval_status'] ?? '',
              shapeType: s['shape_type'] ?? '',
              shapeCoordinates: s['shape_coordinates'] ?? '',
              images: (s['images'] is List)
                  ? jsonEncode(s['images'])
                  : '[]',
              planner: s['planner'],
              distance: (s['distance_km'] is num) ? (s['distance_km'] as num).toDouble() * 1000 : null, // convert km → m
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

        // poiList.add(LocationModel(
        //   id: 0,
        //   latitude: loc['lat'],
        //   longitude: loc['lng'],
        //   name: place['name'] ?? 'Unknown',
        //   address: place['vicinity'] ?? '',
        //   stoppageCode: '', // Not applicable for Google POIs
        //   radius: 0.0, // Not applicable for Google POIs
        //   ApprovedStatus: '', // Not applicable for Google POIs
        //   SurveyStatus: '', // Not applicable for Google POIs
        //   shapeType: '', // Not applicable for Google POIs
        // ));
        poiList.add(LocationModel(
          id: 0,
          name: place['name'] ?? 'Unknown',
          stoppageCategory: 'POI', // default category for Google POIs
          radius: 0.0,
          stoppageCode: '',
          suffix: '',
          parentId: 0,
          parentName: null,
          latitude: loc['lat'],
          longitude: loc['lng'],
          address: place['vicinity'] ?? '',
          districtRegion: '',
          districtCode: '',
          stateCode: null,
          towardsDirections: '',
          nearbyLandmarks: '',
          stoppageDescription: null,
          bqsType: '',
          noOfBqs: 0,
          alias: '',
          newCode: '',
          wheelchairAccessible: '',
          stoppageStatus: '',
          SurveyStatus: '',
          ApprovedStatus: '',
          shapeType: '',
          shapeCoordinates: '',
          images: '',
          planner: null,
          distance: null, // not applicable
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

  // void _updatePOIMarkers() {
  //   final BitmapDescriptor poiIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);
  //
  //
  //
  //   Set<Marker> poiMarkers = nearbyPOIs.map((poi) {
  //
  //     return Marker(
  //       markerId: MarkerId('poi_${poi.stoppageCode.isNotEmpty ? poi.stoppageCode : poi.name}'),
  //       position: LatLng(poi.latitude, poi.longitude),
  //       icon: poiIcon,
  //       infoWindow: InfoWindow(title: poi.name, snippet: poi.address),
  //     );
  //   }).toSet();
  //
  //   _markers.removeWhere((m) => m.markerId.value.startsWith('poi_'));
  //   _markers.addAll(poiMarkers);
  //   notifyListeners();
  // }
///ok code
  // void _updatePOIMarkers() async {
  //   final BitmapDescriptor amberIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
  //   final BitmapDescriptor greenIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
  //
  //   // Load custom black icon
  //   final BitmapDescriptor blackIcon = await BitmapDescriptor.fromAssetImage(
  //     ImageConfiguration(size: Size(48, 48)),
  //     'assets/images/map_pointer.png',
  //   );
  //
  //   Set<Marker> poiMarkers = nearbyPOIs.map((poi) {
  //     BitmapDescriptor poiIcon = BitmapDescriptor.defaultMarker;
  //
  //     if (searchMode == 'database') {
  //       if (poi.SurveyStatus == 'Surveyed' && poi.ApprovedStatus == 'Pending') {
  //         poiIcon = amberIcon;
  //       } else if (poi.SurveyStatus == 'Surveyed' && poi.ApprovedStatus == 'Approved') {
  //         poiIcon = greenIcon;
  //       } else if (poi.SurveyStatus == 'Pending' && poi.ApprovedStatus == 'Pending') {
  //         poiIcon = blackIcon;
  //       }
  //     } else if (searchMode == 'google') {
  //       poiIcon = blackIcon;
  //     }
  //
  //     return Marker(
  //       markerId: MarkerId('poi_${poi.stoppageCode.isNotEmpty ? poi.stoppageCode : poi.name}'),
  //       position: LatLng(poi.latitude, poi.longitude),
  //       icon: poiIcon,
  //       infoWindow: InfoWindow(title: poi.name, snippet: poi.address),
  //     );
  //   }).toSet();
  //
  //   _markers.removeWhere((m) => m.markerId.value.startsWith('poi_'));
  //   _markers.addAll(poiMarkers);
  //   notifyListeners();
  // }


  void _updatePOIMarkers() {
    final BitmapDescriptor voiletIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);
    final BitmapDescriptor amberIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    final BitmapDescriptor greenIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);


    Set<Marker> poiMarkers = nearbyPOIs.map((poi) {
      BitmapDescriptor poiIcon = BitmapDescriptor.defaultMarker;

      if (searchMode == 'database') {
        if (poi.SurveyStatus == 'Surveyed' && poi.ApprovedStatus == 'Pending') {
          poiIcon = amberIcon;
        } else if (poi.SurveyStatus == 'Surveyed' && poi.ApprovedStatus == 'Approved') {
          poiIcon = greenIcon;
        } else if (poi.SurveyStatus == 'Pending' && poi.ApprovedStatus == 'Pending') {
          poiIcon = voiletIcon;
        }
      }else if (searchMode == 'google'){
        poiIcon = voiletIcon;

      }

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


  Future<List<LocationModel>> fetchNearbyStoppagesByLatLng({
    required double latitude,
    required double longitude,
    double searchRange = 200, // meters
  }) async {
    final List<LocationModel> nearbyStoppages = [];

    // Convert meters to km and ensure query values are strings
    final queryParams = {
      'lat': latitude.toString(),
      'lng': longitude.toString(),
      'range': (searchRange / 1000).toString(),
    };

    print("Fetching nearby stoppages with params: $queryParams");

    try {
      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppageNew.php',
        queryParams: queryParams,
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );

      if (response == null || response is! Map<String, dynamic>) {
        print("Unexpected API response format: $response");
        return [];
      }

      final List<dynamic> data = (response['nearby_stoppages'] as List<dynamic>?) ?? [];
      print("Nearby stoppages returned: ${data.length}");

      for (var s in data) {
        if (s is Map<String, dynamic>) {
          // Trim and parse latitude & longitude
          final lat = double.tryParse(s['latitude']?.toString().trim() ?? '');
          final lng = double.tryParse(s['longitude']?.toString().trim() ?? '');
          if (lat == null || lng == null) continue;

          // Use API-provided distance if available
          final distance = (s['distance_km'] as num?)?.toDouble() ?? 0;

          nearbyStoppages.add(LocationModel(
          //   id: int.tryParse(s['id']?.toString() ?? '') ?? 0,
          //   latitude: lat,
          //   longitude: lng,
          //   name: s['name'] ?? 'Unknown',
          //   stoppageCode: s['stoppage_code'] ?? '',
          //   distance: distance * 1000, // meters
          //   address: s['address'] ?? '',
          //   radius: (s['radius'] is num) ? (s['radius'] as num).toDouble() : 0.0,
          //   ApprovedStatus: s['approval_status'] ?? '',
          //   SurveyStatus: s['survey_status'] ?? '',
          //   shapeType: s['shape_type'] ?? '',
          // ));
            id: int.tryParse(s['id']?.toString() ?? '') ?? 0,
            name: s['name'] ?? 'Unknown',
            stoppageCategory: s['stoppage_category'] ?? 'Unknown', // default if missing
            radius: (s['radius'] is num) ? (s['radius'] as num).toDouble() : 0.0,
            stoppageCode: s['stoppage_code'] ?? '',
            suffix: s['suffix'] ?? '',
            parentId: int.tryParse(s['parent_id']?.toString() ?? '0') ?? 0,
            parentName: s['parent_name'],
            latitude: lat,
            longitude: lng,
            address: s['address'] ?? '',
            districtRegion: s['district_region'] ?? '',
            districtCode: s['district_code'] ?? '',
            stateCode: s['state_code'],
            towardsDirections: s['towards_directions'] ?? '',
            nearbyLandmarks: s['nearby_landmarks'] ?? '',
            stoppageDescription: s['stoppage_description'],
            bqsType: s['bqs_type'] ?? '',
            noOfBqs: int.tryParse(s['no_of_bqs']?.toString() ?? '0') ?? 0,
            alias: s['alias'] ?? '',
            newCode: s['new_code'] ?? '',
            wheelchairAccessible: s['wheelchair_accessible'] ?? '',
            stoppageStatus: s['stoppage_status'] ?? '',
            SurveyStatus: s['survey_status'] ?? '',
            ApprovedStatus: s['approval_status'] ?? '',
            shapeType: s['shape_type'] ?? '',
            shapeCoordinates: s['shape_coordinates'] ?? '',
            images: (s['images'] is List)
                ? jsonEncode(s['images'])
                : '[]',
            planner: s['planner'],
            distance: (s['distance_km'] is num) ? (s['distance_km'] as num).toDouble() * 1000 : null, // convert km → m
          ));
        }
      }

      // Sort nearest first
      nearbyStoppages.sort((a, b) => a.distance!.compareTo(b.distance!));
      return nearbyStoppages;
    } catch (e, stack) {
      print("Error fetching nearby stoppages: $e");
      print(stack);
      return [];
    }
  }


  Future<void> reverseGeocodeAndUpdate(LatLng position) async {
    final response = await http.get(
      Uri.parse("https://maps.googleapis.com/maps/api/geocode/json?latlng=${position.latitude},${position.longitude}&key=${dotenv.env['GOOGLE_MAPS_API_KEY']}"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as List;
      if (results.isNotEmpty) {
        final address = results[0]['formatted_address'];
        // Update marker or internal state
        print("New Address: $address");
        // Update your currentLocation or POI info if needed
      }
    }
  }





}
