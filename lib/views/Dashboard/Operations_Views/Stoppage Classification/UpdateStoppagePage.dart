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

class Updatestoppagepage extends StatefulWidget {
  final LocationModel location;
  final bool isDatabaseLocation;
  final String shapeType; // 'Circle' or 'Polygon'
  final double? radius; // if circle
  final List<LatLng>? polygonPoints; // if polygon

  final List<LocationModel>? dbSearchResults;


  const Updatestoppagepage({
    super.key,
    required this.location,
    required this.isDatabaseLocation,
    required this.shapeType,
    this.radius,
    this.polygonPoints,
    this.dbSearchResults,
  });





  @override
  State<Updatestoppagepage> createState() => _UpdatestoppagepageState();
}

class _UpdatestoppagepageState extends State<Updatestoppagepage> {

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




  // late final SaveLocationViewModel _viewModel;
  final ApiService _apiService = ApiService();
  late final MapViewModel viewModel;
  late Future<List<LocationModel>> _nearbyStoppagesFuture;

  // Declare at the top of your widget
  final GlobalKey<FormState> _infraFormKey = GlobalKey<FormState>();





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
  //
  //   _nearbyStoppagesFuture = _getNearbyStoppages();
  //
  //   final location = widget.location;
  //
  //   // Prefill basic text fields
  //   _nameController.text = location.name;
  //   _aliasController.text = location.alias;
  //   _stoppageCodeController.text = location.stoppageCode;
  //   _districtController.text = location.address;
  //   _towardsController.text = location.towardsDirections;
  //   _descriptionController.text = location.stoppageDescription ?? '';
  //   _infraValueController.text = location.noOfBqs.toString();
  //
  //   // _aliasController.text = ''; // will set below after getting name
  //   // _districtController.text = '';
  //
  //   // Prefill dropdowns/selections
  //   _selectedCategory = location.stoppageCategory;
  //   _selectedWheelchairAccess = location.wheelchairAccessible;
  //   _selectedInfraType = location.bqsType;
  //
  //   // Pre-fill landmarks
  //   if (location.nearbyLandmarks.isNotEmpty) {
  //     _selectedLandmarks = location.nearbyLandmarks.split(',').map((e) => e.trim()).toList();
  //   }
  //
  //   // Pre-fill district and state codes
  //   _districtCode = location.districtCode;
  //   _stateCode = location.stateCode ?? '';
  //   _suffix = location.suffix;
  //   _stoppageId = location.newCode; // or regenerate if needed
  //
  //   // Geo results placeholders
  //   _geoResults = {
  //     'District': location.districtRegion,
  //     'SubLocality': '', // Fill from geocoding later if needed
  //   };
  //
  //   // Pre-fill stoppage description using listener
  //   _nameController.addListener(_updateStoppageDescription);
  //   _towardsController.addListener(_updateStoppageDescription);
  //
  //   _saveOriginalValues();
  //
  //   if (!widget.isDatabaseLocation) {
  //     _fetchGeocodingResults();
  //   }
  //
  //
  //   // if (widget.isDatabaseLocation) {
  //   //   _fetchGeocodingResults();
  //   //   // From DB
  //   //   _nameController.text = widget.location.name;
  //   //   _aliasController.text = widget.location.name;
  //   //   _stoppageCodeController.text = widget.location.stoppageCode;
  //   //   _districtController.text = widget.location.address;
  //   // } else {
  //   //   // Google Location
  //   //   _fetchGeocodingResults();
  //   // }
  //   //
  //   // ///manual fields
  //   // // _descriptionController.text = "${_nameController.text} | ${_suffix}";
  //   // _towardsController.text = ''; // Set manually if not found from API
  //   // _nameController.addListener(_updateStoppageDescription);
  //   // // _suffixController.addListener(_updateStoppageDescription);
  //   //
  //   // _saveOriginalValues();
  // }

  @override
  void initState() {
    super.initState();
    viewModel = MapViewModel();
    _nearbyStoppagesFuture = _getNearbyStoppages();

    _nameController.text = widget.location.name;
    _aliasController.text = widget.location.alias;
    _stoppageCodeController.text = widget.location.stoppageCode;
    _districtController.text = widget.location.districtRegion;

    _towardsController.text = widget.location.towardsDirections;
    _descriptionController.text = widget.location.stoppageDescription ?? '';

    _suffix = widget.location.suffix;
    _districtCode = widget.location.districtCode;
    _stateCode = widget.location.stateCode ?? '';
    _selectedCategory = widget.location.stoppageCategory;
    _selectedWheelchairAccess = widget.location.wheelchairAccessible;

    _saveOriginalValues();

    _nameController.addListener(_updateStoppageDescription);
  }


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
    // final stoppageId = _random4Digits(_suffix);
    _stoppageId = widget.location.newCode;

    // Update the controller
    _descriptionController.text = description;
  }


  // int _random4Digits(String suffix) {
  //   int base = 1000 + (9999 - 1000) * (DateTime.now().millisecondsSinceEpoch % 1000) ~/ 1000;
  //
  //   if (suffix.toUpperCase() == 'A') {
  //     if (base % 2 == 0) base += 1; // make odd
  //   } else if (suffix.toUpperCase() == 'B') {
  //     if (base % 2 != 0) base += 1; // make even
  //   }
  //
  //   // Ensure 4 digits
  //   if (base > 9999) base -= 2;
  //   return base;
  // }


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
  //         String sublocalityLevel1Name = '';
  //         String sublocalityLevel2Name = '';
  //         String stateName = '';
  //         String stateShortCode = '';
  //         String combinedSubLocality = '';
  //
  //
  //
  //
  //         // Extract components
  //         for (var comp in components) {
  //           final types = comp['types'] as List<dynamic>;
  //           final name = comp['long_name'] as String;
  //           final shortName = comp['short_name'] as String;
  //
  //           if (types.contains('administrative_area_level_3')) {
  //             districtNameFromGoogle = name;
  //           } else if (types.contains('sublocality_level_1')) {
  //             sublocalityName = name;
  //             sublocalityLevel1Name = name;
  //             geoMap['Sublocality 1'] = name;
  //           }else if (types.contains('sublocality_level_2')) {
  //             sublocalityLevel2Name = name;
  //             geoMap['Sublocality 2'] = name;
  //           } else if (types.contains('administrative_area_level_1')) {
  //             stateName = name;
  //             stateShortCode = shortName;
  //           }
  //         }
  //
  //         // Combine both sublocalities
  //         if (sublocalityLevel2Name.isNotEmpty && sublocalityLevel1Name.isNotEmpty) {
  //           combinedSubLocality = '$sublocalityLevel2Name, $sublocalityLevel1Name';
  //         } else if (sublocalityLevel2Name.isNotEmpty) {
  //           combinedSubLocality = sublocalityLevel2Name;
  //         } else if (sublocalityLevel1Name.isNotEmpty) {
  //           combinedSubLocality = sublocalityLevel1Name;
  //         }
  //
  //         final upperSubLocality = combinedSubLocality.toUpperCase();
  //
  //         print('District: $districtNameFromGoogle');
  //         print('Sublocality: $combinedSubLocality');
  //         print('State: $stateName');
  //         print('GeoMap: $geoMap');
  //
  //         String codeToUse = '';
  //         bool showDropdown = false;
  //         List<District> districtList = [];
  //
  //         if (stateName.toLowerCase() == 'delhi') {
  //           // Fetch districts from database API
  //           districtList = await _apiService.getRequest<List<District>>(
  //             'get_districts.php',
  //             includeTokenInQuery: true,
  //             onSuccess: (data) {
  //               final result = <District>[];
  //               data.forEach((key, value) {
  //                 if (int.tryParse(key) != null) {
  //                   result.add(District.fromJson(value));
  //                 }
  //               });
  //               return result;
  //             },
  //           );
  //
  //           // Try to find matching district in database
  //           final matchedDistrict = districtList.firstWhere(
  //                 (d) => d.districtName.toLowerCase() ==
  //                 districtNameFromGoogle.toLowerCase(),
  //             orElse: () => District(districtId: -1, districtName: '', districtCode: ''),
  //           );
  //
  //           showDropdown = matchedDistrict.districtId == -1;
  //           codeToUse = matchedDistrict.districtCode.isNotEmpty
  //               ? matchedDistrict.districtCode
  //               : districtNameFromGoogle
  //               .split(' ')
  //               .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
  //               .join();
  //
  //           // Save selected district only if matched
  //           _selectedDistrict =
  //           matchedDistrict.districtId != -1 ? matchedDistrict : null;
  //         } else {
  //           // For other states, use state code and no dropdown
  //           codeToUse = stateShortCode.isNotEmpty ? stateShortCode.toUpperCase() : '';
  //           showDropdown = false;
  //         }
  //
  //         // Generate Stoppage ID
  //         final stoppageId = _random4Digits(_suffix);
  //
  //         // Update UI
  //         setState(() {
  //           _geoResults = geoMap;
  //           _districtList = districtList;
  //           _showDistrictDropdown = showDropdown;
  //           _districtCode = codeToUse;
  //           _stoppageId = stoppageId.toString();
  //           _stateCode = stateShortCode.toUpperCase();
  //           _subLocality = upperSubLocality;                 // ✅ Used for saveLocation
  //           _district = districtNameFromGoogle;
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
      // appBar: AppBar(
      //   backgroundColor: Color(0xFF00559D),
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: const Icon(
      //       Icons.arrow_back_ios, // iPhone-style back icon
      //       color: Colors.white,
      //     ),
      //     onPressed: () => Navigator.of(context).pop(),
      //   ),
      //   title: const Text(
      //     "Save Location",
      //     style: TextStyle(
      //       color: Colors.white,
      //       fontWeight: FontWeight.bold,
      //     ),
      //   ),
      //   // centerTitle: true, // optional: center the title like iOS
      // ),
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

                    return
                      DropdownButton<LocationModel>(
                        isExpanded: true,
                        value: _selectedParentStoppage != null &&
                            nearbyStoppages.any((s) => s.id == _selectedParentStoppage!.id)
                            ? _selectedParentStoppage
                            : null, // fallback to null if prefilled item is not in nearbyStoppages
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
                            _selectedParentStoppage = value;
                            if (value != null) {
                              final nameWithoutSuffix = (value.name ?? '').split('|').first.trim();
                              _nameController.text = nameWithoutSuffix;
                              _suffix = 'B';
                            } else {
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
            _buildModernCard(
              icon: Icons.drive_file_rename_outline,
              iconColor: Colors.deepPurple,
              title: "Stoppage Name & Suffix",
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _nameController,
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
                          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z\s]')), // Only letters & spaces

                          TextInputFormatter.withFunction((oldValue, newValue) {
                            final newText = newValue.text;

                            final words = newText.split(' ');
                            for (var word in words) {
                              if (word.length > 3) { // check long words
                                // 1️⃣ Reject words without vowels (normal words have vowels)
                                if (!RegExp(r'[aeiouAEIOU]').hasMatch(word)) {
                                  return oldValue;
                                }

                                // 2️⃣ Reject repeated sequences like CXCXCX or ABABAB
                                // This regex looks for a repeating sequence of 2-4 letters
                                final repeatedPattern = RegExp(r'^(.{2,4})\1+$');
                                if (repeatedPattern.hasMatch(word)) {
                                  return oldValue;
                                }

                                // 3️⃣ Optional: reject words with too many consecutive same letters
                                if (RegExp(r'(.)\1{4,}').hasMatch(word)) {
                                  return oldValue;
                                }
                              }
                            }

                            return newValue; // accept valid input
                          }),
                        ],
                        onChanged: (value) {
                          // Convert input to uppercase
                          final upperText = value.toUpperCase();

                          if (_nameController.text != upperText) {
                            _nameController.value = TextEditingValue(
                              text: upperText,
                              selection: TextSelection.collapsed(offset: upperText.length),
                            );
                          }

                          // Instant validation
                          setState(() {
                            _stoppageNameError = upperText.trim().isEmpty
                                ? 'Stoppage name is required'
                                : null;

                            _updateStoppageDescription();
                          });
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
                _buildKeyValueRow(
                  "Stoppage Name + Suffix",
                  "${_nameController.text.trim()} | ${_suffix.trim()}",
                ),

                _showDistrictDropdown
                    ? DropdownButtonFormField<District>(
                  value: _selectedDistrict != null &&
                      _districtList.any((d) => d.districtId == _selectedDistrict!.districtId)
                      ? _selectedDistrict
                      : null, // fallback
                  items: [
                    const DropdownMenuItem<District>(
                      value: null,
                      child: Text("Select District"),
                    ),
                    ..._districtList.map((d) => DropdownMenuItem<District>(
                      value: d,
                      child: Text("${d.districtName} (${d.districtCode})"),
                    )).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedDistrict = value;
                      _districtCode = value?.districtCode ?? '';
                    });
                  },
                  decoration: InputDecoration(
                    labelText: "District Code",
                    border: OutlineInputBorder(),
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


                        inputFormatters: [
                          // Allow letters, numbers, and spaces
                          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9 ]')),

                          // Convert to uppercase
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            String newText = newValue.text.toUpperCase();

                            // Split into words to check for gibberish
                            final words = newText.split(' ');
                            for (var word in words) {
                              if (word.length > 3) { // check only long words
                                // Reject words without vowels (A, E, I, O, U)
                                if (!RegExp(r'[AEIOU]').hasMatch(word)) {
                                  return oldValue;
                                }

                                // Reject repeated sequences of 2-4 letters (CXCXCX, ABABAB)
                                if (RegExp(r'^(.{2,4})\1+$').hasMatch(word)) {
                                  return oldValue;
                                }

                                // Reject excessive consecutive letters (AAAAA)
                                if (RegExp(r'(.)\1{4,}').hasMatch(word)) {
                                  return oldValue;
                                }
                              }
                            }

                            return TextEditingValue(
                              text: newValue.text.toUpperCase(),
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
                                _infraValueController.clear();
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
                              autovalidateMode: AutovalidateMode.onUserInteraction, // 👈 auto-validate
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



                        ],
                      ),
                    )

                  ],
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(8)),

                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                DropdownButtonFormField<String>(
                  value: ['Yes', 'No'].contains(_selectedWheelchairAccess) ? _selectedWheelchairAccess : null,
                  hint: Text("Wheelchair Accessibility"),
                  decoration: InputDecoration(
                    labelText: "Wheelchair Accessibility",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(12), horizontal: SizeConfig.adaptiveWidth(12)),
                  ),
                  items: ['Yes', 'No'].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                  onChanged: (value) {
                    setState(() => _selectedWheelchairAccess = value!);
                  },
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                DropdownButtonFormField<String>(
                  value: ['Bus_Stop', 'Terminal', 'Depot'].contains(_selectedCategory) ? _selectedCategory : null,
                  hint: Text("Select Category"),
                  decoration: InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(12), horizontal: SizeConfig.adaptiveWidth(12)),
                  ),
                  items: ['Bus_Stop', 'Terminal', 'Depot'].map((val) {
                    return DropdownMenuItem<String>(
                      value: val,
                      child: Text(val),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                )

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

            SizedBox(height: SizeConfig.adaptiveHeight(20)),

          ],
        ),

      ),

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

                final double _computedRadius = _infraInput * 40.0;


                String finalSuffix = _suffix;
                String finalName = _nameController.text.trim();

                if (_selectedParentStoppage != null) {
                  finalSuffix = 'B';
                  finalName = "${(_selectedParentStoppage!.name).split('|').first.trim()} | $finalSuffix";
                }else {
                  finalName = "${_nameController.text.trim()} | $finalSuffix";
                }

                // String FinalstoppageName = "$finalName|$finalSuffix";

                final String? newCode = (_districtCode.isNotEmpty && _stoppageId.isNotEmpty)
                    ? "$_districtCode$_stoppageId"
                    : null;

                if (_images.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please add at least 1 image")),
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
