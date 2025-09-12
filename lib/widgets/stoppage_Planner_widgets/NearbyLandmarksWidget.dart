// import 'dart:convert';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:provider/provider.dart';
//
// import 'package:flutter_dotenv/flutter_dotenv.dart';
//
// import '../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
// import '../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
//
//  // Replace with your actual ViewModel
//
// class NearbyLandmarksWidget extends StatefulWidget {
//   final Function(List<String>) onLandmarkSelected;
//   final double latitude;
//   final double longitude;
//
//   const NearbyLandmarksWidget({
//     Key? key,
//     required this.onLandmarkSelected,
//     required this.latitude,
//     required this.longitude,
//   }) : super(key: key);
//
//   @override
//   State<NearbyLandmarksWidget> createState() => _NearbyLandmarksWidgetState();
// }
//
// class _NearbyLandmarksWidgetState extends State<NearbyLandmarksWidget> {
//   bool _useGoogle = true;
//   List<String> _selectedLandmarks = [];
//   List<String> _googleResults = [];
//   TextEditingController _searchController = TextEditingController();
//
//   /// ========== SEARCH ACTION ==========
//   void _onSearch() async {
//     final query = _searchController.text.trim();
//     if (query.isEmpty) return;
//
//     if (_useGoogle) {
//       await _fetchGoogleLandmarks(query);
//     } else {
//       await _fetchNearbyFromDB(query);
//     }
//   }
//
//   /// ========== GOOGLE PLACES SEARCH ==========
//   Future<void> _fetchGoogleLandmarks(String query) async {
//     final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
//     final url = Uri.parse(
//       'https://maps.googleapis.com/maps/api/place/textsearch/json'
//           '?query=${Uri.encodeComponent(query)}'
//           '&location=${widget.latitude},${widget.longitude}'
//           '&radius=1000'
//           '&key=$apiKey',
//     );
//
//     try {
//       final response = await http.get(url);
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final results = data['results'] as List;
//
//         setState(() {
//           _googleResults = results
//               .where((place) => place['name'] != null)
//               .map<String>((place) => place['name'] as String)
//               .toList();
//         });
//       } else {
//         print("Google API error: ${response.body}");
//         setState(() => _googleResults = []);
//       }
//     } catch (e) {
//       print("Error fetching Google landmarks: $e");
//       setState(() => _googleResults = []);
//     }
//   }
//
//   /// ========== DATABASE NEARBY STOPPAGE SEARCH ==========
//   Future<void> _fetchNearbyFromDB(String query) async {
//     final vm = context.read<MapViewModel>();
//     await vm.fetchStoppagesFromDB(query);
//
//     final all = vm.dbSearchResults;
//
//     // Filter by distance (1km radius) – optional
//     const double maxDistanceMeters = 1000;
//     List<LocationModel> nearby = all.where((loc) {
//       final dist = _calculateDistanceMeters(widget.latitude, widget.longitude, loc.latitude, loc.longitude);
//       return dist <= maxDistanceMeters;
//     }).toList();
//
//     vm.setFilteredNearby(nearby);
//   }
//
//   /// ========== DISTANCE CALCULATOR ==========
//   double _calculateDistanceMeters(double lat1, double lon1, double lat2, double lon2) {
//     const double R = 6371000; // Earth radius in meters
//     final dLat = _degToRad(lat2 - lat1);
//     final dLon = _degToRad(lon2 - lon1);
//     final a = (sin(dLat / 2) * sin(dLat / 2)) +
//         cos(_degToRad(lat1)) * cos(_degToRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
//     final c = 2 * atan2(sqrt(a), sqrt(1 - a));
//     return R * c;
//   }
//
//   double _degToRad(double degree) => degree * (3.141592653589793 / 180);
//
//   /// ========== SELECTION ==========
//   void _addLandmark(String name) {
//     if (!_selectedLandmarks.contains(name)) {
//       setState(() {
//         _selectedLandmarks.add(name);
//         widget.onLandmarkSelected(_selectedLandmarks);
//       });
//     }
//   }
//
//   void _removeLandmark(String name) {
//     setState(() {
//       _selectedLandmarks.remove(name);
//       widget.onLandmarkSelected(_selectedLandmarks);
//     });
//   }
//
//   /// ========== UI ==========
//   @override
//   Widget build(BuildContext context) {
//     final dbFilteredNearby = context.watch<MapViewModel>().filteredNearby;
//
//     return ExpansionTile(
//       title: const Text("Nearby Landmarks"),
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 12.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               /// TOGGLE
//               Row(
//                 children: [
//                   const Text("Source:"),
//                   const SizedBox(width: 8),
//                   ChoiceChip(
//                     label: const Text("Google"),
//                     selected: _useGoogle,
//                     onSelected: (_) => setState(() => _useGoogle = true),
//                   ),
//                   const SizedBox(width: 8),
//                   ChoiceChip(
//                     label: const Text("Database"),
//                     selected: !_useGoogle,
//                     onSelected: (_) => setState(() => _useGoogle = false),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//
//               // SEARCH
//               TextField(
//                 controller: _searchController,
//                 decoration: InputDecoration(
//                   labelText: "Search Landmarks",
//                   suffixIcon: IconButton(
//                     icon: const Icon(Icons.search),
//                     onPressed: _onSearch,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 10),
//
//               // Scrollable results
//               Container(
//                 height: 200, // Adjust height as needed
//                 child: ListView(
//                   children: (_useGoogle
//                       ? _googleResults
//                       : dbFilteredNearby.map((e) => e.name))
//                       .map(
//                         (landmark) => ListTile(
//                       title: Text(landmark),
//                       trailing: const Icon(Icons.add_circle_outline),
//                       onTap: () {
//                         _addLandmark(landmark);
//
//                         // Remove focus from search field
//                         FocusScope.of(context).unfocus();
//                       },
//                     ),
//                   )
//                       .toList(),
//                 ),
//               ),
//
//               // SELECTED
//               if (_selectedLandmarks.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 const Text("Selected:", style: TextStyle(fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 6),
//                 Wrap(
//                   spacing: 8,
//                   children: _selectedLandmarks.map((landmark) {
//                     return Chip(
//                       label: Text(landmark),
//                       deleteIcon: const Icon(Icons.close),
//                       onDeleted: () => _removeLandmark(landmark),
//                     );
//                   }).toList(),
//                 ),
//               ],
//               const SizedBox(height: 10),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }


import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';

// Replace with your ViewModel

class NearbyLandmarksWidget extends StatefulWidget {
  final Function(List<String>) onLandmarkSelected;
  final double latitude;
  final double longitude;

  const NearbyLandmarksWidget({
    Key? key,
    required this.onLandmarkSelected,
    required this.latitude,
    required this.longitude,
  }) : super(key: key);

  @override
  State<NearbyLandmarksWidget> createState() => _NearbyLandmarksWidgetState();
}

class _NearbyLandmarksWidgetState extends State<NearbyLandmarksWidget> {
  bool _useGoogle = true;
  List<String> _selectedLandmarks = [];
  List<String> _googleResults = [];
  TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    // Listen for changes to search field
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();

    // Hide results if cleared
    if (query.isEmpty) {
      setState(() {
        _googleResults = [];
      });
      return;
    }

    // Debounce
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _onSearch();
    });
  }

  /// Trigger search
  void _onSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    if (_useGoogle) {
      await _fetchGoogleLandmarks(query);
    } else {
      await _fetchNearbyFromDB(query);
    }
  }

  /// Google Places API search
  Future<void> _fetchGoogleLandmarks(String query) async {
    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/textsearch/json'
          '?query=${Uri.encodeComponent(query)}'
          '&location=${widget.latitude},${widget.longitude}'
          '&radius=1000'
          '&key=$apiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List;

        setState(() {
          _googleResults = results
              .where((place) => place['name'] != null)
              .map<String>((place) => place['name'] as String)
              .toList();
        });
      } else {
        setState(() => _googleResults = []);
      }
    } catch (e) {
      setState(() => _googleResults = []);
    }
  }

  /// Fetch nearby DB stoppages
  Future<void> _fetchNearbyFromDB(String query) async {
    final vm = context.read<MapViewModel>();
    await vm.fetchStoppagesFromDB(query);

    final all = vm.dbSearchResults;
    const double maxDistance = 200; // meters
    final nearby = all.where((loc) {
      final dist = _calculateDistanceMeters(
          widget.latitude, widget.longitude, loc.latitude, loc.longitude);
      return dist <= maxDistance;
    }).toList();

    vm.setFilteredNearby(nearby);
  }

  double _degToRad(double degree) => degree * (pi / 180);

  double _calculateDistanceMeters(
      double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371000;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) * cos(_degToRad(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  void _addLandmark(String name) {
    if (!_selectedLandmarks.contains(name)) {
      setState(() {
        _selectedLandmarks.add(name);
        widget.onLandmarkSelected(_selectedLandmarks);
        FocusScope.of(context).unfocus();
      });
    }
  }

  void _removeLandmark(String name) {
    setState(() {
      _selectedLandmarks.remove(name);
      widget.onLandmarkSelected(_selectedLandmarks);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dbFilteredNearby = context.watch<MapViewModel>().filteredNearby;

    return ExpansionTile(
      title: const Text("Nearby Landmarks"),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Toggle source
              Row(
                children: [
                  const Text("Source:"),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text("Google"),
                    selected: _useGoogle,
                    onSelected: (_) => setState(() => _useGoogle = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text("Database"),
                    selected: !_useGoogle,
                    onSelected: (_) => setState(() => _useGoogle = false),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Search Field
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: "Search Landmarks",
                ),
              ),
              const SizedBox(height: 10),

              // Scrollable results
              if ((_useGoogle && _googleResults.isNotEmpty) ||
                  (!_useGoogle &&
                      _searchController.text.isNotEmpty &&
                      dbFilteredNearby.isNotEmpty))
                Container(
                  height: 200,
                  child: ListView(
                    children: (_useGoogle
                        ? _googleResults
                        : dbFilteredNearby.map((e) => e.name))
                        .map(
                          (landmark) => ListTile(
                        title: Text(landmark),
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () => _addLandmark(landmark),
                      ),
                    )
                        .toList(),
                  ),
                ),

              // Selected landmarks
              if (_selectedLandmarks.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text("Selected:", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: _selectedLandmarks.map((landmark) {
                    return Chip(
                      label: Text(landmark),
                      deleteIcon: const Icon(Icons.close),
                      onDeleted: () => _removeLandmark(landmark),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
