import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';
import 'dart:convert';
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
import '../../../../services/api_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/SaveLocationViewModel.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
import '../../../../utils/size_config.dart';
import '../../../../widgets/stoppage_Planner_widgets/LocationImagePicker.dart'; // Make sure SizeConfig is properly imported

class UpdateStoppageNew extends StatefulWidget {
  final LocationModel location;

  const UpdateStoppageNew({Key? key, required this.location}) : super(key: key);

  @override
  State<UpdateStoppageNew> createState() => _UpdateStoppageNewState();
}

class _UpdateStoppageNewState extends State<UpdateStoppageNew> {
  final ApiService _apiService = ApiService();
  late TextEditingController _nameController;
  late TextEditingController _suffixController;
  late TextEditingController _codeController;
  late TextEditingController _bqsController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _radiusController;
  late TextEditingController _districtRegionController;
  late TextEditingController _stateCodeController;
  late TextEditingController _districtCodeController;
  late TextEditingController _descriptionController;
  late TextEditingController _towardsController;
  late TextEditingController _landmarksController;

  final TextEditingController _searchController = TextEditingController();
  List<String> _landmarkSearchResults = [];
  List<String> _selectedLandmarks = [];
  late List<File> _images; // for newly picked images
  List<String> _existingImages = [];

  Timer? _debounce;
  bool _isSaving = false;


  final List<String> _categoryOptions = ['Bus_Stop', 'Terminal', 'Depot'];
  final List<String> _wheelchairOptions = ['Yes','No'];
  final List<String> _infratypeOptions = ['BQS','Plate'];

  List<District> _districtList = [];
  District? _selectedDistrict;


  // List<String> _landmarkSuggestions = [];



  String _category = '';
  String _wheelchair = '';
  String _surveyStatus = '';
  String _approvalStatus = '';
  String _infratype = '';
  bool _isCircle = true;

  String? _nameError;
  String? _towardsError;



  void _updateStoppageDescription() {
    final name = _nameController.text.trim();
    final suffix = _suffixController.text.trim();
    final towards = _towardsController.text.trim();
    final nearby = _selectedLandmarks.join(', ');

    final description = "$name | $suffix | $towards | $nearby";
    _descriptionController.text = description;
  }


  @override
  void initState() {
    super.initState();
    final loc = widget.location;

    _nameController = TextEditingController(text: loc.name.split('|').first.trim());
    _suffixController = TextEditingController(text: loc.suffix);
    _codeController = TextEditingController(text: loc.stoppageCode);
    _bqsController = TextEditingController(text: loc.noOfBqs.toString());
    _latitudeController = TextEditingController(text: loc.latitude.toString());
    _longitudeController = TextEditingController(text: loc.longitude.toString());
    _radiusController = TextEditingController(text: loc.radius.toString());
    _districtRegionController = TextEditingController(text: loc.districtRegion);
    _stateCodeController = TextEditingController(text: loc.stateCode ?? '');
    _districtCodeController = TextEditingController(text: loc.districtCode);
    _descriptionController = TextEditingController(text: loc.stoppageDescription ?? '');
    _towardsController = TextEditingController(text: loc.towardsDirections);
    _landmarksController = TextEditingController(text: loc.nearbyLandmarksList.join(', '));

    _category = _categoryOptions.contains(loc.stoppageCategory) && loc.stoppageCategory.isNotEmpty
        ? loc.stoppageCategory
        : _categoryOptions.first;

    _wheelchair = _wheelchairOptions.contains(loc.wheelchairAccessible) && loc.wheelchairAccessible.isNotEmpty
        ? loc.wheelchairAccessible
        : _wheelchairOptions.first;

    _infratype = _infratypeOptions.contains(loc.bqsType) && loc.bqsType.isNotEmpty
        ? loc.bqsType
        : _infratypeOptions.first;

    _surveyStatus = loc.SurveyStatus;
    _approvalStatus = loc.ApprovedStatus;

    // Fetch district list
    _fetchDistricts(loc.districtCode);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mapVM = context.read<MapViewModel>();
      mapVM.updateMarkerPosition(LatLng(loc.latitude, loc.longitude));
      mapVM.setRadius(loc.radius);
      if (_isCircle) mapVM.showCircle();
      else mapVM.showPolygon();

      mapVM.addListener(() {
        if (mapVM.selectedPosition != null) {
          _latitudeController.text = mapVM.selectedPosition!.latitude.toString();
          _longitudeController.text = mapVM.selectedPosition!.longitude.toString();
        }

        // _fetchLandmarkSuggestions(
        //   mapVM.selectedPosition!.latitude,
        //   mapVM.selectedPosition!.longitude,
        // );
      });
    });


    // Parse existing images
    final rawImages = widget.location.images;
    _existingImages = [];
    if (rawImages != null && rawImages.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawImages);
        if (decoded is List) {
          _existingImages = decoded.map((e) => e.toString()).toList();
        } else {
          _existingImages = [decoded.toString()];
        }
      } catch (e) {
        _existingImages = [rawImages];
      }
    }






    // initialize picked images list as empty
    _images = [];
  }

  // Add this function here
  String formatTimestamp(String imageUrl) {
    try {
      final uriParts = imageUrl.split('/').last.split('_');
      if (uriParts.length >= 2) {
        final dateStr = uriParts[0];
        final timeStr = uriParts[1];
        final formattedDate =
            "${dateStr.substring(0, 4)}-${dateStr.substring(4, 6)}-${dateStr.substring(6, 8)}";
        final formattedTime =
            "${timeStr.substring(0, 2)}:${timeStr.substring(2, 4)}:${timeStr.substring(4, 6)}";
        return "$formattedDate $formattedTime";
      }
      return "N/A";
    } catch (e) {
      return "N/A";
    }
  }


  @override
  void dispose() {
    _nameController.dispose();
    _suffixController.dispose();
    _codeController.dispose();
    _bqsController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    _districtRegionController.dispose();
    _stateCodeController.dispose();
    _districtCodeController.dispose();
    _descriptionController.dispose();
    _towardsController.dispose();
    _landmarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchDistricts(String? selectedCode) async {
    try {
      final districtList = await _apiService.getRequest<List<District>>(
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

      setState(() {
        _districtList = districtList;
        _selectedDistrict = _districtList.firstWhere(
              (d) => d.districtCode
                  == selectedCode,
          orElse: () => _districtList.first,
        );
      });

      if (_selectedDistrict != null) {
        _districtCodeController.text = _selectedDistrict!.districtCode
        ;
      }
    } catch (e) {
      debugPrint('Error fetching districts: $e');
    }
  }

  Future<List<String>> _searchGooglePlaces(String query) async {
    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    final mapVM = context.read<MapViewModel>();
    final lat = mapVM.selectedPosition?.latitude ?? widget.location.latitude;
    final lng = mapVM.selectedPosition?.longitude ?? widget.location.longitude;
    final radius = 1000;

    final url =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
        '?location=$lat,$lng'
        '&radius=$radius'
        '&keyword=${Uri.encodeComponent(query)}'
        '&type=point_of_interest'
        '&region=IN'
        '&key=$apiKey';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List<dynamic>;
        return results.map((place) => place['name'].toString()).toList();
      }
    } catch (e) {
      debugPrint('Error fetching Google Places: $e');
    }
    return [];
  }





  void _saveStoppage() async {
    setState(() {
      _isSaving = true;
    });
    final mapVM = context.read<MapViewModel>();
    final saveVM = context.read<SaveLocationViewModel>();

    final List<Map<String, double>> polygonPoints = [
      {
        'lat': double.parse(widget.location.latitude.toStringAsFixed(6)),
        'lng': double.parse(widget.location.longitude.toStringAsFixed(6)),
      }
    ];

    // Only send selected landmarks if user has added new ones
    final List<String>? landmarksToSend =
    _selectedLandmarks.isNotEmpty ? _selectedLandmarks : null;

    // Decide which images to send
    List<File>? imagesToSend;
    if (_images.isNotEmpty) {
      imagesToSend = _images; // user picked new images
    } else {
      imagesToSend = null; // do not overwrite existing images
    }






    await saveVM.updateLocation(
      location: widget.location,
      stoppageId: widget.location.id,
      name: "${_nameController.text.trim()} | ${_suffixController.text.trim()}",
      alias: _nameController.text.trim(),
      stoppageCode: _codeController.text.trim(),
      district: _districtRegionController.text.trim(),
      districtCode: _districtCodeController.text.trim(),
      stateCode: _stateCodeController.text.trim(),
      suffix: _suffixController.text.trim(),
      towards: _towardsController.text.trim(),
      stoppageDescription: _descriptionController.text.trim(),
      infraType: _infratype,
      wheelchairAccess: _wheelchair,
      category: _category,
      selectedLandmarks: landmarksToSend,
      radius: double.tryParse(_radiusController.text) ?? widget.location.radius,
      polygonPoints: polygonPoints,
      noOfBqs: _infratype == 'BQS' ? int.tryParse(_bqsController.text) : null,
      latitude: double.tryParse(_latitudeController.text) ?? widget.location.latitude,
      longitude: double.tryParse(_longitudeController.text) ?? widget.location.longitude,
      images: imagesToSend, // attach files if needed
    );


    setState(() {
      _isSaving = false;
    });
    // Show feedback
    if (saveVM.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stoppage updated successfully')),
      );
      Navigator.pop(context, true); // return true to refresh previous screen
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(saveVM.errorMessage ?? 'Update failed')),
      );
    }
  }




  Widget _buildModernCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    List<Widget>? children,
    Widget? trailing,
  }) {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
      child: Padding(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: SizeConfig.adaptiveWidth(28)),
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

  Widget _buildTextField(String label, TextEditingController controller, {TextInputType? keyboardType,void Function(String)? onChanged,}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8)),
        ),
        contentPadding: EdgeInsets.symmetric(
            horizontal: SizeConfig.adaptiveWidth(12),
            vertical: SizeConfig.adaptiveHeight(10)),
      ),
    );
  }

  // ---------------------------
// Nearby Landmarks Field (Google API only)
// ---------------------------
  Widget _buildLandmarksField() {
    final mapVM = context.read<MapViewModel>();

    return _buildModernCard(
      icon: Icons.place_outlined,
      iconColor: Colors.indigoAccent,
      title: "Nearby Landmarks (Optional)",
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Field
            TextField(
              controller: _searchController,
              onChanged: (query) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () async {
                  final trimmedQuery = query.trim();
                  if (trimmedQuery.isEmpty) {
                    setState(() => _landmarkSearchResults = []);
                    return;
                  }

                  // Google API search only
                  List<String> results = await _searchGooglePlaces(trimmedQuery);

                  final filteredResults = results
                      .where((r) => r.toLowerCase().contains(trimmedQuery.toLowerCase()) &&
                      !_selectedLandmarks.contains(r))
                      .toList();

                  if (mounted) setState(() => _landmarkSearchResults = filteredResults);
                });
              },
              decoration: InputDecoration(
                labelText: "Search Landmarks",
                prefixIcon: const Icon(Icons.search),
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

            // Display search results as chips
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
                          // _updateStoppageDescription();
                          _landmarkSearchResults.remove(landmark);
                          _updateStoppageDescription();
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

            const SizedBox(height: 12),

            // Selected Landmarks
            _buildModernCard(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              title: "Selected Landmarks (Optional)",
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
          ],
        ),
      ],
    );
  }


  LatLng _restrictToRadius(LatLng center, LatLng point, double radiusMeters) {
    // Haversine formula
    double toRad(double degree) => degree * pi / 180;

    double lat1 = toRad(center.latitude);
    double lon1 = toRad(center.longitude);
    double lat2 = toRad(point.latitude);
    double lon2 = toRad(point.longitude);

    double dLat = lat2 - lat1;
    double dLon = lon2 - lon1;

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    double c = 2 * asin(sqrt(a));
    double earthRadius = 6371000; // meters
    double distance = earthRadius * c;

    if (distance <= radiusMeters) return point;

    // Move to nearest point on circle boundary
    double ratio = radiusMeters / distance;
    double newLat = center.latitude + (point.latitude - center.latitude) * ratio;
    double newLng = center.longitude + (point.longitude - center.longitude) * ratio;
    return LatLng(newLat, newLng);
  }

  String? _validateName(String value) {
    final words = value.split(' ');

    for (var word in words) {
      if (word.length > 3) {
        if (!RegExp(r'[aeiouAEIOU]').hasMatch(word)) {
          return "Each word must have at least one vowel";
        }
        if (RegExp(r'^(.{2,4})\1+$').hasMatch(word)) {
          return "Repeated sequences are not allowed";
        }
        if (RegExp(r'(.)\1{4,}').hasMatch(word)) {
          return "Too many repeated characters in a word";
        }
      }
    }

    return null; // no error
  }

  String? _validateTowards(String value) {
    final words = value.split(' ');

    for (var word in words) {
      if (word.length > 3) {
        if (!RegExp(r'[aeiouAEIOU]').hasMatch(word)) {
          return "Each word must contain at least one vowel";
        }
        if (RegExp(r'^(.{2,4})\1+$').hasMatch(word)) {
          return "Repeated sequences are not allowed";
        }
        if (RegExp(r'(.)\1{4,}').hasMatch(word)) {
          return "Too many repeated characters in a word";
        }
      }
    }

    return null; // no error
  }



  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    final mapVM = context.watch<MapViewModel>();
    final LatLng currentPos = mapVM.selectedPosition ??
        LatLng(widget.location.latitude, widget.location.longitude);

    return Scaffold(
      appBar: CommonAppBar(
        title: "Update Stoppage",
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
      //     "Update Stoppage",
      //     style: TextStyle(
      //       color: Colors.white,
      //       fontWeight: FontWeight.bold,
      //     ),
      //   ),
      //   // centerTitle: true, // optional: center the title like iOS
      // ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
        child: Column(
          children: [
            _buildModernCard(
              icon: Icons.info_outline,
              iconColor: Colors.blue,
              title: 'Basic Information',
              children: [
                // _buildTextField('Stoppage Name', _nameController, onChanged: (_) => _updateStoppageDescription(),),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Stoppage Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8)),
                    ),
                    errorText: _nameError, // shows error in real-time
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.adaptiveWidth(12),
                      vertical: SizeConfig.adaptiveHeight(10),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _nameError = _validateName(value);
                    });
                  },
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(150),
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\s]')),
                  ],
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                _buildTextField('Suffix', _suffixController,onChanged: (_) => _updateStoppageDescription(),),
                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                _buildTextField('Stoppage Code', _codeController),
                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                // Infra Type Dropdown
                DropdownButtonFormField<String>(
                  value: _infratypeOptions.contains(_infratype)
                      ? _infratype
                      : _infratypeOptions.first,
                  items: _infratypeOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null && _infratypeOptions.contains(val)) {
                      setState(() => _infratype = val);
                    }
                  },
                  decoration: const InputDecoration(labelText: 'Infra Type'),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(8)),
                if (_infratype == 'BQS')
                  _buildTextField('No of BQS', _bqsController,
                      keyboardType: TextInputType.number),
              ],
            ),
            _buildModernCard(
              icon: Icons.location_on,
              iconColor: Colors.red,
              title: 'Location Details',
              children: [
                Row(
                  children: [
                    Expanded(child: _buildTextField(
                        'Latitude', _latitudeController,
                        keyboardType: TextInputType.number)),
                    SizedBox(width: SizeConfig.adaptiveWidth(10)),
                    Expanded(child: _buildTextField(
                        'Longitude', _longitudeController,
                        keyboardType: TextInputType.number)),
                  ],
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                // _buildTextField('Radius (meters)', _radiusController, keyboardType: TextInputType.number),
                _buildTextField(
                  'Radius (meters)',
                  _radiusController,
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final newRadius = double.tryParse(value) ??
                        widget.location.radius;

                    if (mapVM.selectedPosition != null) {
                      final restrictedPos = _restrictToRadius(
                        LatLng(widget.location.latitude,
                            widget.location.longitude),
                        mapVM.selectedPosition!,
                        newRadius,
                      );

                      mapVM.updateMarkerPosition(restrictedPos);

                      if (_isCircle) {
                        mapVM.updateCircleRadius(
                            newRadius); // implement this in mapVM
                      }

                      if (!mounted) return;
                      _latitudeController.text =
                          restrictedPos.latitude.toStringAsFixed(6);
                      _longitudeController.text =
                          restrictedPos.longitude.toStringAsFixed(6);

                      setState(() {});
                    }
                  },
                ),


                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                SizedBox(
                    height: SizeConfig.adaptiveHeight(250),
                    child:
                    // GoogleMap(
                    //   initialCameraPosition: CameraPosition(target: currentPos, zoom: 16),
                    //   markers: mapVM.markers,
                    //   polygons: mapVM.polygons,
                    //   circles: mapVM.circles,
                    //   onMapCreated: mapVM.onMapCreated,
                    //   onTap: (pos) {
                    //     mapVM.updateMarkerPosition(pos);
                    //     if (_isCircle) mapVM.showCircle();
                    //   },
                    // ),

                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                          target: currentPos, zoom: 16),
                      markers: {
                        Marker(
                          markerId: const MarkerId('stoppage_marker'),
                          position: mapVM.selectedPosition ?? currentPos,
                          draggable: true,
                          onDragEnd: (newPos) {
                            final restrictedPos = _restrictToRadius(
                              LatLng(widget.location.latitude,
                                  widget.location.longitude),
                              newPos,
                              double.tryParse(_radiusController.text) ??
                                  widget.location.radius,
                            );

                            // Update marker position in mapVM
                            mapVM.updateMarkerPosition(restrictedPos);

                            // Only update controllers if the widget is still mounted
                            if (!mounted) return;

                            _latitudeController.text =
                                restrictedPos.latitude.toStringAsFixed(6);
                            _longitudeController.text =
                                restrictedPos.longitude.toStringAsFixed(6);

                            // Rebuild UI
                            setState(() {});
                          },
                        ),
                      },
                      polygons: mapVM.polygons,
                      circles: mapVM.circles,
                      onMapCreated: mapVM.onMapCreated,
                      onTap: (pos) {
                        final restrictedPos = _restrictToRadius(
                          LatLng(widget.location.latitude,
                              widget.location.longitude),
                          pos,
                          double.tryParse(_radiusController.text) ??
                              widget.location.radius,
                        );

                        // Update marker position in mapVM
                        mapVM.updateMarkerPosition(restrictedPos);

                        if (_isCircle) mapVM.showCircle();

                        // Only update controllers if the widget is still mounted
                        if (!mounted) return;

                        _latitudeController.text =
                            restrictedPos.latitude.toStringAsFixed(6);
                        _longitudeController.text =
                            restrictedPos.longitude.toStringAsFixed(6);

                        // Rebuild UI
                        setState(() {});
                      },
                    )


                ),

              ],
            ),
            _buildModernCard(
              icon: Icons.more_horiz,
              iconColor: Colors.green,
              title: 'Additional Information',
              children: [
                _buildTextField('District/Region', _districtRegionController),
                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                _buildTextField('State Code', _stateCodeController),
                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                // _buildTextField('District Code', _districtCodeController),
                DropdownButtonFormField<District>(
                  value: _selectedDistrict,
                  isExpanded: true,
                  items: _districtList.map((district) {
                    return DropdownMenuItem<District>(
                      value: district,
                      child: Text('${district.districtName} (${district
                          .districtCode})'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedDistrict = val;
                      _districtCodeController.text = val?.districtCode ?? '';
                    });
                  },
                  decoration: const InputDecoration(labelText: 'District Code'),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                _buildTextField('Stoppage Description', _descriptionController),
                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                // _buildTextField('Towards Directions', _towardsController, onChanged: (_) => _updateStoppageDescription(),),
                TextFormField(
                  controller: _towardsController,
                  decoration: InputDecoration(
                    labelText: 'Towards Directions',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8)),
                    ),
                    errorText: _towardsError, // real-time error display
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.adaptiveWidth(12),
                      vertical: SizeConfig.adaptiveHeight(10),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _towardsError = _validateTowards(value);
                    });
                  },
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(150),
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\s]')),
                  ],
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                DropdownButtonFormField<String>(
                  value: _categoryOptions.contains(_category)
                      ? _category
                      : _categoryOptions.first,
                  items: _categoryOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null &&
                        _categoryOptions.contains(val)) {
                      setState(() =>
                    _category = val);
                    }
                  },
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                DropdownButtonFormField<String>(
                  value: _wheelchairOptions.contains(_wheelchair)
                      ? _wheelchair
                      : _wheelchairOptions.first,
                  items: _wheelchairOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null &&
                        _wheelchairOptions.contains(val)) {
                      setState(() =>
                    _wheelchair = val);
                    }
                  },
                  decoration: const InputDecoration(
                      labelText: 'Wheelchair Accessibility'),
                ),
                // <-- Nearby Landmarks Field
              ],

            ),
            SizedBox(height: SizeConfig.adaptiveHeight(10)),
            _buildLandmarksField(),

            SizedBox(height: SizeConfig.adaptiveHeight(10)),
            _buildModernCard(
              icon: Icons.image_outlined,
              iconColor: Colors.pinkAccent,
              title: "Images",
              children: [
                SizedBox(
                  height: SizeConfig.adaptiveHeight(100),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _existingImages.length + _images.length,
                    separatorBuilder: (_, __) => SizedBox(width: SizeConfig.adaptiveWidth(8)),
                    itemBuilder: (context, index) {
                      final bool isExisting = index < _existingImages.length;
                      final String? imageUrl = isExisting ? _existingImages[index] : null;
                      final File? imageFile = !isExisting ? _images[index - _existingImages.length] : null;

                      final latitude = widget.location.latitude.toStringAsFixed(6);
                      final longitude = widget.location.longitude.toStringAsFixed(6);

                      String timestamp = "";
                      if (isExisting && imageUrl != null) {
                        final uriParts = imageUrl.split('/').last.split('_');
                        if (uriParts.length >= 2) {
                          final dateStr = uriParts[0];
                          final timeStr = uriParts[1];
                          timestamp =
                          "${dateStr.substring(0,4)}-${dateStr.substring(4,6)}-${dateStr.substring(6,8)} "
                              "${timeStr.substring(0,2)}:${timeStr.substring(2,4)}:${timeStr.substring(4,6)}";
                        }
                      }

                      return GestureDetector(
                        onTap: () {
                          _showImageDialog(
                            combinedImages: [
                              ..._existingImages,
                              ..._images.map((e) => e.path)
                            ],
                            initialIndex: index,
                          );
                        },
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                              child: isExisting
                                  ? Image.network(
                                imageUrl!,
                                width: SizeConfig.adaptiveWidth(120),
                                height: SizeConfig.adaptiveHeight(100),
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) =>
                                progress == null ? child : const Center(child: CircularProgressIndicator()),
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(color: Colors.grey, child: const Icon(Icons.broken_image, color: Colors.white)),
                              )
                                  : Image.file(
                                imageFile!,
                                width: SizeConfig.adaptiveWidth(120),
                                height: SizeConfig.adaptiveHeight(100),
                                fit: BoxFit.cover,
                              ),
                            ),

                            if (isExisting)
                              Positioned(
                                bottom: 4,
                                left: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Lat: $latitude, Long: $longitude",
                                          style: const TextStyle(color: Colors.white, fontSize: 10)),
                                      Text("Timestamp: $timestamp",
                                          style: const TextStyle(color: Colors.white, fontSize: 10)),
                                    ],
                                  ),
                                ),
                              ),

                            if (!isExisting)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _images.removeAt(index - _existingImages.length);
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.5),
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(2),
                                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                // Add new images
                LocationImagePicker(
                  onImagesUpdated: (images) {
                    setState(() {
                      // Only update _images with newly picked files
                      _images = images.map((e) => File(e.path)).toList();
                      // Do NOT overwrite _existingImages
                    });
                  },
                ),
              ],
            ),



          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
        child: SizedBox(
          width: double.infinity,
          height: SizeConfig.adaptiveHeight(50), // fixed height
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveStoppage,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00559D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                    SizeConfig.adaptiveWidth(12)),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            )
            :Text(
              'Update Stoppage',
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(16),
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showImageDialog({
    required List<String> combinedImages,
    int initialIndex = 0,
  }) {
    PageController pageController = PageController(initialPage: initialIndex);
    int currentIndex = initialIndex;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: Stack(
                children: [
                  PhotoViewGallery.builder(
                    pageController: pageController,
                    itemCount: combinedImages.length,
                    onPageChanged: (index) {
                      setState(() => currentIndex = index);
                    },
                    builder: (context, index) {
                      final bool isExisting = index < _existingImages.length;
                      final imageProvider = isExisting
                          ? NetworkImage(combinedImages[index])
                          : FileImage(File(combinedImages[index])) as ImageProvider;

                      return PhotoViewGalleryPageOptions(
                        imageProvider: imageProvider,
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.covered * 3.0,
                      );
                    },
                    loadingBuilder: (context, progress) => const Center(child: CircularProgressIndicator()),
                  ),

                  Positioned(
                    top: 40,
                    right: 20,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red, size: 28),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),

                  if (currentIndex < _existingImages.length)
                    Positioned(
                      bottom: 40,
                      left: 20,
                      right: 20,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Lat: ${widget.location.latitude.toStringAsFixed(6)}, Long: ${widget.location.longitude.toStringAsFixed(6)}",
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                            Text(
                              "Timestamp: ${formatTimestamp(_existingImages[currentIndex])}",
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),

                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

}
