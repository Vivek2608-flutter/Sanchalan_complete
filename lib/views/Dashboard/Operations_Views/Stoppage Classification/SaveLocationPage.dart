import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
import '../../../../services/api_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/SaveLocationViewModel.dart';
import '../../../../widgets/stoppage_Planner_widgets/LocationImagePicker.dart';
import '../../../../widgets/stoppage_Planner_widgets/NearbyLandmarksWidget.dart';

class SaveLocationPage extends StatefulWidget {
  final LocationModel location;
  final bool isDatabaseLocation;
  final String shapeType; // 'Circle' or 'Polygon'
  final double? radius; // if circle
  final List<LatLng>? polygonPoints; // if polygon

  final List<LocationModel>? dbSearchResults;


  const SaveLocationPage({
    super.key,
    required this.location,
    required this.isDatabaseLocation,
    required this.shapeType,
    this.radius,
    this.polygonPoints,
    this.dbSearchResults,
  });





  @override
  State<SaveLocationPage> createState() => _SaveLocationPageState();
}

class _SaveLocationPageState extends State<SaveLocationPage> {

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _aliasController = TextEditingController();
  final TextEditingController _stoppageCodeController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();

  TextEditingController _searchController = TextEditingController();
  String _lastQuery = '';

  Timer? _debounce;


  Map<String, String> _geoResults = {};

///manual fields

  List<String> _selectedLandmarks = [];
  List<File> _images = [];


  final TextEditingController _towardsController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedInfraType = 'BQS';
  String _selectedWheelchairAccess = 'No';
  String _selectedCategory = 'Select Category';

  String _districtCode = '';
  String _stoppageId = '';
  String _suffix = 'A';
  LocationModel? _selectedParentStoppage;

  late final SaveLocationViewModel _viewModel;
  final ApiService _apiService = ApiService();


  Future<List<LocationModel>> _getNearbyStoppages() async {
    const double rangeInMeters = 200;
    List<LocationModel> nearby = [];

    for (var loc in widget.dbSearchResults ?? []) {
      double distance = _calculateDistance(
        widget.location.latitude,
        widget.location.longitude,
        loc.latitude,
        loc.longitude,
      );
      if (distance <= rangeInMeters) {
        nearby.add(loc);
      }
    }

    return nearby;
  }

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


  @override
  void initState() {
    super.initState();

    // _initViewModel();

    _aliasController.text = ''; // will set below after getting name
    _districtController.text = '';

    String _stateCode = '';


    if (widget.isDatabaseLocation) {
      _fetchGeocodingResults();
      // From DB
      _nameController.text = widget.location.name;
      _aliasController.text = widget.location.name;
      _stoppageCodeController.text = widget.location.stoppageCode;
      _districtController.text = widget.location.address;
    } else {
      // Google Location
      _fetchGeocodingResults();
    }

    ///manual fields
    // _descriptionController.text = "${_nameController.text} | ${_suffix}";
    _towardsController.text = ''; // Set manually if not found from API
    _nameController.addListener(_updateStoppageDescription);
    // _suffixController.addListener(_updateStoppageDescription);
  }

  void _updateStoppageDescription() {
    _descriptionController.text = "${_nameController.text} | $_suffix";
  }


  int _random4Digits() {
    return (1000 + (9999 - 1000) * (DateTime.now().millisecondsSinceEpoch % 1000) / 1000).toInt();
  }


  // void _initViewModel() async {
  //   final token = await getUserToken(); // fetch saved token
  //   _viewModel = SaveLocationViewModel(
  //     apiUrl: 'https://dtc.qtloads.com/camapi/webapi/testing-live-app/stoppage_planer.php',
  //     encryptionKey: 'dtcBusStopSecureKey2025abcd@#123',
  //     bearerToken: token,
  //   );
  //   setState(() {}); // update state so ViewModel is ready
  // }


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
          String localityName = '';
          String sublocalityName = '';
          String districtName = '';
          String districtCode = '';

          for (var comp in components) {
            final types = comp['types'] as List<dynamic>;
            final name = comp['long_name'] as String;

            if (types.contains('administrative_area_level_2')) {
              geoMap['Admin Level 2'] = name;
            } else if (types.contains('administrative_area_level_3')) {
              geoMap['Admin Level 3'] = name;
              districtName = name;

              // Extract district code from district name (e.g., "North West" → "NW")
              final parts = name.split(' ');
              districtCode = parts.map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').join();
              geoMap['District Code'] = districtCode;
            } else if (types.contains('sublocality_level_1')) {
              geoMap['Sublocality 1'] = name;
              sublocalityName = name;
            } else if (types.contains('sublocality_level_2')) {
              geoMap['Sublocality 2'] = name;
            } else if (types.contains('locality')) {
              geoMap['Locality'] = name;
              localityName = name;
            } else if (types.contains('administrative_area_level_1')) {
              geoMap['State'] = name;
            }
          }

          // Generate random 4-digit Stoppage ID
          final stoppageId = _random4Digits();

          setState(() {
            _geoResults = geoMap;

            _districtCode = districtCode;
            _stoppageId = stoppageId.toString();

            // _nameController.text = sublocalityName;
            // _aliasController.text = sublocalityName;
            // _stoppageCodeController.text = "${sublocalityName.substring(0, 3).toUpperCase()}$stoppageId";
            // _districtController.text = districtName;
            if (!widget.isDatabaseLocation) {
              final sublocalityName = geoMap['Sublocality 1'] ?? '';
              _nameController.text = sublocalityName;
              _aliasController.text = sublocalityName;
              _stoppageCodeController.text = "${sublocalityName.substring(0, 3).toUpperCase()}$stoppageId";
              _districtController.text = districtName;
            }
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

            if (widget.isDatabaseLocation && widget.dbSearchResults != null)
              _buildModernCard(
                icon: Icons.account_tree_outlined,
                iconColor: Colors.teal,
                title: "Parent Stoppage",
                children: [
                  FutureBuilder<List<LocationModel>>(
                    future: _getNearbyStoppages(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }
                      final nearbyStoppages = snapshot.data ?? [];
                      if (nearbyStoppages.isEmpty) {
                        return const Text("No nearby stoppages found within 200 meters.");
                      }
                      return DropdownButton<LocationModel>(
                        isExpanded: true,
                        value: _selectedParentStoppage,
                        hint: const Text("Choose Parent Stoppage"),
                        items: nearbyStoppages.map((stoppage) {
                          return DropdownMenuItem<LocationModel>(
                            value: stoppage,
                            child: Text(stoppage.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedParentStoppage = value;
                          });
                        },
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: SizeConfig.adaptiveHeight(12),
                              horizontal: SizeConfig.adaptiveWidth(12)),
                        ),
                        onChanged: (_) => setState(_updateStoppageDescription),
                      ),
                    ),
                    SizedBox(width: SizeConfig.adaptiveWidth(12)),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: TextEditingController(text: _suffix)
                          ..selection = TextSelection.collapsed(offset: _suffix.length),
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
                _buildKeyValueRow("Stoppage Name + Suffix",
                    "${_nameController.text.trim()} | ${_suffix.trim()}"),
                _buildKeyValueRow("District Code", _districtCode),
                _buildKeyValueRow("Stoppage ID", _stoppageId),
                _buildKeyValueRow(
                    "New Code",
                    _districtCode.isNotEmpty && _stoppageId.isNotEmpty
                        ? "$_districtCode-$_stoppageId"
                        : ""),
              ],
            ),

            _buildModernCard(
              icon: Icons.info_outline_rounded,
              iconColor: Colors.orangeAccent,
              title: "Additional Information",
              children: [
                TextField(
                  controller: _towardsController,
                  decoration: InputDecoration(
                    labelText: "Towards Direction",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(
                        vertical: SizeConfig.adaptiveHeight(12),
                        horizontal: SizeConfig.adaptiveWidth(12)),
                  ),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                TextField(
                  controller: _descriptionController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "Stoppage Description",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding: EdgeInsets.symmetric(
                        vertical: SizeConfig.adaptiveHeight(12),
                        horizontal: SizeConfig.adaptiveWidth(12)),
                  ),
                ),
              ],
            ),

            _buildModernCard(
              icon: Icons.list_alt,
              iconColor: Colors.tealAccent[700]!,
              title: "Additional Settings",
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedInfraType,
                  decoration: InputDecoration(
                    labelText: "Infra Type",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(
                        vertical: SizeConfig.adaptiveHeight(12),
                        horizontal: SizeConfig.adaptiveWidth(12)),
                  ),
                  items: ['BQS', 'Plate']
                      .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedInfraType = value!;
                    });
                  },
                ),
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
                        horizontal: SizeConfig.adaptiveWidth(12)),
                  ),
                  items: ['Select Category', 'Bus Stop', 'Terminal', 'Depot']
                      .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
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
              title: "Nearby Landmarks",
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
                    _debounce = Timer(const Duration(milliseconds: 500), () async {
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
                        GestureDetector(
                          onTap: () => setState(() => _useGoogle = false),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6.0),
                            child: Icon(
                              Icons.storage,
                              color: !_useGoogle ? Colors.indigoAccent : Colors.grey,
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
                                  final base = "${_nameController.text} | ${_suffix}";
                                  _descriptionController.text =
                                      [base, ..._selectedLandmarks].join(", ");
                                  _landmarkSearchResults.remove(landmark);
                                });
                              }
                            },
                            backgroundColor: Colors.indigoAccent.shade100,
                            labelStyle: const TextStyle(color: Colors.white),
                          );
                        }).toList(),
                      )
                          : const SizedBox.shrink(),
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
              title: "Selected Landmarks",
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
                            final base = "${_nameController.text} | ${_suffix}";
                            _descriptionController.text =
                                [base, ..._selectedLandmarks].join(", ");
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
            // Center(
            //   child: ElevatedButton(
            //     onPressed: () {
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
            //     child: const Text("Save"),
            //   ),
            // )

            // ==========================
            // Autofilled Information Card
            // ==========================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.shade50, Colors.teal.shade100],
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
                      color: Colors.teal,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.autorenew, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Auto-filled Information",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "System generated data",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.cyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(12)),
            _buildModernCard(
              icon: Icons.info_outline,
              iconColor: primaryColor,
              title: "location Details",
              children: [
                _buildModernTextField(_nameController, "Location Name"),
                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                _buildModernTextField(_aliasController, "Alias", readOnly: true),
                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                _buildModernTextField(_stoppageCodeController, "Stoppage Code"),
              ],
            ),

            // ==========================
            // District / Region Card
            // ==========================
            _buildModernCard(
              icon: Icons.map,
              iconColor: accentColor,
              title: "District / Region",
              trailing: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _districtController.text = _geoResults['Admin Level 3'] ?? '';
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: EdgeInsets.symmetric(
                      vertical: SizeConfig.adaptiveHeight(10),
                      horizontal: SizeConfig.adaptiveWidth(16)),
                ),
                child: Text("Auto Detect", style: TextStyle(color: Colors.white)),
              ),
              children: [
                _buildModernTextField(_districtController, "District / Region", readOnly: true),
              ],
            ),

            // ==========================
            // API District Analysis Card
            // ==========================
            // _buildModernCard(
            //   icon: Icons.analytics_outlined,
            //   iconColor: secondaryColor,
            //   title: "API District Analysis",
            //   children: _geoResults.entries.map((entry) {
            //     return Padding(
            //       padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(2)),
            //       child: Text("${entry.key}: ${entry.value}",
            //           style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14))),
            //     );
            //   }).toList(),
            // ),

            _buildModernCard(
              icon: Icons.analytics_outlined,
              iconColor: secondaryColor,
              title: "API District Analysis",
              children: _geoResults.entries.map((entry) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.key,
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
                          entry.value,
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
              }).toList(),
            ),

            // ==========================
            // Geofencing Shape Card
            // ==========================
            // _buildModernCard(
            //   icon: Icons.crop_free,
            //   iconColor: Colors.purple,
            //   title: "Geofencing Shape",
            //   children: [
            //     Text(widget.shapeType,
            //         style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14))),
            //     if (widget.shapeType == 'Circle' && widget.radius != null)
            //       Text("Radius: ${widget.radius} m",
            //           style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14))),
            //     if (widget.shapeType == 'Polygon' &&
            //         widget.polygonPoints != null &&
            //         widget.polygonPoints!.isNotEmpty)
            //       Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           Text("Polygon Coordinates:",
            //               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14))),
            //           ...widget.polygonPoints!.asMap().entries.map((entry) {
            //             final index = entry.key + 1;
            //             final point = entry.value;
            //             return Text("$index: ${point.latitude}, ${point.longitude}",
            //                 style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)));
            //           }).toList(),
            //         ],
            //       ),
            _buildModernCard(
              icon: Icons.crop_free,
              iconColor: Colors.purple,
              title: "Geofencing Shape",
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        "Shape Type",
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
                        widget.shapeType.isNotEmpty ? widget.shapeType : 'None',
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
                if (widget.shapeType == 'Circle' && widget.radius != null)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            "Radius",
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
                            "${widget.radius} m",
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
                  ),
                if (widget.shapeType == 'Polygon' && widget.polygonPoints != null && widget.polygonPoints!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: SizeConfig.adaptiveHeight(4)),
                      Text("Polygon Coordinates:",
                          style: TextStyle(
                              fontSize: SizeConfig.adaptiveFontSize(14),
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700])),
                      ...widget.polygonPoints!.asMap().entries.map((entry) {
                        final index = entry.key + 1;
                        final point = entry.value;
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(2)),
                          child: Text(
                            "$index: ${point.latitude}, ${point.longitude}",
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: SizeConfig.adaptiveFontSize(14),
                              fontWeight: FontWeight.w500,
                              color: primaryColor,
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
              ],
            ),
            // ==========================
            // Location Details Card
            // ==========================
            // _buildModernCard(
            //   icon: Icons.location_on_outlined,
            //   iconColor: Colors.redAccent,
            //   title: "Location Details",
            //   children: [
            //     Text("Coordinates: ${widget.location.latitude}, ${widget.location.longitude}",
            //         style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14))),
            //     SizedBox(height: SizeConfig.adaptiveHeight(4)),
            //     Text("Shape Type: ${widget.shapeType.isNotEmpty ? widget.shapeType : 'None'}",
            //         style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14))),
            //   ],
            // ),
            _buildModernCard(
              icon: Icons.location_on_outlined,
              iconColor: Colors.redAccent,
              title: "Location Details",
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        "Latitude",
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
                        "${widget.location.latitude}",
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
                Padding(
                  padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          "Longitude",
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
                          "${widget.location.longitude}",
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
                ),
              ],
            ),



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


      bottomNavigationBar: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.all(16),
        child: Consumer<SaveLocationViewModel>(
          builder: (context, viewModel, child) {
            return GestureDetector(
              onTap: () async {
                if (_images.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please add at least 1 image")),
                  );
                  return;
                }

                // ✅ Use the provided viewModel from Consumer, NOT _viewModel
                await viewModel.saveLocation(
                  location: widget.location,
                  isDatabaseLocation: widget.isDatabaseLocation,
                  shapeType: widget.shapeType,
                  radius: widget.radius,
                  polygonPoints: widget.polygonPoints
                      ?.map((p) => {'latitude': p.latitude, 'longitude': p.longitude})
                      .toList(),
                  name: _nameController.text.trim(),
                  alias: _aliasController.text.trim(),
                  stoppageCode: _stoppageCodeController.text.trim(),
                  district: _districtController.text.trim(),
                  districtCode: _districtCode,
                  stoppageId: _stoppageId,
                  suffix: _suffix,
                  parentStoppage: _selectedParentStoppage,
                  towards: _towardsController.text.trim(),
                  stoppageDescription: _descriptionController.text.trim(),
                  infraType: _selectedInfraType,
                  wheelchairAccess: _selectedWheelchairAccess,
                  category: _selectedCategory,
                  selectedLandmarks: _selectedLandmarks,
                  StateCode: '', sublocalityName: '',
                  // images: _images,
                  // type: 'Stoppage',
                  // branch: 'BranchName',
                  // company: 'CompanyName',
                  // addedBy: 'UserName',
                );

                // ✅ Use the same viewModel for checking status
                if (viewModel.isSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Location Saved Successfully!")),
                  );
                  Navigator.of(context).pop(); // close the page
                } else if (viewModel.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: ${viewModel.errorMessage}")),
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
