// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;
//
// class LocationSearchBar extends StatefulWidget {
//   final Function(LatLng, String) onLocationSelected;
//
//   const LocationSearchBar({super.key, required this.onLocationSelected});
//
//   @override
//   State<LocationSearchBar> createState() => _LocationSearchBarState();
// }
//
// class _LocationSearchBarState extends State<LocationSearchBar> {
//   final TextEditingController _controller = TextEditingController();
//   List<dynamic> _predictions = [];
//   bool _isLoading = false;
//
//   Future<void> _searchPlaces(String input) async {
//     if (input.isEmpty) {
//       setState(() => _predictions = []);
//       return;
//     }
//
//     final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
//     if (key == null) {
//       print("Google API key is missing!");
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       final url = Uri.https(
//         'maps.googleapis.com',
//         '/maps/api/place/autocomplete/json',
//         {
//           'input': input,
//           'key': key,
//           'types': 'geocode', // restrict to addresses
//           'language': 'en',
//         },
//       );
//
//       final response = await http.get(url);
//       final data = json.decode(response.body);
//
//       if (data['status'] == 'OK') {
//         setState(() => _predictions = data['predictions']);
//       } else {
//         print('Places API error: ${data['status']} - ${data['error_message'] ?? ''}');
//         setState(() => _predictions = []);
//       }
//     } catch (e) {
//       print('HTTP request failed: $e');
//       setState(() => _predictions = []);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _selectPrediction(String placeId) async {
//     final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
//     if (key == null) return;
//
//     try {
//       final url = Uri.https(
//         'maps.googleapis.com',
//         '/maps/api/place/details/json',
//         {
//           'place_id': placeId,
//           'key': key,
//           'fields': 'geometry,formatted_address',
//         },
//       );
//
//       final response = await http.get(url);
//       final data = json.decode(response.body);
//
//       if (data['status'] == 'OK') {
//         final location = data['result']['geometry']['location'];
//         final latLng = LatLng(location['lat'], location['lng']);
//         final desc = data['result']['formatted_address'];
//
//         widget.onLocationSelected(latLng, desc);
//
//         _controller.clear();
//         setState(() => _predictions = []);
//       } else {
//         print('Place details error: ${data['status']}');
//       }
//     } catch (e) {
//       print('HTTP request failed: $e');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         TextField(
//           controller: _controller,
//           onChanged: _searchPlaces,
//           decoration: InputDecoration(
//             hintText: 'Search location...',
//             prefixIcon: const Icon(Icons.search),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             filled: true,
//             fillColor: Colors.white,
//             suffixIcon: _isLoading ? const Padding(
//               padding: EdgeInsets.all(12.0),
//               child: SizedBox(
//                 width: 16,
//                 height: 16,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//             ) : null,
//           ),
//         ),
//         if (_predictions.isNotEmpty)
//           Container(
//             color: Colors.white,
//             child: ListView.builder(
//               shrinkWrap: true,
//               itemCount: _predictions.length,
//               itemBuilder: (context, index) {
//                 final prediction = _predictions[index];
//                 return ListTile(
//                   title: Text(prediction['description']),
//                   onTap: () => _selectPrediction(prediction['place_id']),
//                 );
//               },
//             ),
//           ),
//       ],
//     );
//   }
// }
///working code
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:provider/provider.dart';
// import '../../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
// import '../../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
// import '../../Utils/size_config.dart';
//
// class LocationSearchBar extends StatefulWidget {
//   final Function(LatLng, String) onLocationSelected;
//
//   const LocationSearchBar({super.key, required this.onLocationSelected});
//
//   @override
//   State<LocationSearchBar> createState() => _LocationSearchBarState();
// }
//
// class _LocationSearchBarState extends State<LocationSearchBar> {
//   final TextEditingController _controller = TextEditingController();
//   List<dynamic> _predictions = [];
//   List<LocationModel> _dbResults = [];
//   bool _isLoading = false;
//
//   /// Public method to hide the suggestion list
//   void hideOverlay() {
//     setState(() {
//       _predictions = [];
//       _dbResults = [];
//     });
//   }
//
//   void _onTextChanged(String value) async {
//     final vm = context.read<MapViewModel>();
//
//     if (vm.searchMode == 'database') {
//       setState(() => _isLoading = true);
//       await vm.fetchStoppagesFromDB(value);
//       setState(() {
//         _dbResults = vm.dbSearchResults;
//         _isLoading = false;
//       });
//     } else {
//       await _searchPlaces(value);
//     }
//   }
//
//   Future<void> _searchPlaces(String input) async {
//     if (input.isEmpty) {
//       setState(() => _predictions = []);
//       return;
//     }
//
//     final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
//     if (key == null) return;
//
//     setState(() => _isLoading = true);
//
//     try {
//       final url = Uri.https(
//         'maps.googleapis.com',
//         '/maps/api/place/autocomplete/json',
//         {
//           'input': input,
//           'key': key,
//           'types': 'geocode',
//           'language': 'en',
//           'components': 'country:in', // restrict to India
//         },
//       );
//
//       final response = await http.get(url);
//       final data = json.decode(response.body);
//
//       if (data['status'] == 'OK') {
//         setState(() => _predictions = data['predictions']);
//       } else {
//         setState(() => _predictions = []);
//       }
//     } catch (e) {
//       setState(() => _predictions = []);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _selectPrediction(String placeId) async {
//     final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
//     if (key == null) return;
//
//     try {
//       final url = Uri.https(
//         'maps.googleapis.com',
//         '/maps/api/place/details/json',
//         {
//           'place_id': placeId,
//           'key': key,
//           'fields': 'geometry,formatted_address',
//         },
//       );
//
//       final response = await http.get(url);
//       final data = json.decode(response.body);
//
//       if (data['status'] == 'OK') {
//         final location = data['result']['geometry']['location'];
//         final latLng = LatLng(location['lat'], location['lng']);
//         final desc = data['result']['formatted_address'];
//         widget.onLocationSelected(latLng, desc);
//
//         _controller.clear();
//         setState(() => _predictions = []);
//       }
//     } catch (_) {}
//   }
//
//   void _toggleSearchMode() {
//     final vm = context.read<MapViewModel>();
//     vm.setSearchMode(vm.searchMode == 'google' ? 'database' : 'google');
//     setState(() {});
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final vm = context.watch<MapViewModel>();
//     IconData icon = vm.searchMode == 'google' ? Icons.map : Icons.storage;
//
//     return Column(
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child:
//               TextField(
//                 controller: _controller,
//                 onChanged: _onTextChanged,
//                 decoration: InputDecoration(
//                   hintText: 'Search location...',
//                   prefixIcon: const Icon(Icons.search),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(12)),
//                   ),
//                   filled: true,
//                   fillColor: Colors.white,
//                   // Internal toggle inside suffix
//                   suffixIcon: Padding(
//                     padding: EdgeInsets.only(right: SizeConfig.adaptiveWidth(8)),
//                     child: GestureDetector(
//                       onTap: _toggleSearchMode,
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 300),
//                         padding: EdgeInsets.symmetric(
//                           horizontal: SizeConfig.adaptiveWidth(12),
//                           vertical: SizeConfig.adaptiveHeight(6),
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.blueAccent.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(16)),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(
//                               vm.searchMode == 'google' ? Icons.map_rounded : Icons.storage,
//                               size: SizeConfig.adaptiveWidth(16),
//                               color: Colors.blueAccent,
//                             ),
//                             SizedBox(width: SizeConfig.adaptiveWidth(4)),
//                             Text(
//                               vm.searchMode == 'google' ? 'Google' : 'Database',
//                               style: TextStyle(
//                                 fontSize: SizeConfig.adaptiveFontSize(12),
//                                 color: Colors.blueAccent,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//
//
//             ),
//           ],
//         ),
//         if (vm.searchMode == 'google' && _predictions.isNotEmpty)
//           Container(
//             color: Colors.white,
//             child: ListView.builder(
//               shrinkWrap: true,
//               itemCount: _predictions.length,
//               itemBuilder: (context, index) {
//                 final prediction = _predictions[index];
//                 return ListTile(
//                   title: Text(prediction['description']),
//                   onTap: () => _selectPrediction(prediction['place_id']),
//                 );
//               },
//             ),
//           ),
//         if (vm.searchMode == 'database' && _dbResults.isNotEmpty)
//           Container(
//             color: Colors.white,
//             child: ListView.builder(
//               shrinkWrap: true,
//               itemCount: _dbResults.length,
//               itemBuilder: (context, index) {
//                 final loc = _dbResults[index];
//                 return ListTile(
//                   title: Text(loc.name),
//                   subtitle: Text(loc.address),
//                   onTap: () => widget.onLocationSelected(
//                       LatLng(loc.latitude, loc.longitude), loc.name),
//                 );
//               },
//             ),
//           ),
//       ],
//     );
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
import '../../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
import '../../Utils/size_config.dart';

class LocationSearchBar extends StatefulWidget {
  final Function(LatLng, String, int?) onLocationSelected;

  const LocationSearchBar({super.key, required this.onLocationSelected});

  @override
  State<LocationSearchBar> createState() => _LocationSearchBarState();
}

class _LocationSearchBarState extends State<LocationSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<dynamic> _predictions = [];
  List<LocationModel> _dbResults = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _limit = 10;
  String _lastSearchTerm = '';

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 300), () {
      FocusScope.of(context).requestFocus(_focusNode); // Autofocus
    });
  }

  void hideOverlay() {
    setState(() {
      _predictions = [];
      _dbResults = [];
      _hasMore = true;
      _currentPage = 1;
    });
  }

  // void _onTextChanged(String value) async {
  //   final vm = context.read<MapViewModel>();
  //
  //   if (value.isEmpty) {
  //     hideOverlay();
  //     return;
  //   }
  //
  //   _lastSearchTerm = value;
  //   _currentPage = 1;
  //   _hasMore = true;
  //
  //   if (vm.searchMode == 'database') {
  //     setState(() => _isLoading = true);
  //     await vm.fetchStoppagesFromDB(value, page: _currentPage, limit: _limit);
  //     setState(() {
  //       _dbResults = vm.dbSearchResults;
  //       _isLoading = false;
  //       _hasMore = vm.dbSearchResults.length >= _limit;
  //     });
  //   } else {
  //     await _searchPlaces(value);
  //   }
  // }

  void _onTextChanged(String value) async {
    final vm = context.read<MapViewModel>();

    if (value.isEmpty) {
      hideOverlay();
      return;
    }

    _lastSearchTerm = value;
    _currentPage = 1;
    _hasMore = true;

    if (vm.searchMode == 'database') {
      setState(() => _isLoading = true);

      // Don't pass page/limit — use loadMore: false to reset search
      await vm.fetchStoppagesFromDB(value);

      setState(() {
        _dbResults = vm.dbSearchResults;
        _isLoading = false;
        _hasMore = vm.hasMoreData;
      });
    } else {
      await _searchPlaces(value);
    }
  }


  Future<void> _searchPlaces(String input) async {
    final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
    if (key == null || input.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final url = Uri.https(
        'maps.googleapis.com',
        '/maps/api/place/autocomplete/json',
        {
          'input': input,
          'key': key,
          // 'types': 'geocode',
          'language': 'en',
          'components': 'country:in',
        },
      );

      final response = await http.get(url);
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        setState(() => _predictions = data['predictions']);
      } else {
        setState(() => _predictions = []);
      }
    } catch (_) {
      setState(() => _predictions = []);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectPrediction(String placeId) async {
    final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
    if (key == null) return;

    try {
      final url = Uri.https(
        'maps.googleapis.com',
        '/maps/api/place/details/json',
        {
          'place_id': placeId,
          'key': key,
          'fields': 'geometry,formatted_address',
        },
      );

      final response = await http.get(url);
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final location = data['result']['geometry']['location'];
        final latLng = LatLng(location['lat'], location['lng']);
        final desc = data['result']['formatted_address'];

        final vm = context.read<MapViewModel>();
        int? id;
        if (vm.searchMode == 'database') {
          final nearest = await vm.fetchNearestStoppageFromDB(
            latLng.latitude,
            latLng.longitude,
          );
          if (nearest != null) id = nearest.id;
        }
        widget.onLocationSelected(latLng, desc, id);

        _controller.clear();
        setState(() => _predictions = []);
      }
      hideOverlay();

    } catch (_) {}
  }

  void _toggleSearchMode() {
    final vm = context.read<MapViewModel>();
    vm.setSearchMode(vm.searchMode == 'google' ? 'database' : 'google');
    _controller.clear();
    hideOverlay();
    setState(() {});
  }

  // Future<void> _loadMoreDBResults() async {
  //   if (_isLoading || !_hasMore) return;
  //
  //   _isLoading = true;
  //   final vm = context.read<MapViewModel>();
  //   _currentPage++;
  //   await vm.fetchStoppagesFromDB(_lastSearchTerm, page: _currentPage, limit: _limit);
  //
  //   setState(() {
  //     _dbResults.addAll(vm.dbSearchResults);
  //     _isLoading = false;
  //     _hasMore = vm.dbSearchResults.length >= _limit;
  //   });
  // }

  Future<void> _loadMoreDBResults() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    final vm = context.read<MapViewModel>();
    await vm.fetchStoppagesFromDB(_lastSearchTerm);

    setState(() {
      _dbResults = vm.dbSearchResults;
      _isLoading = false;
      _hasMore = vm.hasMoreData;
    });
  }


  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapViewModel>();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: _onTextChanged,
                decoration: InputDecoration(
                  hintText: 'Search location...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(12)),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(right: SizeConfig.adaptiveWidth(8)),
                    child: GestureDetector(
                      onTap: _toggleSearchMode,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: EdgeInsets.symmetric(
                          horizontal: SizeConfig.adaptiveWidth(12),
                          vertical: SizeConfig.adaptiveHeight(6),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(16)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              vm.searchMode == 'google' ? Icons.map_rounded : Icons.storage,
                              size: SizeConfig.adaptiveWidth(16),
                              color: Colors.blueAccent,
                            ),
                            SizedBox(width: SizeConfig.adaptiveWidth(4)),
                            Text(
                              vm.searchMode == 'google' ? 'Google' : 'Database',
                              style: TextStyle(
                                fontSize: SizeConfig.adaptiveFontSize(12),
                                color: Colors.blueAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        /// Suggestions UI
        // if (vm.searchMode == 'google')
        //   _isLoading && _predictions.isEmpty
        //       ? const Padding(
        //     padding: EdgeInsets.all(10),
        //     child: CircularProgressIndicator(strokeWidth: 2),
        //   )
        //       : _predictions.isEmpty
        //       ? const Padding(
        //     padding: EdgeInsets.all(10),
        //     child: Text('No results found.'),
        //   )
        //       : Container(
        //     constraints: BoxConstraints(
        //       maxHeight: SizeConfig.adaptiveHeight(300),
        //     ),
        //     color: Colors.white,
        //     child: ListView.builder(
        //       shrinkWrap: true,
        //       itemCount: _predictions.length,
        //       itemBuilder: (context, index) {
        //         final prediction = _predictions[index];
        //         return ListTile(
        //           title: Text(prediction['description']),
        //           onTap: () => _selectPrediction(prediction['place_id']),
        //         );
        //       },
        //     ),
        //   ),
        //
        // if (vm.searchMode == 'database')
        //   _isLoading && _dbResults.isEmpty
        //       ? const Padding(
        //     padding: EdgeInsets.all(10),
        //     child: CircularProgressIndicator(strokeWidth: 2),
        //   )
        //       : _dbResults.isEmpty
        //       ? const Padding(
        //     padding: EdgeInsets.all(10),
        //     child: Text('No results found.'),
        //   )
        //       : Container(
        //     constraints: BoxConstraints(
        //       maxHeight: SizeConfig.adaptiveHeight(300),
        //     ),
        //     color: Colors.white,
        //     child: NotificationListener<ScrollNotification>(
        //       onNotification: (ScrollNotification scrollInfo) {
        //         if (scrollInfo.metrics.pixels ==
        //             scrollInfo.metrics.maxScrollExtent &&
        //             _hasMore) {
        //           _loadMoreDBResults();
        //         }
        //         return false;
        //       },
        //       child: ListView.builder(
        //         shrinkWrap: true,
        //         itemCount: _dbResults.length + (_hasMore ? 1 : 0),
        //         itemBuilder: (context, index) {
        //           if (index == _dbResults.length) {
        //             return const Center(
        //               child: Padding(
        //                 padding: EdgeInsets.all(10),
        //                 child: CircularProgressIndicator(strokeWidth: 2),
        //               ),
        //             );
        //           }
        //
        //           final loc = _dbResults[index];
        //           return ListTile(
        //             title: Text(loc.name),
        //             subtitle: Text(loc.stoppageCode.isNotEmpty
        //                 ? loc.stoppageCode
        //                 : 'No code'),
        //             onTap: () {
        //               widget.onLocationSelected(
        //                   LatLng(loc.latitude, loc.longitude), loc.name, loc.id);
        //               _controller.clear();
        //               hideOverlay();
        //             },
        //           );
        //         },
        //       ),
        //     ),
        //   ),

        Column(
          children: [
            // Google search results
            if (vm.searchMode == 'google')
              if (_isLoading && _predictions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (_predictions.isEmpty && _controller.text.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: Text('No results found.'),
                )
              else if (_predictions.isNotEmpty)
                  Container(
                    constraints: BoxConstraints(
                      maxHeight: SizeConfig.adaptiveHeight(300),
                    ),
                    color: Colors.white,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _predictions.length,
                      itemBuilder: (context, index) {
                        final prediction = _predictions[index];
                        return ListTile(
                          title: Text(prediction['description']),
                          onTap: () => _selectPrediction(prediction['place_id']),
                        );
                      },
                    ),
                  ),

            // Database search results
            if (vm.searchMode == 'database')
              if (_isLoading && _dbResults.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (_dbResults.isEmpty && _controller.text.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: Text('No results found.'),
                )
              else if (_dbResults.isNotEmpty)
                  Container(
                    constraints: BoxConstraints(
                      maxHeight: SizeConfig.adaptiveHeight(300),
                    ),
                    color: Colors.white,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (scrollInfo) {
                        if (scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent &&
                            _hasMore) {
                          _loadMoreDBResults();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _dbResults.length + (_hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _dbResults.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(10),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            );
                          }

                          final loc = _dbResults[index];
                          return ListTile(
                            title: Text(loc.name),
                            subtitle: Text(
                                loc.stoppageCode.isNotEmpty ? loc.stoppageCode : 'No code'),
                            onTap: () {
                              widget.onLocationSelected(
                                  LatLng(loc.latitude, loc.longitude), loc.name, loc.id);
                              _controller.clear();
                              hideOverlay();
                            },
                          );
                        },
                      ),
                    ),
                  ),
          ],
        )


      ],
    );
  }
}
