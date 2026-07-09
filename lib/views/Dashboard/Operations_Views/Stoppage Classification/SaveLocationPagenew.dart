import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Utils/dialog_utils.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
import '../../../../services/api_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/SaveLocationViewModel.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
import '../../../../widgets/stoppage_Planner_widgets/LocationImagePicker.dart';
import '../../../../widgets/stoppage_Planner_widgets/NearbyLandmarksWidget.dart';

class SaveLocationPageNew extends StatefulWidget {
  final LocationModel location;
  final bool isDatabaseLocation;
  final String shapeType; // 'Circle' or 'Polygon'
  final double? radius; // if circle
  final List<LatLng>? polygonPoints; // if polygon

  final List<LocationModel>? dbSearchResults;


  const SaveLocationPageNew({
    super.key,
    required this.location,
    required this.isDatabaseLocation,
    required this.shapeType,
    this.radius,
    this.polygonPoints,
    this.dbSearchResults,
  });





  @override
  State<SaveLocationPageNew> createState() => _SaveLocationPageNewState();
}

class _SaveLocationPageNewState extends State<SaveLocationPageNew> {

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _aliasController = TextEditingController();
  final TextEditingController _stoppageCodeController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();

  TextEditingController _searchController = TextEditingController();
  String _lastQuery = '';
  // ✅ Add these three state variables
  List<District> _districtList = [];
  District? _selectedDistrict;
  bool _showDistrictDropdown = false;
  Timer? _debounce;

  LocationModel? _selectedParentStoppage;
  String _originalName = '';
  String _originalSuffix = '';

  String? _stoppageNameError;

  late FocusNode _nameFocusNode;
  String? _fetchedName;



// Call this once after fetching initial data or setting _selectedParentStoppage
  void _saveOriginalValues() {
    if (_selectedParentStoppage != null) {
      _originalName = _selectedParentStoppage!.name ?? '';
      _originalSuffix = 'B'; // or whatever suffix was initially used
    } else {
      _originalName = _nameController.text;
      _originalSuffix = _suffix;
    }
  }

  final GlobalKey<FormState> _infraFormKeys = GlobalKey<FormState>();
  Map<String, String> _geoResults = {};

///manual fields

  List<String> _selectedLandmarks = [];
  List<File> _images = [];


  final TextEditingController _towardsController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedInfraType;
  TextEditingController _infraValueController = TextEditingController();

  String _selectedWheelchairAccess = 'No';
  // String _selectedCategory = 'Select Category';
  String _selectedCategory = 'Bus_Stop';

  int? _infraInput;
  double? _computedRadius;

  String _districtCode = '';
  String _stoppageId = '';
  String _suffix = 'A';
  String _stateCode = '';
  String sublocalityLevel1Name = '';
  String sublocalityLevel2Name = '';
  String combinedSubLocality = '';
  String _subLocality = '';
  String _district = '';

  bool _nameEditedByUser = false;


  // late final SaveLocationViewModel _viewModel;
  final ApiService _apiService = ApiService();
  late final MapViewModel viewModel;
  late Future<List<LocationModel>> _nearbyStoppagesFuture;

  // Declare at the top of your widget
  final GlobalKey<FormState> _infraFormKey = GlobalKey<FormState>();

  // Future<List<LocationModel>> _getNearbyStoppages() async {
  //   final List<LocationModel> nearbyStoppages = [];
  //
  //   final latitude = widget.location.latitude;
  //   final longitude = widget.location.longitude;
  //
  //   // Fetch from API using lat/lng
  //   final results = await viewModel.fetchNearbyStoppagesByLatLng(
  //     latitude: latitude,
  //     longitude: longitude,
  //     searchRange: 200, // meters
  //   );
  //
  //   nearbyStoppages.addAll(results);
  //
  //   // Sort by nearest first
  //   nearbyStoppages.sort((a, b) => a.distance!.compareTo(b.distance!));
  //
  //   return nearbyStoppages;
  // }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // meters
    double dLat = _degToRad(lat2 - lat1);
    double dLon = _degToRad(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degToRad(double degree) {
    return degree * pi / 180;
  }
  ///manual end
  Future<String> getUserToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken') ?? '';
  }


  // @override
  // void initState() {
  //   super.initState();
  //   viewModel = MapViewModel();
  //   // _initViewModel();
  //
  //   // Make sure _selectedParentStoppage is set before saving original
  //
  //
  //   // if (widget.location != null) {
  //   //   _nearbyStoppagesFuture = _getNearbyStoppages();
  //   // }
  //   _nearbyStoppagesFuture = _getNearbyStoppages();
  //
  //
  //
  //   _aliasController.text = ''; // will set below after getting name
  //   _districtController.text = '';
  //
  //
  //
  //   if (widget.isDatabaseLocation) {
  //     _fetchGeocodingResults();
  //     // From DB
  //     _nameController.text = widget.location.name;
  //     _aliasController.text = widget.location.name;
  //     _stoppageCodeController.text = widget.location.stoppageCode;
  //     _districtController.text = widget.location.address;
  //   } else {
  //     // Google Location
  //     _fetchGeocodingResults();
  //   }
  //
  //   ///manual fields
  //   // _descriptionController.text = "${_nameController.text} | ${_suffix}";
  //   _towardsController.text = ''; // Set manually if not found from API
  //   _nameController.addListener(_updateStoppageDescription);
  //   // _suffixController.addListener(_updateStoppageDescription);
  //
  //   _saveOriginalValues();
  //
  //
  // }

  // void _updateStoppageDescription() {
  //   _descriptionController.text = "${_nameController.text} | $_suffix";
  // }


  @override
  void initState() {
    super.initState();
    viewModel = MapViewModel();
    _nearbyStoppagesFuture = _getNearbyStoppages();

    // Listen for user typing in name
    _nameController.addListener(() {
      _nameEditedByUser = true;
      _updateStoppageDescription();
    });

    _towardsController.text = '';
    // _fetchedName = null;

    _nameFocusNode = FocusNode();
    _nameFocusNode.addListener(() {
      if (!_nameFocusNode.hasFocus) {
        // Field lost focus
        if (_nameController.text.isEmpty && _fetchedName != null) {
          _nameController.text = _fetchedName!;
        }
      }
    });

    // Fetch initial data
    if (widget.isDatabaseLocation) {
      _fetchGeocodingResults();
      // DB values
      // _nameController.text = widget.location.name;
      _fetchedName = widget.location.name;
      _nameController.text = _fetchedName!;
      _aliasController.text = widget.location.name;
      _stoppageCodeController.text = widget.location.stoppageCode;
      _districtController.text = widget.location.address;
    } else {
      _fetchGeocodingResults();
    }
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    super.dispose();
  }

///working code 22-09-2025
  void _updateStoppageDescription() {
    final base = "${_nameController.text} | $_suffix";
    final towards = _towardsController.text.trim();

    // Start with Name | Suffix
    String description = base;

    // Add Towards Direction if not empty
    if (towards.isNotEmpty) {
      description += " | $towards";
    }

    // Add landmarks if any
    if (_selectedLandmarks.isNotEmpty) {
      description += " | " + _selectedLandmarks.join(", ");
    }

    // Generate stoppage ID based on suffix
    final stoppageId = _random4Digits(_suffix);
    _stoppageId = stoppageId.toString();

    // Update the controller
    _descriptionController.text = description;
  }


  int _random4Digits(String suffix) {
    int base = 1000 + (9999 - 1000) * (DateTime.now().millisecondsSinceEpoch % 1000) ~/ 1000;

    if (suffix.toUpperCase() == 'A') {
      if (base % 2 == 0) base += 1; // make odd
    } else if (suffix.toUpperCase() == 'B') {
      if (base % 2 != 0) base += 1; // make even
    }

    // Ensure 4 digits
    if (base > 9999) base -= 2;
    return base;
  }


  Future<List<LocationModel>> _getNearbyStoppages() async {
    final latitude = widget.location.latitude;
    final longitude = widget.location.longitude;

    print("Fetching nearby stoppages for lat=$latitude, lng=$longitude");

    if (latitude == null || longitude == null) {
      print("Location not available yet!");
      return [];
    }

    final results = await viewModel.fetchNearbyStoppagesByLatLng(
      latitude: latitude,
      longitude: longitude,
      searchRange: 200,
    );

    print("Received ${results.length} stoppages");
    return results;
  }



  // void _initViewModel() async {
  //   final token = await getUserToken(); // fetch saved token
  //   _viewModel = SaveLocationViewModel(
  //     apiUrl: 'https://dtc.qtloads.com/camapi/webapi/testing-live-app/stoppage_planNew.php',
  //     encryptionKey: 'dtcBusStopSecureKey2025abcd@#123',
  //     bearerToken: token,
  //   );
  //   setState(() {}); // update state so ViewModel is ready
  // }

///working best code
//   Future<void> _fetchGeocodingResults() async {
//     final lat = widget.location.latitude;
//     final lng = widget.location.longitude;
//
//     try {
//       final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
//       final url = Uri.parse(
//           'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey');
//
//       final response = await http.get(url);
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final results = data['results'] as List<dynamic>;
//         if (results.isNotEmpty) {
//           final components = results[0]['address_components'] as List<dynamic>;
//           final Map<String, String> geoMap = {};
//           String localityName = '';
//           String sublocalityName = '';
//           String districtName = '';
//           String districtCode = '';
//           String stateName = '';
//           String stateShortCode = '';
//
//
//           for (var comp in components) {
//             final types = comp['types'] as List<dynamic>;
//             final name = comp['long_name'] as String;
//             final shortName = comp['short_name'] as String;
//
//
//             if (types.contains('administrative_area_level_2')) {
//               geoMap['Admin Level 2'] = name;
//             } else if (types.contains('administrative_area_level_3')) {
//               geoMap['Admin Level 3'] = name;
//               districtName = name;
//
//               // Extract district code from district name (e.g., "North West" → "NW")
//               final parts = name.split(' ');
//               districtCode = parts.map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').join();
//               geoMap['District Code'] = districtCode;
//             } else if (types.contains('sublocality_level_1')) {
//               geoMap['Sublocality 1'] = name;
//               sublocalityName = name;
//             } else if (types.contains('sublocality_level_2')) {
//               geoMap['Sublocality 2'] = name;
//             } else if (types.contains('locality')) {
//               geoMap['Locality'] = name;
//               localityName = name;
//             } else if (types.contains('administrative_area_level_1')) {
//               geoMap['State'] = name;
//               stateName = name;
//               stateShortCode = shortName;
//             }
//           }
//
//
//
//           // // ✅ Determine districtCode
//           // if (stateName.toLowerCase() == 'delhi') {
//           //   // Use initials of district name
//           //   final parts = districtName.split(' ');
//           //   districtCode = parts.map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').join();
//           // } else {
//           //   // Use stateShortCode if it looks like a proper code (e.g., 'MH', 'KA'), else fallback
//           //   if (stateShortCode.length <= 3 && stateShortCode != stateName) {
//           //     districtCode = stateShortCode.toUpperCase();
//           //   } else {
//           //     // fallback to initials of state name
//           //     final parts = stateName.split(' ');
//           //     districtCode = parts.map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').join();
//           //   }
//           // }
//           //
//           // geoMap['District Code'] = districtCode;
//
//           // ✅ Determine districtCode
//           if (stateName.toLowerCase() == 'delhi') {
//             final lowerDistrict = districtName.toLowerCase();
//
//             if (lowerDistrict.contains('north west delhi')) {
//               districtCode = 'NW';
//             } else if (lowerDistrict.contains('south west delhi')) {
//               districtCode = 'SW';
//             } else if (lowerDistrict.contains('north east & shahdara')) {
//               districtCode = 'NE';
//             } else if (lowerDistrict.contains('south east delhi')) {
//               districtCode = 'SE';
//             } else if (lowerDistrict.contains('central delhi')) {
//               districtCode = 'CD';
//             } else if (lowerDistrict.contains('east delhi')) {
//               districtCode = 'ED';
//             } else if (lowerDistrict.contains('west delhi')) {
//               districtCode = 'WD';
//             } else if (lowerDistrict.contains('new delhi')) {
//               districtCode = 'ND';
//             } else if (lowerDistrict.contains('north delhi')) {
//               districtCode = 'NR';
//             } else if (lowerDistrict.contains('south delhi')) {
//               districtCode = 'SD';
//             } else {
//               districtCode = 'DL'; // Fallback code
//             }
//           } else {
//             // Use stateShortCode if it looks valid (like 'MH', 'KA'), else fallback to initials of state name
//             if (stateShortCode.length <= 3 && stateShortCode.toLowerCase() != stateName.toLowerCase()) {
//               districtCode = stateShortCode.toUpperCase();
//             } else {
//               final parts = stateName.split(' ');
//               districtCode = parts.map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').join();
//             }
//           }
//
// // ✅ Store in geoMap
//           geoMap['District Code'] = districtCode;
//
//
//           // Generate random 4-digit Stoppage ID
//           final stoppageId = _random4Digits(_suffix);
//
//           setState(() {
//             _geoResults = geoMap;
//
//             _districtCode = districtCode;
//             _stoppageId = stoppageId.toString();
//
//             // _nameController.text = sublocalityName;
//             // _aliasController.text = sublocalityName;
//             // _stoppageCodeController.text = "${sublocalityName.substring(0, 3).toUpperCase()}$stoppageId";
//             // _districtController.text = districtName;
//             if (!widget.isDatabaseLocation) {
//               final sublocalityName = geoMap['Sublocality 1'] ?? '';
//               _nameController.text = sublocalityName;
//               _aliasController.text = sublocalityName;
//               // _stoppageCodeController.text = "${sublocalityName.substring(0, 3).toUpperCase()}$stoppageId";
//               final sublocalityPrefix = sublocalityName.length >= 3
//                   ? sublocalityName.substring(0, 3).toUpperCase()
//                   : sublocalityName.toUpperCase(); // use whatever is available
//
//               _stoppageCodeController.text = "$sublocalityPrefix$stoppageId";
//
//               _districtController.text = districtName;
//             }
//           });
//         }
//       }
//     } catch (e) {
//       print("Error fetching geocoding results: $e");
//     }
//   }

  // Future<void> _fetchGeocodingResults() async {
  //   final lat = widget.location.latitude;
  //   final lng = widget.location.longitude;
  //
  //   try {
  //     final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
  //     final url = Uri.parse(
  //         'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey');
  //
  //     final response = await http.get(url);
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       final results = data['results'] as List<dynamic>;
  //       if (results.isNotEmpty) {
  //         final components = results[0]['address_components'] as List<dynamic>;
  //         final Map<String, String> geoMap = {};
  //         String localityName = '';
  //         String sublocalityName = '';
  //         String districtName = '';
  //         String districtCode = '';
  //         String stateName = '';
  //         String stateShortCode = '';
  //
  //         for (var comp in components) {
  //           final types = comp['types'] as List<dynamic>;
  //           final name = comp['long_name'] as String;
  //           final shortName = comp['short_name'] as String;
  //
  //           if (types.contains('administrative_area_level_2')) {
  //             geoMap['Admin Level 2'] = name;
  //           } else if (types.contains('administrative_area_level_3')) {
  //             geoMap['Admin Level 3'] = name;
  //             districtName = name;
  //           } else if (types.contains('sublocality_level_1')) {
  //             geoMap['Sublocality 1'] = name;
  //             sublocalityName = name;
  //           } else if (types.contains('sublocality_level_2')) {
  //             geoMap['Sublocality 2'] = name;
  //           } else if (types.contains('locality')) {
  //             geoMap['Locality'] = name;
  //             localityName = name;
  //           } else if (types.contains('administrative_area_level_1')) {
  //             geoMap['State'] = name;
  //             stateName = name;
  //             stateShortCode = shortName;
  //           }
  //         }
  //
  //         /// ✅ Step 1: Fetch actual districts list from your API
  //         final districtList = await _apiService.getRequest<List<District>>(
  //           'get_districts.php',
  //           includeTokenInQuery: true,
  //           onSuccess: (data) {
  //             final result = <District>[];
  //             data.forEach((key, value) {
  //               if (int.tryParse(key) != null) {
  //                 result.add(District.fromJson(value));
  //               }
  //             });
  //             return result;
  //           },
  //         );
  //
  //
  //         /// ✅ Step 2: Try to find the matching district code
  //         final matched = districtList.firstWhere(
  //               (d) => d.districtName.toLowerCase().contains(districtName.toLowerCase()),
  //           orElse: () => District(districtId: -1, districtName: districtName, districtCode: ''),
  //         );
  //
  //         if (matched.districtCode.isNotEmpty) {
  //           districtCode = matched.districtCode;
  //         } else {
  //           // Fallback to initials if not found
  //           if (stateName.toLowerCase() == 'delhi') {
  //             final parts = districtName.split(' ');
  //             districtCode = parts.map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').join();
  //           } else if (stateShortCode.length <= 3 && stateShortCode.toLowerCase() != stateName.toLowerCase()) {
  //             districtCode = stateShortCode.toUpperCase();
  //           } else {
  //             final parts = stateName.split(' ');
  //             districtCode = parts.map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').join();
  //           }
  //         }
  //
  //         geoMap['District Code'] = districtCode;
  //
  //         /// ✅ Generate Stoppage ID
  //         final stoppageId = _random4Digits(_suffix);
  //
  //         /// ✅ Update UI
  //         setState(() {
  //           _geoResults = geoMap;
  //           _districtCode = districtCode;
  //           _stoppageId = stoppageId.toString();
  //
  //           if (!widget.isDatabaseLocation) {
  //             final sublocalityPrefix = sublocalityName.length >= 3
  //                 ? sublocalityName.substring(0, 3).toUpperCase()
  //                 : sublocalityName.toUpperCase();
  //             _nameController.text = sublocalityName.toUpperCase();
  //             _aliasController.text = sublocalityName.toUpperCase();
  //             _stoppageCodeController.text = "$sublocalityPrefix$stoppageId";
  //             _districtController.text = districtName;
  //           }
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     print("Error fetching geocoding results: $e");
  //   }
  // }
///
  // Future<void> _fetchGeocodingResults() async {
  //   final lat = widget.location.latitude;
  //   final lng = widget.location.longitude;
  //
  //   try {
  //     final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
  //     final url = Uri.parse(
  //         'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey');
  //
  //     final response = await http.get(url);
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       final results = data['results'] as List<dynamic>;
  //       if (results.isNotEmpty) {
  //         final components = results[0]['address_components'] as List<dynamic>;
  //         final Map<String, String> geoMap = {};
  //         String districtNameFromGoogle = '';
  //         String sublocalityName = '';
  //
  //         for (var comp in components) {
  //           final types = comp['types'] as List<dynamic>;
  //           final name = comp['long_name'] as String;
  //
  //           if (types.contains('administrative_area_level_3')) {
  //             districtNameFromGoogle = name;
  //           } else if (types.contains('sublocality_level_1')) {
  //             sublocalityName = name;
  //             geoMap['Sublocality 1'] = name;
  //           }
  //         }
  //
  //         // ✅ Fetch districts from database API
  //         final districtList = await _apiService.getRequest<List<District>>(
  //           'get_districts.php',
  //           includeTokenInQuery: true,
  //           onSuccess: (data) {
  //             final result = <District>[];
  //             data.forEach((key, value) {
  //               if (int.tryParse(key) != null) {
  //                 result.add(District.fromJson(value));
  //               }
  //             });
  //             return result;
  //           },
  //         );
  //
  //         // ✅ Try to find matching district in database
  //         final matchedDistrict = districtList.firstWhere(
  //               (d) =>
  //           d.districtName.toLowerCase() ==
  //               districtNameFromGoogle.toLowerCase(),
  //           orElse: () => District(districtId: -1, districtName: '', districtCode: ''),
  //         );
  //
  //         final bool showDropdown = matchedDistrict.districtId == -1;
  //         final String districtCode = matchedDistrict.districtCode;
  //
  //         // ✅ Generate Stoppage ID
  //         final stoppageId = _random4Digits(_suffix);
  //
  //         setState(() {
  //           _geoResults = geoMap;
  //           _districtList = districtList;
  //           _selectedDistrict =
  //           matchedDistrict.districtId != -1 ? matchedDistrict : null;
  //           _showDistrictDropdown = showDropdown;
  //           _districtCode = districtCode;
  //
  //           _stoppageId = stoppageId.toString();
  //
  //           // Auto-fill fields
  //           final sublocalityPrefix = sublocalityName.length >= 3
  //               ? sublocalityName.substring(0, 3).toUpperCase()
  //               : sublocalityName.toUpperCase();
  //           _nameController.text = sublocalityName.toUpperCase();
  //           _aliasController.text = sublocalityName.toUpperCase();
  //           _stoppageCodeController.text = "$sublocalityPrefix$stoppageId";
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     print("Error fetching geocoding results: $e");
  //   }
  // }
///running best code 22-09-25
  Future<void> _fetchGeocodingResults() async {
    final lat = widget.location.latitude;
    final lng = widget.location.longitude;

    try {
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey');

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List<dynamic>;
        if (results.isNotEmpty) {
          final components = results[0]['address_components'] as List<dynamic>;
          final Map<String, String> geoMap = {};
          String districtNameFromGoogle = '';
          String sublocalityName = '';
          String sublocalityLevel1Name = '';
          String sublocalityLevel2Name = '';
          String stateName = '';
          String stateShortCode = '';
          String combinedSubLocality = '';




          // Extract components
          for (var comp in components) {
            final types = comp['types'] as List<dynamic>;
            final name = comp['long_name'] as String;
            final shortName = comp['short_name'] as String;

            if (types.contains('administrative_area_level_3')) {
              districtNameFromGoogle = name;
            } else if (types.contains('sublocality_level_1')) {
              sublocalityName = name;
              sublocalityLevel1Name = name;
              geoMap['Sublocality 1'] = name;
            }else if (types.contains('sublocality_level_2')) {
              sublocalityLevel2Name = name;
              geoMap['Sublocality 2'] = name;
            } else if (types.contains('administrative_area_level_1')) {
              stateName = name;
              stateShortCode = shortName;
            }
          }

          // Combine both sublocalities
          if (sublocalityLevel2Name.isNotEmpty && sublocalityLevel1Name.isNotEmpty) {
            combinedSubLocality = '$sublocalityLevel2Name, $sublocalityLevel1Name';
          } else if (sublocalityLevel2Name.isNotEmpty) {
            combinedSubLocality = sublocalityLevel2Name;
          } else if (sublocalityLevel1Name.isNotEmpty) {
            combinedSubLocality = sublocalityLevel1Name;
          }

          final upperSubLocality = combinedSubLocality.toUpperCase();

          print('District: $districtNameFromGoogle');
          print('Sublocality: $combinedSubLocality');
          print('State: $stateName');
          print('GeoMap: $geoMap');

          String codeToUse = '';
          bool showDropdown = false;
          List<District> districtList = [];

          if (stateName.toLowerCase() == 'delhi') {
            // Fetch districts from database API
            districtList = await _apiService.getRequest<List<District>>(
              'get_districts.php',
              includeTokenInQuery: true,
              onSuccess: (data) {
                final result = <District>[];
                data.forEach((key, value) {
                  if (int.tryParse(key) != null) {
                    result.add(District.fromJson(value));
                  }
                });
                return result;
              },
            );

            // Try to find matching district in database
            final matchedDistrict = districtList.firstWhere(
                  (d) => d.districtName.toLowerCase() ==
                  districtNameFromGoogle.toLowerCase(),
              orElse: () => District(districtId: -1, districtName: '', districtCode: ''),
            );

            showDropdown = matchedDistrict.districtId == -1;
            codeToUse = matchedDistrict.districtCode.isNotEmpty
                ? matchedDistrict.districtCode
                : districtNameFromGoogle
                .split(' ')
                .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
                .join();

            // Save selected district only if matched
            _selectedDistrict =
            matchedDistrict.districtId != -1 ? matchedDistrict : null;
          } else {
            // For other states, use state code and no dropdown
            codeToUse = stateShortCode.isNotEmpty ? stateShortCode.toUpperCase() : '';
            showDropdown = false;
          }

          // Generate Stoppage ID
          final stoppageId = _random4Digits(_suffix);

          // Update UI
          setState(() {
            _geoResults = geoMap;
            _districtList = districtList;
            _showDistrictDropdown = showDropdown;
            _districtCode = codeToUse;
            _stoppageId = stoppageId.toString();
            _stateCode = stateShortCode.toUpperCase();
            _subLocality = upperSubLocality;                 // ✅ Used for saveLocation
            _district = districtNameFromGoogle;

            if (_nameController.text.isEmpty) {
              _fetchedName = sublocalityName.toUpperCase();
              _nameController.text = _fetchedName!;
              _aliasController.text = _fetchedName!;
            }
            // Auto-fill fields
            final sublocalityPrefix = sublocalityName.length >= 3
                ? sublocalityName.substring(0, 3).toUpperCase()
                : sublocalityName.toUpperCase();
            // _nameController.text = sublocalityName.toUpperCase();
            // _aliasController.text = sublocalityName.toUpperCase();
            _stoppageCodeController.text = "$sublocalityPrefix$stoppageId";
          });
        }
      }
    } catch (e) {
      print("Error fetching geocoding results: $e");
    }
  }




  static const primaryColor = Color(0xFF0055FF); // blue for headers & accents
  static const secondaryColor = Color(0xFFFFA500); // orange for analysis & highlights
  static const accentColor = Color(0xFF00C853); // green for map/district info
  static const backgroundColor = Color(0xFFF8F9FA); // light background for cards
  static const cardColor = Colors.white; // card background
// Add to _SaveLocationPageState
  bool _useGoogle = true; // toggle between Google / DB
  List<String> _landmarkSearchResults = [];

  // Search landmarks from Google Places
  Future<List<String>> _searchGooglePlaces(String query) async {
    if (query.isEmpty) return [];

    try {
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      final lat = widget.location.latitude;
      final lng = widget.location.longitude;
      final radius = 500; // meters

      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$lat,$lng&radius=$radius&keyword=$query&key=$apiKey',
      );

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List<dynamic>;
        return results.map((p) => p['name'] as String).toList();
      }
    } catch (e) {
      print("Google Places search error: $e");
    }

    return [];
  }


// Search landmarks from local database
  Future<List<String>> _searchDatabase(String query) async {
    if (query.isEmpty || widget.dbSearchResults == null) return [];

    const double maxDistance = 500; // meters, adjust as needed

    final lowerQuery = query.toLowerCase();
    return widget.dbSearchResults!
        .where((loc) =>
    loc.name.toLowerCase().contains(lowerQuery) &&
        _calculateDistance(
            widget.location.latitude,
            widget.location.longitude,
            loc.latitude,
            loc.longitude) <= maxDistance)
        .map((loc) => loc.name)
        .toList();
  }






  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: "Save Location",
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

        ///manual fields start
            // === Manual Input Section ===

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple.shade50, Colors.deepPurple.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.info_outline, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Manual Input Required",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Please fill these details",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.deepPurpleAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(16)),

            // if (widget.isDatabaseLocation && widget.dbSearchResults != null)
            //   _buildModernCard(
            //     icon: Icons.account_tree_outlined,
            //     iconColor: Colors.teal,
            //     title: "Pair Stoppage",
            //     children: [
            //       FutureBuilder<List<LocationModel>>(
            //         future: _getNearbyStoppages(),
            //         builder: (context, snapshot) {
            //           if (snapshot.connectionState == ConnectionState.waiting) {
            //             return const CircularProgressIndicator();
            //           }
            //           final nearbyStoppages = snapshot.data ?? [];
            //           if (nearbyStoppages.isEmpty) {
            //             return const Text("No nearby stoppages found within 200 meters.");
            //           }
            //           return DropdownButton<LocationModel>(
            //             isExpanded: true,
            //             value: _selectedParentStoppage,
            //             hint: const Text("Select Pair Stoppage"),
            //             items: nearbyStoppages.map((stoppage) {
            //               return DropdownMenuItem<LocationModel>(
            //                 value: stoppage,
            //                 child: Text(stoppage.name),
            //               );
            //             }).toList(),
            //             onChanged: (value) {
            //               setState(() {
            //                 _selectedParentStoppage = value;
            //               });
            //             },
            //           );
            //         },
            //       ),
            //     ],
            //   ),

          // ==========================
// Pair Stoppage (nearest first)
// ==========================
          ///
//           _buildModernCard(
//             icon: Icons.account_tree_outlined,
//             iconColor: Colors.teal,
//             title: "Pair Stoppage",
//             children: [
//               FutureBuilder<List<LocationModel>>(
//                 future: _nearbyStoppagesFuture, // Use the state variable
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return const Center(child: CircularProgressIndicator());
//                   }
//
//                   if (snapshot.hasError) {
//                     return const Text("Failed to fetch nearby stoppages.");
//                   }
//
//                   final nearbyStoppages = snapshot.data ?? [];
//
//                   if (nearbyStoppages.isEmpty) {
//                     return const Text("No nearby stoppages found within 200 meters.");
//                   }
//
//                   return
//                     DropdownButton<LocationModel>(
//                       isExpanded: true,
//                       value: _selectedParentStoppage,
//                       items: [
//                         const DropdownMenuItem<LocationModel>(
//                           value: null,
//                           child: Text("Select Pair Stoppage"),
//                         ),
//                         ...nearbyStoppages.map((stoppage) {
//                           return DropdownMenuItem<LocationModel>(
//                             value: stoppage,
//                             child: Text(
//                               "${stoppage.name} (${stoppage.distance?.toStringAsFixed(0)} m)",
//                             ),
//                           );
//                         }).toList(),
//                       ],
//                       onChanged: (value) {
//                         setState(() {
//                           if (value != null) {
//                             // User selected a real stoppage
//                             _selectedParentStoppage = value;
//                             _nameController.text = value.name ?? '';
//                             _suffix = 'B';
//                           } else {
//                             // User selected "Select Pair Stoppage" again
//                             _selectedParentStoppage = null;
//                             _nameController.text = widget.location.name; // reset to original location name
//                             _suffix = _originalSuffix; // reset to original suffix
//                           }
//
//                           _updateStoppageDescription();
//
//                         });
//                       },
//                       hint: const Text("Select Pair Stoppage"),
//                     );
//
//
//
//                 },
//               ),
//             ],
//           ),
///
            // _buildModernCard(
            //   icon: Icons.account_tree_outlined,
            //   iconColor: Colors.teal,
            //   title: "Pair Stoppage",
            //   children: [
            //     FutureBuilder<List<LocationModel>>(
            //       future: _nearbyStoppagesFuture, // Already set elsewhere
            //       builder: (context, snapshot) {
            //         if (snapshot.connectionState == ConnectionState.waiting) {
            //           return const Center(child: CircularProgressIndicator());
            //         }
            //
            //         if (snapshot.hasError) {
            //           return const Text("Failed to fetch nearby stoppages.");
            //         }
            //
            //         // Get data and apply filters:
            //         final allStoppages = snapshot.data ?? [];
            //
            //         // final nearbyStoppages = allStoppages.where((stoppage) {
            //         //   final distance = stoppage.distance ?? 0;
            //         //   // Split on "|", then extract the suffix
            //         //   final nameParts = (stoppage.name ?? '').split('|');
            //         //   final suffix = nameParts.length > 1 ? nameParts.last.trim().toUpperCase() : '';
            //         //
            //         //   return distance <= 200 && suffix == 'A';
            //         // }).toList();
            //         final nearbyStoppages = allStoppages.where((stoppage) {
            //           final distance = stoppage.distance ?? 0;
            //           final name = stoppage.name?.trim() ?? '';
            //
            //           // Ensure it contains the suffix properly
            //           if (!name.contains('|')) return false;
            //
            //           final parts = name.split('|');
            //           final suffix = parts.length > 1 ? parts.last.trim().toUpperCase() : '';
            //
            //           return distance <= 200 && suffix == 'A';
            //         }).toList();
            //
            //
            //
            //
            //         if (nearbyStoppages.isEmpty) {
            //           return const Text("No nearby stoppages found within 200 meters.");
            //         }
            //
            //         // return DropdownButton<LocationModel>(
            //         //   isExpanded: true,
            //         //   value: _selectedParentStoppage,
            //         //   items: [
            //         //     const DropdownMenuItem<LocationModel>(
            //         //       value: null,
            //         //       child: Text("Select Pair Stoppage"),
            //         //     ),
            //         //     ...nearbyStoppages.map((stoppage) {
            //         //       return DropdownMenuItem<LocationModel>(
            //         //         value: stoppage,
            //         //         child: Text(
            //         //           "${stoppage.name} (${stoppage.distance?.toStringAsFixed(0)} m)",
            //         //         ),
            //         //       );
            //         //     }).toList(),
            //         //   ],
            //         //   // onChanged: (value) {
            //         //   //   setState(() {
            //         //   //     if (value != null) {
            //         //   //       // ✅ User selected a real stoppage
            //         //   //       _selectedParentStoppage = value;
            //         //   //
            //         //   //       // Remove suffix (e.g., "XYZ A" → "XYZ")
            //         //   //       final nameWithoutSuffix = (value.name ?? '').trim().replaceAll(RegExp(r'\s+[A-Z]$'), '');
            //         //   //
            //         //   //       _nameController.text = nameWithoutSuffix;
            //         //   //
            //         //   //       _suffix = 'B'; // Set current suffix
            //         //   //     } else {
            //         //   //       // ✅ User selected "Select Pair Stoppage"
            //         //   //       _selectedParentStoppage = null;
            //         //   //       _nameController.text = widget.location.name ?? '';
            //         //   //       _suffix = _originalSuffix;
            //         //   //     }
            //         //   onChanged: (value) {
            //         //     setState(() {
            //         //       if (value != null) {
            //         //         // ✅ User selected a real stoppage
            //         //         _selectedParentStoppage = value;
            //         //
            //         //         // ✅ Remove suffix (e.g., "XYZ | A" → "XYZ")
            //         //         final nameWithoutSuffix = (value.name ?? '').split('|').first.trim();
            //         //
            //         //         _nameController.text = nameWithoutSuffix;
            //         //         _suffix = 'B'; // Set current suffix
            //         //       } else {
            //         //         // ✅ User selected "Select Pair Stoppage"
            //         //         _selectedParentStoppage = null;
            //         //         _nameController.text = widget.location.name ?? '';
            //         //         _suffix = _originalSuffix;
            //         //       }
            //         //
            //         //       _updateStoppageDescription(); // Update full description
            //         //     });
            //         //   },
            //         //   hint: const Text("Select Pair Stoppage"),
            //         // );
            //         return DropdownButton<LocationModel>(
            //           isExpanded: true,
            //           value: _selectedParentStoppage,
            //           items: [
            //             const DropdownMenuItem<LocationModel>(
            //               value: null,
            //               child: Text("Select Pair Stoppage"),
            //             ),
            //             ...nearbyStoppages
            //                 .where((stoppage) {
            //               final name = stoppage.name ?? '';
            //               return name.trim().toUpperCase().endsWith('| A');
            //             })
            //                 .map((stoppage) {
            //               final nameParts = (stoppage.name ?? '').split('|');
            //               final displayName = (stoppage.name ?? '').split('|').first.trim();
            //
            //               final distance = stoppage.distance?.toStringAsFixed(0) ?? '';
            //
            //               return DropdownMenuItem<LocationModel>(
            //                 value: stoppage,
            //                 child: Text("$displayName ($distance m)"),
            //               );
            //             }).toList(),
            //           ],
            //           onChanged: (value) {
            //             setState(() {
            //               if (value != null) {
            //                 _selectedParentStoppage = value;
            //
            //                 // Set name without suffix
            //                 final nameWithoutSuffix = (value.name ?? '').split('|').first.trim();
            //                 _nameController.text = nameWithoutSuffix;
            //
            //                 _suffix = 'B'; // Assign B when pair is selected
            //               } else {
            //                 // Reset to original values
            //                 _selectedParentStoppage = null;
            //                 _nameController.text = widget.location.name ?? '';
            //                 _suffix = _originalSuffix;
            //               }
            //
            //               _updateStoppageDescription();
            //             });
            //           },
            //           hint: const Text("Select Pair Stoppage"),
            //         );
            //
            //
            //       },
            //     ),
            //   ],
            // ),

          _buildModernCard(
            icon: Icons.account_tree_outlined,
            iconColor: Colors.teal,
            title: "Pair Stoppage",
            children: [
              FutureBuilder<List<LocationModel>>(
                future: _nearbyStoppagesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const Text("Failed to fetch nearby stoppages.");
                  }

                  final allStoppages = snapshot.data ?? [];

                  // ✅ Filter by distance only (not suffix)
                  final nearbyStoppages = allStoppages.where((stoppage) {
                    final distance = stoppage.distance ?? 0;
                    return distance <= 200;
                  }).toList();

                  print("Nearby Stoppages: ${nearbyStoppages.map((s) => s.name).toList()}");

                  if (nearbyStoppages.isEmpty) {
                    return const Text("No nearby stoppages found within 200 meters.");
                  }

                  return DropdownButton<LocationModel>(
                    isExpanded: true,
                    value: _selectedParentStoppage,
                    items: [
                      const DropdownMenuItem<LocationModel>(
                        value: null,
                        child: Text("Select Pair Stoppage"),
                      ),
                      ...nearbyStoppages.map((stoppage) {
                        final fullName = stoppage.name ?? '';
                        final distance = stoppage.distance?.toStringAsFixed(0) ?? '';
                        return DropdownMenuItem<LocationModel>(
                          value: stoppage,
                          child: Text("$fullName ($distance m)"),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        if (value != null) {
                          _selectedParentStoppage = value;

                          // ✅ Remove suffix after selecting (e.g., "INDIA GATE | A" → "INDIA GATE")
                          final nameWithoutSuffix = (value.name ?? '').split('|').first.trim();

                          _nameController.text = nameWithoutSuffix;
                          _suffix = 'B'; // Set suffix as needed
                        } else {
                          _selectedParentStoppage = null;
                          _nameController.text = (widget.location.name ?? '').split('|').first.trim();
                          _suffix = _originalSuffix;
                        }

                        _updateStoppageDescription();
                      });
                    },
                    hint: const Text("Select Pair Stoppage"),
                  );
                },
              ),
            ],
          ),



          const SizedBox(height: 10),
            // _buildModernCard(
            //   icon: Icons.drive_file_rename_outline,
            //   iconColor: Colors.deepPurple,
            //   title: "Stoppage Name & Suffix",
            //   children: [
            //     Row(
            //       children: [
            //         Expanded(
            //           flex: 2,
            //           child: TextField(
            //             controller: _nameController,
            //             decoration: InputDecoration(
            //               labelText: "Stoppage Name",
            //               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            //               contentPadding: EdgeInsets.symmetric(
            //                   vertical: SizeConfig.adaptiveHeight(12),
            //                   horizontal: SizeConfig.adaptiveWidth(12)),
            //             ),
            //             onChanged: (_) => setState(_updateStoppageDescription),
            //           ),
            //         ),
            _buildModernCard(
              icon: Icons.drive_file_rename_outline,
              iconColor: Colors.deepPurple,
              title: "Stoppage Name & Suffix",
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      // child: TextField(
                      //   controller: _nameController,
                      //   decoration: InputDecoration(
                      //     labelText: "Stoppage Name",
                      //     border: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //     contentPadding: EdgeInsets.symmetric(
                      //       vertical: SizeConfig.adaptiveHeight(12),
                      //       horizontal: SizeConfig.adaptiveWidth(12),
                      //     ),
                      //     errorText: _stoppageNameError, // Instant validation
                      //   ),
                      //   // inputFormatters: [
                      //   //   FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z\s]')), // Only letters & spaces
                      //   // ],
                      //   inputFormatters: [
                      //     LengthLimitingTextInputFormatter(150),
                      //     // ✅ Allow only alphanumeric and spaces
                      //     FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\s]')),
                      //
                      //     // ✅ Custom validation logic
                      //     TextInputFormatter.withFunction((oldValue, newValue) {
                      //       final newText = newValue.text;
                      //
                      //       final words = newText.split(' ');
                      //       for (var word in words) {
                      //         if (word.length > 3) {
                      //           // 1️⃣ Reject words without vowels (normal words usually contain vowels)
                      //           if (!RegExp(r'[aeiouAEIOU]').hasMatch(word)) {
                      //             return oldValue;
                      //           }
                      //
                      //           // 2️⃣ Reject repeated sequences like CXCXCX or ABABAB
                      //           final repeatedPattern = RegExp(r'^(.{2,4})\1+$');
                      //           if (repeatedPattern.hasMatch(word)) {
                      //             return oldValue;
                      //           }
                      //
                      //           // 3️⃣ Reject too many consecutive same letters
                      //           if (RegExp(r'(.)\1{4,}').hasMatch(word)) {
                      //             return oldValue;
                      //           }
                      //         }
                      //       }
                      //
                      //       return newValue;
                      //     }),
                      //   ],
                      //
                      //   onChanged: (value) {
                      //     // Convert input to uppercase
                      //     final upperText = value.toUpperCase();
                      //
                      //     if (_nameController.text != upperText) {
                      //       _nameController.value = TextEditingValue(
                      //         text: upperText,
                      //         selection: TextSelection.collapsed(offset: upperText.length),
                      //       );
                      //     }
                      //
                      //     // Instant validation
                      //     setState(() {
                      //       _stoppageNameError = upperText.trim().isEmpty
                      //           ? 'Stoppage name is required'
                      //           : null;
                      //
                      //       _updateStoppageDescription();
                      //     });
                      //   },
                      // ),
                      child: TextField(
                        controller: _nameController,
                        focusNode: _nameFocusNode,
                        decoration: InputDecoration(
                          labelText: "Stoppage Name",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: SizeConfig.adaptiveHeight(12),
                            horizontal: SizeConfig.adaptiveWidth(12),
                          ),
                          errorText: _stoppageNameError, // Instant validation
                        ),
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(150),
                          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\s]')),
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            final newText = newValue.text;

                            final words = newText.split(' ');
                            for (var word in words) {
                              if (word.length > 3) {
                                if (!RegExp(r'[aeiouAEIOU]').hasMatch(word)) {
                                  return oldValue;
                                }
                                if (RegExp(r'^(.{2,4})\1+$').hasMatch(word)) {
                                  return oldValue;
                                }
                                if (RegExp(r'(.)\1{4,}').hasMatch(word)) {
                                  return oldValue;
                                }
                              }
                            }

                            return newValue;
                          }),
                        ],
                        onChanged: (value) {
                          // Convert to uppercase
                          final upperText = value.toUpperCase();
                          if (_nameController.text != upperText) {
                            _nameController.value = TextEditingValue(
                              text: upperText,
                              selection: TextSelection.collapsed(offset: upperText.length),
                            );
                          }


                          setState(() {
                            if (value.isEmpty) {
                              _stoppageNameError = 'Stoppage name is required';
                            } else {
                              _stoppageNameError = null;
                            }
                            _updateStoppageDescription();
                          });
                        },
                        onTap: () {
                          if (_nameController.text.isEmpty && _fetchedName != null) {
                            _nameController.text = _fetchedName!;
                          }
                        },
                      ),

                    ),
                    SizedBox(width: SizeConfig.adaptiveWidth(12)),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: TextEditingController(text: _suffix)
                          ..selection = TextSelection.collapsed(offset: _suffix.length),
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Suffix",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: SizeConfig.adaptiveHeight(12),
                              horizontal: SizeConfig.adaptiveWidth(12)),
                        ),
                        onChanged: (val) {
                          setState(() {
                            _suffix = val;
                            _updateStoppageDescription();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                // _buildKeyValueRow("Stoppage Name + Suffix",
                //     "${_nameController.text.trim()} | ${_suffix.trim()}"),
                // _buildKeyValueRow("District Code", _districtCode),
                // _buildKeyValueRow("Stoppage ID", _stoppageId),
                // _buildKeyValueRow(
                //     "New Code",
                //     _districtCode.isNotEmpty && _stoppageId.isNotEmpty
                //         ? "$_districtCode$_stoppageId"
                //         : ""),
                // Stoppage Name + Suffix
                _buildKeyValueRow(
                  "Stoppage Name + Suffix",
                  "${_nameController.text.trim()} | ${_suffix.trim()}",
                ),

// District Code: either show value or dropdown if mismatch
                _showDistrictDropdown
                    ? DropdownButtonFormField<District>(
                  value: _selectedDistrict,
                  items: [
                    DropdownMenuItem<District>(
                      value: null,
                      child: Text("Select District"),
                    ),
                    ..._districtList.map((d) {
                      return DropdownMenuItem<District>(
                        value: d,
                        child: Text("${d.districtName} (${d.districtCode})"),
                      );
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      if (value != null) {
                        _selectedDistrict = value;
                        _districtCode = value.districtCode;
                      } else {
                        // User cancelled selection
                        _selectedDistrict = null;
                        _districtCode = '';
                      }
                    });
                  },
                  decoration: InputDecoration(
                    labelText: "District Code",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                )
                    : _buildKeyValueRow("District Code", _districtCode),


                // Stoppage ID
                _buildKeyValueRow("Stoppage ID", _stoppageId),

              // New Code: combined district code + stoppage ID
                _buildKeyValueRow(
                  "New Code",
                  _districtCode.isNotEmpty && _stoppageId.isNotEmpty
                      ? "$_districtCode$_stoppageId"
                      : "",
                ),

              ],
            ),

            // // _buildModernCard(
            // //   icon: Icons.info_outline_rounded,
            // //   iconColor: Colors.orangeAccent,
            // //   title: "Additional Information",
            // //   children: [
            // //     TextField(
            // //
            // //       controller: _towardsController,
            // //       inputFormatters: [
            // //         FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9 ]')), // Alphanumeric + space
            // //       ],
            // //       onChanged: (_) {
            // //         // Update description whenever towards direction changes
            // //         _updateStoppageDescription();
            // //       },
            // //       decoration: InputDecoration(
            // //         labelText: "Towards Direction",
            // //         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            // //         contentPadding: EdgeInsets.symmetric(
            // //             vertical: SizeConfig.adaptiveHeight(12),
            // //             horizontal: SizeConfig.adaptiveWidth(12)),
            // //       ),
            // //     ),
            //
            //     SizedBox(height: SizeConfig.adaptiveHeight(8)),
            //     TextField(
            //       controller: _descriptionController,
            //       readOnly: true,
            //       decoration: InputDecoration(
            //         labelText: "Stoppage Description",
            //         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            //         filled: true,
            //         fillColor: Colors.grey[200],
            //         contentPadding: EdgeInsets.symmetric(
            //             vertical: SizeConfig.adaptiveHeight(12),
            //             horizontal: SizeConfig.adaptiveWidth(12)),
            //       ),
            //     ),
            //   ],
            // ),
            _buildModernCard(
              icon: Icons.info_outline_rounded,
              iconColor: Colors.orangeAccent,
              title: "Additional Information",
              children: [
                Form(
                  key: _infraFormKeys, // Use the state variable here
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _towardsController,
                        // inputFormatters: [
                        //   FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9 ]')),
                        //   TextInputFormatter.withFunction((oldValue, newValue) {
                        //     return TextEditingValue(
                        //       text: newValue.text.toUpperCase(),
                        //       selection: newValue.selection,
                        //     );
                        //   }),
                        // ],

                        inputFormatters: [

                          LengthLimitingTextInputFormatter(150),
                          // Allow letters, numbers, and spaces
                          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9 ]')),

                          // Convert to uppercase, filter gibberish, and limit to 25 words
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            String newText = newValue.text.toUpperCase();

                            // Split into words
                            final words = newText.split(' ').where((w) => w.isNotEmpty).toList();

                            // Limit to 25 words
                            if (words.length > 25) return oldValue;

                            // Check gibberish for words longer than 3 characters
                            for (var word in words) {
                              if (word.length > 3) {
                                // Reject words without vowels (A, E, I, O, U)
                                if (!RegExp(r'[AEIOU]').hasMatch(word)) return oldValue;

                                // Reject repeated sequences of 2-4 letters (CXCXCX, ABABAB)
                                if (RegExp(r'^(.{2,4})\1+$').hasMatch(word)) return oldValue;

                                // Reject excessive consecutive letters (AAAAA)
                                if (RegExp(r'(.)\1{4,}').hasMatch(word)) return oldValue;
                              }
                            }

                            return TextEditingValue(
                              text: newText,
                              selection: newValue.selection,
                            );
                          }),
                        ],



                        onChanged: (_) {
                          _updateStoppageDescription();
                          _infraFormKeys.currentState?.validate(); // Validate instantly
                        },
                        decoration: InputDecoration(
                          labelText: "Towards Direction *",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Towards Direction is required';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: _descriptionController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Stoppage Description",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),



            _buildModernCard(
              icon: Icons.list_alt,
              iconColor: Colors.tealAccent[700]!,
              title: "Additional Settings",
              children: [
                // _buildModernCard(
                //   icon: Icons.settings,
                //   iconColor: Colors.orange,
                //   title: "Infra Details",
                //   children: [
                //     // Infra Type Dropdown
                //     DropdownButtonFormField<String>(
                //       value: _selectedInfraType,
                //       decoration: InputDecoration(
                //         labelText: "Infra Type",
                //         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                //         contentPadding: EdgeInsets.symmetric(
                //           vertical: SizeConfig.adaptiveHeight(12),
                //           horizontal: SizeConfig.adaptiveWidth(12),
                //         ),
                //       ),
                //       items: ['BQS', 'Plate']
                //           .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                //           .toList(),
                //       onChanged: (value) {
                //         setState(() {
                //           _selectedInfraType = value!;
                //           _infraValueController.clear(); // Clear previous input
                //         });
                //       },
                //     ),
                //
                //     SizedBox(height: SizeConfig.adaptiveHeight(12)),
                //
                //     // Show TextField dynamically based on selection
                //     if (_selectedInfraType != null)
                //       TextField(
                //         controller: _infraValueController,
                //         keyboardType: TextInputType.number,
                //         decoration: InputDecoration(
                //           labelText: "Enter value for $_selectedInfraType",
                //           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                //           contentPadding: EdgeInsets.symmetric(
                //             vertical: SizeConfig.adaptiveHeight(12),
                //             horizontal: SizeConfig.adaptiveWidth(12),
                //           ),
                //         ),
                //       ),
              ///working code

                _buildModernCard(
                  icon: Icons.settings,
                  iconColor: Colors.orange,
                  title: "Infra Details",
                  children: [
                    // Wrap Dropdown & Field inside a Form
                    Form(
                      key: _infraFormKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction, // 👈 auto-validate on interaction
                      child: Column(
                        children: [
                          // Dropdown for Infra Type
                          DropdownButtonFormField<String>(
                            value: _selectedInfraType,
                            decoration: InputDecoration(
                              labelText: "Infra Type",
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: SizeConfig.adaptiveHeight(12),
                                horizontal: SizeConfig.adaptiveWidth(12),
                              ),
                            ),
                            autovalidateMode: AutovalidateMode.onUserInteraction, // 👈 auto-validate
                            items: ['BQS', 'Plate']
                                .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedInfraType = value!;
                                // _infraValueController.clear();
                                if (_selectedInfraType == 'Plate') {
                                  // Automatically set the value to 1
                                  _infraValueController.text = '1';
                                } else {
                                  // Clear for other types
                                  _infraValueController.clear();
                                }
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Select Infra Type';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: SizeConfig.adaptiveHeight(12)),

                          // TextFormField for Infra Value
                          if (_selectedInfraType != null )
                            TextFormField(
                              controller: _infraValueController,
                              keyboardType: TextInputType.number,
                              readOnly: _selectedInfraType == 'Plate',
                              autovalidateMode: AutovalidateMode.onUserInteraction, // 👈 auto-validate
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly, // ✅ Allow only 0-9
                                LengthLimitingTextInputFormatter(1),             // Max 2 digits

                              ],
                              decoration: InputDecoration(
                                labelText: "Enter value for $_selectedInfraType",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: SizeConfig.adaptiveHeight(12),
                                  horizontal: SizeConfig.adaptiveWidth(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Enter the $_selectedInfraType value';
                                }
                                return null;
                              },
                            ),

                            // TextFormField(
                            //   controller: _infraValueController,
                            //   keyboardType: TextInputType.number,
                            //   autovalidateMode: AutovalidateMode.onUserInteraction,
                            //   maxLength: 2, // Allows max 2 digits
                            //   inputFormatters: [
                            //     FilteringTextInputFormatter.digitsOnly, // Only numbers
                            //   ],
                            //   decoration: InputDecoration(
                            //     labelText: "Enter value for $_selectedInfraType",
                            //     counterText: '', // Hides maxLength counter
                            //     border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            //     contentPadding: EdgeInsets.symmetric(
                            //       vertical: SizeConfig.adaptiveHeight(12),
                            //       horizontal: SizeConfig.adaptiveWidth(12),
                            //     ),
                            //   ),
                            //   validator: (value) {
                            //     if (value == null || value.trim().isEmpty) {
                            //       return 'Enter the $_selectedInfraType value';
                            //     }
                            //
                            //     final int? intValue = int.tryParse(value.trim());
                            //
                            //     if (intValue == null || intValue < 1 || intValue > 10) {
                            //       return 'Value must be between 1 and 10';
                            //     }
                            //
                            //     return null;
                            //   },
                            // ),

                        ],
                      ),
                    )

                  ],
                ),



                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                //
                //     // Display computed backend value dynamically
                //     if (_infraValueController.text.isNotEmpty)
                //       Builder(builder: (_) {
                //         final input = int.tryParse(_infraValueController.text.trim()) ?? 0;
                //         final computedValue = input * 40;
                //         // return Text(
                //         //   // "Value to be saved: $computedValue meters",
                //         //   style: const TextStyle(fontWeight: FontWeight.bold),
                //         // );
                //       }),
                //   ],
                // ),
                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                DropdownButtonFormField<String>(
                  value: _selectedWheelchairAccess,
                  decoration: InputDecoration(
                    labelText: "Wheelchair Accessibility",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(
                        vertical: SizeConfig.adaptiveHeight(12),
                        horizontal: SizeConfig.adaptiveWidth(12)),
                  ),
                  items: ['Yes', 'No']
                      .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedWheelchairAccess = value!;
                    });
                  },
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: SizeConfig.adaptiveHeight(12),
                      horizontal: SizeConfig.adaptiveWidth(12),
                    ),
                  ),
                  items: ['Select Category', 'Bus_Stop', 'Terminal', 'Depot']
                      .map((val) => DropdownMenuItem<String>(
                    value: val == 'Select Category' ? null : val,
                    child: Text(val),
                    enabled: val != 'Select Category', // disable 'Select Category'
                  ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),
              ],
            ),



            // --------------------------
            // Nearby Landmarks Search Card
            // --------------------------
            _buildModernCard(
              icon: Icons.place_outlined,
              iconColor: Colors.indigoAccent,
              title: "Nearby Landmarks(Optional)",
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                  TextField(
                  controller: _searchController,
                  onChanged: (query) {
                    // Cancel previous debounce timer
                    if (_debounce?.isActive ?? false) _debounce!.cancel();

                    // Start a new debounce timer
                    _debounce = Timer(const Duration(milliseconds: 200), () async {
                      final trimmedQuery = query.trim();

                      // Clear immediately if empty
                      if (trimmedQuery.isEmpty) {
                        setState(() {
                          _landmarkSearchResults = [];
                        });
                        return;
                      }

                      // Perform search based on source
                      List<String> results = [];
                      if (_useGoogle) {
                        results = await _searchGooglePlaces(trimmedQuery);
                      } else {
                        results = await _searchDatabase(trimmedQuery);
                      }

                      // Filter results
                      final filteredResults = results
                          .where((r) =>
                      r.toLowerCase().contains(trimmedQuery.toLowerCase()) &&
                          !_selectedLandmarks.contains(r))
                          .toList();

                      if (mounted) {
                        setState(() {
                          _landmarkSearchResults = filteredResults;
                        });
                      }
                    });
                  },
                  decoration: InputDecoration(
                    labelText: "Search Landmarks",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _useGoogle = true),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6.0),
                            child: Icon(
                              Icons.public,
                              color: _useGoogle ? Colors.indigoAccent : Colors.grey,
                            ),
                          ),
                        ),
                        // GestureDetector(
                        //   onTap: () => setState(() => _useGoogle = false),
                        //   child: Padding(
                        //     padding: const EdgeInsets.symmetric(horizontal: 6.0),
                        //     child: Icon(
                        //       Icons.storage,
                        //       color: !_useGoogle ? Colors.indigoAccent : Colors.grey,
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: SizeConfig.adaptiveHeight(12),
                      horizontal: SizeConfig.adaptiveWidth(12),
                    ),
                  ),
                ),



                const SizedBox(height: 12),

                    // Display search results as selectable chips
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _landmarkSearchResults.isNotEmpty
                          ? Wrap(
                        key: ValueKey('searchResults'),
                        spacing: 8,
                        runSpacing: 8,
                        children: _landmarkSearchResults.map((landmark) {
                          return ActionChip(
                            label: Text(landmark),
                            onPressed: () {
                              if (!_selectedLandmarks.contains(landmark)) {
                                setState(() {
                                  _selectedLandmarks.add(landmark);
                                  // final base = "${_nameController.text} | ${_suffix}";
                                  // _descriptionController.text =
                                  //     [base, ..._selectedLandmarks].join(", ");
                                  _updateStoppageDescription();
                                  _landmarkSearchResults.remove(landmark);
                                });
                              }
                            },
                            backgroundColor: Colors.indigoAccent.shade100,
                            labelStyle: const TextStyle(color: Colors.white),
                          );
                        }).toList(),
                      )
                          : (_searchController.text.isNotEmpty
                          ? Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          "No results found.",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )


                          : const SizedBox.shrink()),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // --------------------------
            // Selected Landmarks Card
            // --------------------------
            _buildModernCard(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              title: "Selected Landmarks(optional)",
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: _selectedLandmarks.isNotEmpty
                      ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedLandmarks.map((landmark) {
                      return Chip(
                        label: Text(landmark),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () {
                          setState(() {
                            _selectedLandmarks.remove(landmark);
                            // final base = "${_nameController.text} | ${_suffix}";
                            // _descriptionController.text =
                            //     [base, ..._selectedLandmarks].join(", ");
                            _updateStoppageDescription();
                          });
                        },
                        backgroundColor: Colors.green.shade400,
                        labelStyle: const TextStyle(color: Colors.white),
                      );
                    }).toList(),
                  )
                      : const Text("No landmarks selected."),
                ),
              ],
            ),

            _buildModernCard(
              icon: Icons.image_outlined,
              iconColor: Colors.pinkAccent,
              title: "Upload Images",
              children: [
                LocationImagePicker(
                  onImagesUpdated: (images) {
                    setState(() {
                      _images = images.map((e) => File(e.path)).toList();
                    });
                  },
                ),
              ],
            ),
            ///manual fields end

            SizedBox(height: SizeConfig.adaptiveHeight(20)),


// ==========================
            /// Autofilled Information Card
            // ==========================
          //   Container(
          //     width: double.infinity,
          //     padding: const EdgeInsets.all(16),
          //     decoration: BoxDecoration(
          //       gradient: LinearGradient(
          //         colors: [Colors.teal.shade50, Colors.teal.shade100],
          //         begin: Alignment.topLeft,
          //         end: Alignment.bottomRight,
          //       ),
          //       borderRadius: BorderRadius.circular(16),
          //       boxShadow: [
          //         BoxShadow(
          //           color: Colors.black12,
          //           blurRadius: 8,
          //           offset: const Offset(0, 4),
          //         ),
          //       ],
          //     ),
          //     child: Row(
          //       crossAxisAlignment: CrossAxisAlignment.start,
          //       children: [
          //         Container(
          //           padding: const EdgeInsets.all(8),
          //           decoration: BoxDecoration(
          //             color: Colors.teal,
          //             borderRadius: BorderRadius.circular(8),
          //           ),
          //           child: const Icon(Icons.autorenew, color: Colors.white, size: 24),
          //         ),
          //         const SizedBox(width: 12),
          //         Expanded(
          //           child: Column(
          //             crossAxisAlignment: CrossAxisAlignment.start,
          //             children: const [
          //               Text(
          //                 "Auto-filled Information",
          //                 style: TextStyle(
          //                   fontSize: 16,
          //                   fontWeight: FontWeight.bold,
          //                   color: Colors.teal,
          //                 ),
          //               ),
          //               SizedBox(height: 4),
          //               Text(
          //                 "System generated data",
          //                 style: TextStyle(
          //                   fontSize: 14,
          //                   color: Colors.cyan,
          //                 ),
          //               ),
          //             ],
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          //   SizedBox(height: SizeConfig.adaptiveHeight(12)),
          //   _buildModernCard(
          //     icon: Icons.info_outline,
          //     iconColor: primaryColor,
          //     title: "location Details",
          //     children: [
          //       _buildModernTextField(_nameController, "Location Name"),
          //       SizedBox(height: SizeConfig.adaptiveHeight(8)),
          //       _buildModernTextField(_aliasController, "Alias", readOnly: true),
          //       SizedBox(height: SizeConfig.adaptiveHeight(8)),
          //       _buildModernTextField(_stoppageCodeController, "Stoppage Code"),
          //     ],
          //   ),
          //
          //   // ==========================
          //   // District / Region Card
          //   // ==========================
          //   _buildModernCard(
          //     icon: Icons.map,
          //     iconColor: accentColor,
          //     title: "District / Region",
          //     trailing: ElevatedButton(
          //       onPressed: () {
          //         setState(() {
          //           _districtController.text = _geoResults['Admin Level 3'] ?? '';
          //         });
          //       },
          //       style: ElevatedButton.styleFrom(
          //         backgroundColor: primaryColor,
          //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          //         padding: EdgeInsets.symmetric(
          //             vertical: SizeConfig.adaptiveHeight(10),
          //             horizontal: SizeConfig.adaptiveWidth(16)),
          //       ),
          //       child: Text("Auto Detect", style: TextStyle(color: Colors.white)),
          //     ),
          //     children: [
          //       _buildModernTextField(_districtController, "District / Region", readOnly: true),
          //     ],
          //   ),
          //
          //   _buildModernCard(
          //     icon: Icons.analytics_outlined,
          //     iconColor: secondaryColor,
          //     title: "API District Analysis",
          //     children: _geoResults.entries.map((entry) {
          //       return Padding(
          //         padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
          //         child: Row(
          //           children: [
          //             Expanded(
          //               flex: 2,
          //               child: Text(
          //                 entry.key,
          //                 style: TextStyle(
          //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //                   fontWeight: FontWeight.w600,
          //                   color: Colors.grey[700],
          //                 ),
          //               ),
          //             ),
          //             Expanded(
          //               flex: 3,
          //               child: Text(
          //                 entry.value,
          //                 textAlign: TextAlign.right,
          //                 style: TextStyle(
          //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //                   fontWeight: FontWeight.w500,
          //                   color: primaryColor,
          //                 ),
          //               ),
          //             ),
          //           ],
          //         ),
          //       );
          //     }).toList(),
          //   ),
          //
          // ///kept for future
          //   // _buildModernCard(
          //   //   icon: Icons.crop_free,
          //   //   iconColor: Colors.purple,
          //   //   title: "Geofencing Shape",
          //   //   children: [
          //   //     Row(
          //   //       children: [
          //   //         Expanded(
          //   //           flex: 2,
          //   //           child: Text(
          //   //             "Shape Type",
          //   //             style: TextStyle(
          //   //               fontSize: SizeConfig.adaptiveFontSize(14),
          //   //               fontWeight: FontWeight.w600,
          //   //               color: Colors.grey[700],
          //   //             ),
          //   //           ),
          //   //         ),
          //   //         Expanded(
          //   //           flex: 3,
          //   //           child: Text(
          //   //             (widget.shapeType?.isNotEmpty == true) ? widget.shapeType! : '',
          //   //             textAlign: TextAlign.right,
          //   //             style: TextStyle(
          //   //               fontSize: SizeConfig.adaptiveFontSize(14),
          //   //               fontWeight: FontWeight.w500,
          //   //               color: primaryColor,
          //   //             ),
          //   //           ),
          //   //         ),
          //   //       ],
          //   //     ),
          //   //     if (widget.shapeType == 'Circle' && widget.radius != null)
          //   //       Padding(
          //   //         padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
          //   //         child: Row(
          //   //           children: [
          //   //             Expanded(
          //   //               flex: 2,
          //   //               child: Text(
          //   //                 "Radius",
          //   //                 style: TextStyle(
          //   //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //   //                   fontWeight: FontWeight.w600,
          //   //                   color: Colors.grey[700],
          //   //                 ),
          //   //               ),
          //   //             ),
          //   //             Expanded(
          //   //               flex: 3,
          //   //               child: Text(
          //   //                 "${widget.radius} m",
          //   //                 textAlign: TextAlign.right,
          //   //                 style: TextStyle(
          //   //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //   //                   fontWeight: FontWeight.w500,
          //   //                   color: primaryColor,
          //   //                 ),
          //   //               ),
          //   //             ),
          //   //           ],
          //   //         ),
          //   //       ),
          //   //     if (widget.shapeType == 'Polygon' && widget.polygonPoints != null && widget.polygonPoints!.isNotEmpty)
          //   //       Column(
          //   //         crossAxisAlignment: CrossAxisAlignment.start,
          //   //         children: [
          //   //           SizedBox(height: SizeConfig.adaptiveHeight(4)),
          //   //           Text("Polygon Coordinates:",
          //   //               style: TextStyle(
          //   //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //   //                   fontWeight: FontWeight.w600,
          //   //                   color: Colors.grey[700])),
          //   //           ...widget.polygonPoints!.asMap().entries.map((entry) {
          //   //             final index = entry.key + 1;
          //   //             final point = entry.value;
          //   //             return Padding(
          //   //               padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(2)),
          //   //               child: Text(
          //   //                 "$index: ${point.latitude}, ${point.longitude}",
          //   //                 textAlign: TextAlign.right,
          //   //                 style: TextStyle(
          //   //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //   //                   fontWeight: FontWeight.w500,
          //   //                   color: primaryColor,
          //   //                 ),
          //   //               ),
          //   //             );
          //   //           }).toList(),
          //   //         ],
          //   //       ),
          //   //   ],
          //   // ),
          //
          //   _buildModernCard(
          //     icon: Icons.location_on_outlined,
          //     iconColor: Colors.redAccent,
          //     title: "Location Details",
          //     children: [
          //       Row(
          //         children: [
          //           Expanded(
          //             flex: 2,
          //             child: Text(
          //               "Latitude",
          //               style: TextStyle(
          //                 fontSize: SizeConfig.adaptiveFontSize(14),
          //                 fontWeight: FontWeight.w600,
          //                 color: Colors.grey[700],
          //               ),
          //             ),
          //           ),
          //           Expanded(
          //             flex: 3,
          //             child: Text(
          //               "${widget.location.latitude}",
          //               textAlign: TextAlign.right,
          //               style: TextStyle(
          //                 fontSize: SizeConfig.adaptiveFontSize(14),
          //                 fontWeight: FontWeight.w500,
          //                 color: primaryColor,
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //       Padding(
          //         padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
          //         child: Row(
          //           children: [
          //             Expanded(
          //               flex: 2,
          //               child: Text(
          //                 "Longitude",
          //                 style: TextStyle(
          //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //                   fontWeight: FontWeight.w600,
          //                   color: Colors.grey[700],
          //                 ),
          //               ),
          //             ),
          //             Expanded(
          //               flex: 3,
          //               child: Text(
          //                 "${widget.location.longitude}",
          //                 textAlign: TextAlign.right,
          //                 style: TextStyle(
          //                   fontSize: SizeConfig.adaptiveFontSize(14),
          //                   fontWeight: FontWeight.w500,
          //                   color: primaryColor,
          //                 ),
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ],
          //   ),
            SizedBox(height: SizeConfig.adaptiveHeight(20)),

          ],
        ),

      ),



      // bottomNavigationBar: Container(
      //   color: Colors.transparent, // keep transparent so shadow is visible
      //   padding: const EdgeInsets.all(16),
      //   child: GestureDetector(
      //     onTap: () {
      //       if (_images.isEmpty) {
      //         ScaffoldMessenger.of(context).showSnackBar(
      //             const SnackBar(content: Text("Please add at least 1 image")));
      //         return;
      //       }
      //       // TODO: Save location to DB
      //       ScaffoldMessenger.of(context).showSnackBar(
      //         const SnackBar(content: Text("Location Saved!")),
      //       );
      //     },
      //     child: Container(
      //       height: 60,
      //       decoration: BoxDecoration(
      //         gradient: const LinearGradient(
      //           colors: [Color(0xFF4B6CB7), Color(0xFF182848)],
      //           begin: Alignment.topLeft,
      //           end: Alignment.bottomRight,
      //         ),
      //         borderRadius: BorderRadius.circular(16),
      //         boxShadow: [
      //           BoxShadow(
      //             color: Colors.black26,
      //             blurRadius: 8,
      //             offset: const Offset(0, 4),
      //           ),
      //         ],
      //       ),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.center,
      //         children: const [
      //           Icon(Icons.save, color: Colors.white, size: 24),
      //           SizedBox(width: 8),
      //           Text(
      //             "Save",
      //             style: TextStyle(
      //               color: Colors.white,
      //               fontSize: 18,
      //               fontWeight: FontWeight.bold,
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //   ),
      // ),

///
//       bottomNavigationBar: Container(
//         color: Colors.transparent,
//         padding: const EdgeInsets.all(16),
//         child: Consumer<SaveLocationViewModel>(
//           builder: (context, viewModel, child) {
//             return GestureDetector(
//               onTap: () async {
//                 if (_images.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text("Please add at least 1 image")),
//                   );
//                   return;
//                 }
//
//                 final int infraInput = int.tryParse(_infraValueController.text.trim()) ?? 0;
//                 final double computedRadius = infraInput * 40.0; // in meters
//
//                 String finalSuffix = _suffix;
//                 String finalName = _nameController.text.trim();
//                 if (_selectedParentStoppage != null) {
//                   finalSuffix = 'B';
//                   finalName = "${_selectedParentStoppage!.name} $finalSuffix";
//                 }
//
//
//
//                 final String? newCode = (_districtCode.isNotEmpty && _stoppageId.isNotEmpty)
//                     ? "$_districtCode-$_stoppageId"
//                     : null;
//
// // Shape type and radius
//
//                 // ✅ Use the provided viewModel from Consumer, NOT _viewModel
//                 await viewModel.saveLocation(
//                   location: widget.location,
//                   isDatabaseLocation: widget.isDatabaseLocation,
//                   shapeType: (widget.shapeType?.isNotEmpty == true) ? widget.shapeType : 'Circle',
//                   radius: computedRadius,
//                   polygonPoints: widget.polygonPoints
//                       ?.map((p) => {'latitude': p.latitude, 'longitude': p.longitude})
//                       .toList(),
//                   name: _nameController.text.trim(),
//                   alias: _aliasController.text.trim(),
//                   newCode: newCode,
//                   stoppageCode: _stoppageCodeController.text.trim(),
//                   district: _districtController.text.trim(),
//                   districtCode: _districtCode,
//                   stoppageId: _stoppageId,
//                   suffix: _suffix,
//                   parentStoppage: _selectedParentStoppage,
//                   towards: _towardsController.text.trim(),
//                   stoppageDescription: _descriptionController.text.trim(),
//                   infraType: _selectedInfraType.toString(),
//                   wheelchairAccess: _selectedWheelchairAccess,
//                   category: _selectedCategory,
//                   selectedLandmarks: _selectedLandmarks,
//                   noOfBqs: infraInput,
//
//                   // Optional: if needed in future
//                   // noOfPlates: _selectedInfraType == 'Plate' ? infraInput : null,
//                   // images: _images,
//                   // type: 'Stoppage',
//                   // branch: 'BranchName',
//                   // company: 'CompanyName',
//                   // addedBy: 'UserName',
//                 );
//
//                 // ✅ Use the same viewModel for checking status
//                 // if (viewModel.isSuccess) {
//                 //   ScaffoldMessenger.of(context).showSnackBar(
//                 //     const SnackBar(content: Text("Location Saved Successfully!")),
//                 //   );
//                 //   Navigator.of(context).pop(true); // close the page
//                 //
//                 // } else if (viewModel.errorMessage != null) {
//                 //   ScaffoldMessenger.of(context).showSnackBar(
//                 //     SnackBar(content: Text("Error: ${viewModel.errorMessage}")),
//                 //   );
//                 // }
//
//                 if (viewModel.isSuccess) {
//                   // Show modern popup dialog
//                   await showModernDialog(
//                     context,
//                     title: "Success",
//                     message: "Location Saved Successfully!",
//                     icon: Icons.check_circle_outline,
//                     iconColor: Colors.green,
//                     duration: const Duration(seconds: 2), // dialog auto closes after 3 seconds
//                   );
//
//                   // After dialog is dismissed, pop the page and send true to refresh map
//                   Navigator.of(context).pop(true);
//                 } else if (viewModel.errorMessage != null) {
//                   await showModernDialog(
//                     context,
//                     title: "Error",
//                     message: viewModel.errorMessage!,
//                     icon: Icons.error_outline,
//                     iconColor: Colors.red,
//                     duration: const Duration(seconds: 3),
//                   );
//                 }
//
//               },
//               child: Container(
//                 height: 60,
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF4B6CB7), Color(0xFF182848)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: const [
//                     BoxShadow(
//                       color: Colors.black26,
//                       blurRadius: 8,
//                       offset: Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: viewModel.isLoading
//                     ? const Center(child: CircularProgressIndicator(color: Colors.white))
//                     : Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: const [
//                     Icon(Icons.save, color: Colors.white, size: 24),
//                     SizedBox(width: 8),
//                     Text(
//                       "Save",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),

      bottomNavigationBar: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.all(16),
        child: Consumer<SaveLocationViewModel>(
          builder: (context, viewModel, child) {
            return GestureDetector(
              onTap: () async {

                if (_infraFormKey.currentState!.validate()) {
                    // ✅ Form is valid, now safely extract the value
                    final int _infraInput = int.tryParse(_infraValueController.text.trim()) ?? 0;
                    final double _computedRadius = _infraInput * 40.0;

                    print('Infra Value: $_infraInput');
                    print('Computed Radius: $_computedRadius');

                    // Proceed with API call or logic...
                  } else {
                    // ❌ Show errors if any field is invalid
                    print('Validation failed');
                  }

                // ✅ Parse and check infra input
                final int _infraInput = int.tryParse(_infraValueController.text.trim()) ?? 0;
                if (_infraInput <= 0 || _infraInput >=10) {
                  // ❌ Show popup error if value is empty or 0
                  await showModernDialog(
                    context,
                    title: "Invalid BQS Value",
                    message: "Please enter a valid BQS value",
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  );
                  return;
                }

                // 3️⃣ Custom field validations
                if (_nameController.text.trim().isEmpty && _selectedParentStoppage == null) {
                  await showModernDialog(
                    context,
                    title: "Missing Stoppage Name",
                    message: "Please enter the stoppage name",
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  );
                  return;
                }

                if (_districtCode.isEmpty) {
                  await showModernDialog(
                    context,
                    title: "Missing District Code",
                    message: "Please provide a valid district code",
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  );
                  return;
                }
                final double _computedRadius = _infraInput * 50.0;

                // Infra input & radius calculation
                // final int infraInput = int.tryParse(_infraValueController.text.trim()) ?? 0;
                // final double computedRadius = infraInput * 40.0;

                // if (_infraFormKey.currentState!.validate()) {
                //   // ✅ Form is valid, now safely extract the value
                //   final int _infraInput = int.tryParse(_infraValueController.text.trim()) ?? 0;
                //   final double _computedRadius = _infraInput * 40.0;
                //
                //   print('Infra Value: $_infraInput');
                //   print('Computed Radius: $_computedRadius');
                //
                //   // Proceed with API call or logic...
                // } else {
                //   // ❌ Show errors if any field is invalid
                //   print('Validation failed');
                // }



                // Handle suffix & final name
                String finalSuffix = _suffix;
                String finalName = _nameController.text.trim();

                if (_selectedParentStoppage != null) {
                  finalSuffix = 'B';
                  finalName = "${(_selectedParentStoppage!.name).split('|').first.trim()} | $finalSuffix";
                }else {
                  finalName = "${_nameController.text.trim()} | $finalSuffix";
                }

                // String FinalstoppageName = "$finalName|$finalSuffix";

                if (finalName.trim().length <= 3) { // "| A" has length 3
                  await showModernDialog(
                    context,
                    title: "Invalid Stoppage Name",
                    message: "Please enter a valid stoppage name",
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  );
                  return;
                }

                final String? newCode = (_districtCode.isNotEmpty && _stoppageId.isNotEmpty)
                    ? "$_districtCode$_stoppageId"
                    : null;

                if (_images.isEmpty) {
                  // ScaffoldMessenger.of(context).showSnackBar(
                  //   const SnackBar(content: Text("Please add at least 1 image")),
                  // );
                  // return;
                  await showModernDialog(
                    context,
                    title: "Missing Image",
                    message: "Please add at least 1 image",
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  );
                  return;
                }




                // Call saveLocation in ViewModel
                await viewModel.saveLocation(
                  location: widget.location,
                  isDatabaseLocation: widget.isDatabaseLocation,
                  shapeType: widget.shapeType.isNotEmpty ? widget.shapeType : 'Circle',
                  // radius: computedRadius,
                  radius: _computedRadius,
                  // polygonPoints: widget.polygonPoints
                  //     ?.map((p) => {'latitude': p.latitude, 'longitude': p.longitude})
                  //     .toList(),
                  // polygonPoints: (widget.polygonPoints != null && widget.polygonPoints!.isNotEmpty)
                  //     ? widget.polygonPoints!
                  //     .map((p) => {'lat': p.latitude, 'lng': p.longitude})
                  //     .toList()
                  //     : [
                  //   {
                  //     'lat': widget.location.latitude,
                  //     'lng': widget.location.longitude,
                  //   }
                    polygonPoints: (widget.polygonPoints != null && widget.polygonPoints!.isNotEmpty)
                        ? widget.polygonPoints!
                        .map((p) => {
                      'lat': double.parse(p.latitude.toStringAsFixed(6)),
                      'lng': double.parse(p.longitude.toStringAsFixed(6)),
                    })
                        .toList()
                        : [
                      {
                        'lat': double.parse(widget.location.latitude.toStringAsFixed(6)),
                        'lng': double.parse(widget.location.longitude.toStringAsFixed(6)),
                      }


                    ],

                  name: finalName,
                  alias: _aliasController.text.trim(),
                  newCode: newCode,
                  // stoppageCode: _stoppageCodeController.text.trim(),
                  stoppageCode: newCode.toString(),
                  // district: _districtController.text.trim(),
                  district: _district,
                  districtCode: _districtCode,
                  StateCode: _stateCode,

                  sublocalityName: _subLocality,

                  stoppageId: _stoppageId,
                  suffix: _suffix,
                  parentStoppage: _selectedParentStoppage,
                  towards: _towardsController.text.trim(),
                  stoppageDescription: _descriptionController.text.trim(),
                  infraType: _selectedInfraType ?? '',
                  wheelchairAccess: _selectedWheelchairAccess,
                  category: _selectedCategory,
                  selectedLandmarks: _selectedLandmarks,
                  noOfBqs: _infraInput,
                  // noOfBqs: infraInput,
                  // files: _images.map((img) => MapEntry('images[]', img)).toList(),
                  images: _images,
                );

                // Handle success/error dialogs
                if (viewModel.isSuccess) {
                  await showModernDialog(
                    context,
                    title: "Success",
                    message: "Location Saved Successfully!",
                    icon: Icons.check_circle_outline,
                    iconColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  );
                  Navigator.of(context).pop(true);
                } else if (viewModel.errorMessage != null) {
                  await showModernDialog(
                    context,
                    title: "Error",
                    message: viewModel.errorMessage!,
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  );
                }
              },
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4B6CB7), Color(0xFF182848)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: viewModel.isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.save, color: Colors.white, size: 24),
                    SizedBox(width: 8),
                    Text(
                      "Save",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),




    );
  }

  Widget _buildModernCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    List<Widget>? children,
    Widget? trailing,
  }) {
    return Card(
      color: cardColor,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedRotation(
                  turns: 0.05,
                  duration: const Duration(seconds: 1),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                SizedBox(width: SizeConfig.adaptiveWidth(12)),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(18),
                          fontWeight: FontWeight.bold,
                          color: iconColor)),
                ),
                if (trailing != null) trailing,
              ],
            ),
            if (children != null) ...[
              SizedBox(height: SizeConfig.adaptiveHeight(12)),
              ...children
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModernTextField(TextEditingController controller, String label,
      {bool readOnly = false}) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: readOnly ? true : false,
        fillColor: readOnly ? Colors.grey[200] : null,
        contentPadding: EdgeInsets.symmetric(
            vertical: SizeConfig.adaptiveHeight(12),
            horizontal: SizeConfig.adaptiveWidth(12)),
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              key,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(14),
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(14),
                fontWeight: FontWeight.w500,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }





}
