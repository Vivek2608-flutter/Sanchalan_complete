// import 'dart:convert';
//
// import 'package:custom_info_window/custom_info_window.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../../../Utils/size_config.dart';
// import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
// import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
// import '../../../../widgets/stoppage_Planner_widgets/StreetViewScreen.dart';
// import '../../../../widgets/stoppage_Planner_widgets/location_search_bar.dart';
// import '../../../../widgets/stoppage_Planner_widgets/marker_info_bottom_sheet.dart';
// import 'SaveLocationPageNew.dart';
// // import 'SaveLocationPage.dart';
//
// typedef OnWidgetSizeChange = void Function(Size? size);
//
// class MeasureSize extends StatefulWidget {
//   final Widget child;
//   final OnWidgetSizeChange onChange;
//   const MeasureSize({super.key, required this.onChange, required this.child});
//
//   @override
//   _MeasureSizeState createState() => _MeasureSizeState();
// }
//
// class _MeasureSizeState extends State<MeasureSize> {
//   @override
//   Widget build(BuildContext context) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final contextBox = context.findRenderObject() as RenderBox?;
//       if (contextBox != null) widget.onChange(contextBox.size);
//     });
//     return widget.child;
//   }
// }
//
// class MapScreen extends StatefulWidget {
//   const MapScreen({super.key});
//
//   @override
//   State<MapScreen> createState() => _MapScreenState();
// }
//
// class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
//
//   late AnimationController _fadeController;
//
//   final GlobalKey locationSearchBarKey = GlobalKey();
//
//
//   LatLng? _selectedMarker;
//
//   bool _showPOI = false;
//   double _searchRange = 200;
//
//
//
//   @override
//   void initState() {
//     super.initState();
//
//     Future.microtask(() =>
//         Provider.of<MapViewModel>(context, listen: false).fetchCurrentLocation());
//   }
//
//   @override
//   void dispose() {
//
//     super.dispose();
//   }
//
//
//
// // Wrapper for LocationSearchBar
//   void _onLocationSelected(LatLng latLng, String address, int? id) async {
//     final vm = context.read<MapViewModel>();
//
//     // If using Google, get place details by latLng
//     if (vm.searchMode == 'google') {
//       // Optional: you can reverse geocode if needed
//       await vm.goToSearchLocation(
//         target: latLng,
//         name: null, // fetch name via Google API inside goToSearchLocation
//         address: null,
//       );
//     } else {
//       // Database mode
//       await vm.goToSearchLocation(
//         target: latLng,
//         name: null,
//         address: null,
//       );
//     }
//
//     // Hide overlay
//     (locationSearchBarKey.currentState as dynamic)?.hideOverlay();
//   }
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Color(0xFF00559D),
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios, // iPhone-style back icon
//             color: Colors.white,
//           ),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         title: const Text(
//           "Stoppage Planner",
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         // centerTitle: true, // optional: center the title like iOS
//       ),
//       body: Consumer<MapViewModel>(
//         builder: (context, vm, _) {
//           final location = vm.currentLocation;
//           if (location == null) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           return Stack(
//             children: [
//               // GoogleMap(
//               //   onMapCreated: (controller) {
//               //     vm.onMapCreated(controller);
//               //   },
//               //   initialCameraPosition: CameraPosition(
//               //     target: LatLng(location.latitude, location.longitude),
//               //     zoom: 16,
//               //   ),
//               //   markers: vm.markers.map((m) {
//               //     // Current location marker
//               //     if (m.markerId.value == "current_location") {
//               //       return m.copyWith(
//               //         infoWindowParam: InfoWindow(
//               //           title: vm.currentLocation?.name ?? "My Location",
//               //           snippet: vm.currentLocation?.address ?? "",
//               //           onTap: () {
//               //             // Optional: show bottom sheet on info window tap
//               //             showModalBottomSheet(
//               //               context: context,
//               //               isScrollControlled: true,
//               //               shape: RoundedRectangleBorder(
//               //                 borderRadius: BorderRadius.vertical(
//               //                   top: Radius.circular(SizeConfig.adaptiveWidth(16)),
//               //                 ),
//               //               ),
//               //               builder: (_) => MarkerInfoBottomSheet(position: m.position),
//               //             );
//               //           },
//               //         ),
//               //         onTapParam: () {
//               //           // Show default info window
//               //           vm.mapController?.showMarkerInfoWindow(m.markerId);
//               //         },
//               //       );
//               //     }
//               //
//               //     // POI / polygon handle markers
//               //     return m.copyWith(
//               //       infoWindowParam: InfoWindow(
//               //         title: vm.nearbyPOIs
//               //             .firstWhere(
//               //               (poi) =>
//               //           LatLng(poi.latitude, poi.longitude) == m.position,
//               //           orElse: () => LocationModel(
//               //             latitude: 0,
//               //             longitude: 0,
//               //             name: "POI",
//               //             address: "",
//               //             stoppageCode: "",
//               //             // SurveyStatus: "",
//               //             // ApprovedStatus: "",
//               //             id: 0,
//               //           ),
//               //         )
//               //             .name ??
//               //             "POI",
//               //         snippet: vm.nearbyPOIs
//               //             .firstWhere(
//               //               (poi) =>
//               //           LatLng(poi.latitude, poi.longitude) == m.position,
//               //           orElse: () => LocationModel(
//               //             latitude: 0,
//               //             longitude: 0,
//               //             name: "POI",
//               //             address: "",
//               //             stoppageCode: "",
//               //             // SurveyStatus: "",
//               //             // ApprovedStatus: "",
//               //             id: 0,
//               //           ),
//               //         )
//               //             .address ??
//               //             "",
//               //         onTap: () {
//               //           // Show bottom sheet on info window tap
//               //           showModalBottomSheet(
//               //             context: context,
//               //             isScrollControlled: true,
//               //             shape: RoundedRectangleBorder(
//               //               borderRadius: BorderRadius.vertical(
//               //                 top: Radius.circular(SizeConfig.adaptiveWidth(16)),
//               //               ),
//               //             ),
//               //             builder: (_) => MarkerInfoBottomSheet(position: m.position),
//               //           );
//               //         },
//               //       ),
//               //       onTapParam: () {
//               //         // Show default info window
//               //         vm.mapController?.showMarkerInfoWindow(m.markerId);
//               //       },
//               //     );
//               //   }).toSet().union(vm.polygonHandles),
//               //   polygons: vm.polygons,
//               //   circles: vm.circles,
//               //   myLocationEnabled: true,
//               //   onCameraMove: (position) {
//               //   },
//               // ),
//
//               // GoogleMap(
//               //   onMapCreated: (controller) {
//               //     vm.onMapCreated(controller);
//               //   },
//               //   initialCameraPosition: CameraPosition(
//               //     target: LatLng(location.latitude, location.longitude),
//               //     zoom: 16,
//               //   ),
//               //   markers: vm.markers.map((m) {
//               //     final isCurrentLocation = m.markerId.value == "current_location";
//               //     final position = m.position;
//               //
//               //     return m.copyWith(
//               //       draggableParam: true, // 🔧 Enable dragging
//               //       onDragEndParam: (newPosition) async {
//               //         final vm = context.read<MapViewModel>();
//               //         final currentCenter = LatLng(location.latitude, location.longitude);
//               //
//               //         if (vm.searchMode == 'database') {
//               //           final isWithin = vm.isInsideRadius(currentCenter, newPosition, vm.radius);
//               //           if (!isWithin) {
//               //             ScaffoldMessenger.of(context).showSnackBar(
//               //               const SnackBar(
//               //                 content: Text("You can't move the marker outside the allowed radius"),
//               //               ),
//               //             );
//               //             return; // ❌ Don't update if outside radius
//               //           }
//               //         }
//               //
//               //         // ✅ Allowed: update marker position and reverse geocode
//               //         vm.updateMarkerPosition(newPosition);
//               //         await vm.reverseGeocodeAndUpdate(newPosition); // implement this in ViewModel
//               //       },
//               //       infoWindowParam: InfoWindow(
//               //         title: isCurrentLocation
//               //             ? vm.currentLocation?.name ?? "My Location"
//               //             : vm.nearbyPOIs.firstWhere(
//               //               (poi) => LatLng(poi.latitude, poi.longitude) == position,
//               //           orElse: () => LocationModel(
//               //             latitude: 0,
//               //             longitude: 0,
//               //             name: "POI",
//               //             address: "",
//               //             stoppageCode: "",
//               //             id: 0,
//               //             radius: 0,
//               //             ApprovedStatus: "",
//               //             SurveyStatus: "",
//               //             shapeType: "",
//               //
//               //           ),
//               //         ).name ?? "POI",
//               //         snippet: isCurrentLocation
//               //             ? vm.currentLocation?.address ?? ""
//               //             : vm.nearbyPOIs.firstWhere(
//               //               (poi) => LatLng(poi.latitude, poi.longitude) == position,
//               //           orElse: () => LocationModel(
//               //             latitude: 0,
//               //             longitude: 0,
//               //             name: "POI",
//               //             address: "",
//               //             stoppageCode: "",
//               //             id: 0,
//               //             radius: vm.radius,
//               //             ApprovedStatus: "",
//               //             SurveyStatus: "",
//               //             shapeType: "",
//               //           ),
//               //         ).address ?? "",
//               //         onTap: () {
//               //           showModalBottomSheet(
//               //             context: context,
//               //             isScrollControlled: true,
//               //             shape: RoundedRectangleBorder(
//               //               borderRadius: BorderRadius.vertical(
//               //                 top: Radius.circular(SizeConfig.adaptiveWidth(16)),
//               //               ),
//               //             ),
//               //
//               //             builder: (_) => MarkerInfoBottomSheet(),
//               //           );
//               //         },
//               //       ),
//               //       onTapParam: () {
//               //         vm.mapController?.showMarkerInfoWindow(m.markerId);
//               //       },
//               //     );
//               //   }).toSet().union(vm.polygonHandles),
//               //
//               //   polygons: vm.polygons,
//               //   circles: vm.circles, // ✅ radius circle
//               //   myLocationEnabled: true,
//               //
//               //   onCameraMove: (position) {
//               //     // optional: track camera movement
//               //   },
//               // ),
//
//               GoogleMap(
//                 onMapCreated: (controller) {
//                   vm.onMapCreated(controller);
//                 },
//                 initialCameraPosition: CameraPosition(
//                   target: LatLng(location.latitude, location.longitude),
//                   zoom: 16,
//                 ),
//                 markers: vm.markers.map((m) {
//                   final isCurrentLocation = m.markerId.value == "current_location";
//                   final position = m.position;
//
//                   return m.copyWith(
//                     draggableParam: true,
//                     onDragEndParam: (newPosition) async {
//                       final vm = context.read<MapViewModel>();
//
//                       // If in database mode, check if marker is within allowed radius
//                       if (vm.searchMode == 'database') {
//                         final currentCenter = LatLng(vm.currentLocation!.latitude, vm.currentLocation!.longitude);
//                         final isWithin = vm.isInsideRadius(currentCenter, newPosition, vm.radius);
//                         if (!isWithin) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("You can't move the marker outside the allowed radius"),
//                             ),
//                           );
//                           return; // ❌ Don't update if outside radius
//                         }
//                       }
//
//                       // ✅ Update marker position & fetch address info
//                       vm.updateMarkerPosition(newPosition); // updates the marker in VM
//                       await vm.goToSearchLocation(target: newPosition); // updates currentLocation & bottom sheet
//                     },
//                     infoWindowParam: InfoWindow(
//                       title: isCurrentLocation
//                           ? vm.currentLocation?.name ?? "My Location"
//                           : vm.nearbyPOIs.firstWhere(
//                             (poi) => LatLng(poi.latitude, poi.longitude) == position,
//                         orElse: () => LocationModel(
//                           latitude: 0,
//                           longitude: 0,
//                           name: "POI",
//                           address: "",
//                           stoppageCode: "",
//                           id: 0,
//                           radius: 0,
//                           ApprovedStatus: "",
//                           SurveyStatus: "",
//                           shapeType: "",
//                         ),
//                       ).name ?? "POI",
//                       snippet: isCurrentLocation
//                           ? vm.currentLocation?.address ?? ""
//                           : vm.nearbyPOIs.firstWhere(
//                             (poi) => LatLng(poi.latitude, poi.longitude) == position,
//                         orElse: () => LocationModel(
//                           latitude: 0,
//                           longitude: 0,
//                           name: "POI",
//                           address: "",
//                           stoppageCode: "",
//                           id: 0,
//                           radius: vm.radius,
//                           ApprovedStatus: "",
//                           SurveyStatus: "",
//                           shapeType: "",
//                         ),
//                       ).address ?? "",
//                     ),
//                     onTapParam: () {
//                       showModalBottomSheet(
//                         context: context,
//                         isScrollControlled: true,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.vertical(
//                             top: Radius.circular(SizeConfig.adaptiveWidth(16)),
//                           ),
//                         ),
//                         builder: (sheetCtx) => MarkerInfoBottomSheet(sheetContext: sheetCtx),
//                       );
//                     },
//                   );
//                 }).toSet().union(vm.polygonHandles),
//                 polygons: vm.polygons,
//                 circles: vm.circles,
//                 myLocationEnabled: true,
//               ),
//
//
//               Positioned(
//                 top: SizeConfig.adaptiveHeight(50),
//                 left: SizeConfig.adaptiveWidth(10),
//                 right: SizeConfig.adaptiveWidth(10),
//                 child: LocationSearchBar( key: locationSearchBarKey, onLocationSelected: _onLocationSelected),
//               ),
//
//               ///nearby stoppage checkbox at bottom
//               Positioned(
//                 top: SizeConfig.adaptiveHeight(120),
//                 right: SizeConfig.adaptiveWidth(10),
//                 child: FloatingActionButton(
//                   onPressed: () {
//                     final vm = context.read<MapViewModel>();
//                     LatLng? target = vm.currentLocation != null
//                         ? LatLng(vm.currentLocation!.latitude, vm.currentLocation!.longitude)
//                         : null;
//
//                     if (target == null) return;
//
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => StreetViewScreen(
//                           latitude: target.latitude,
//                           longitude: target.longitude,
//                         ),
//                       ),
//                     );
//                   },
//                   child: const Icon(Icons.streetview_rounded),
//                 ),
//               ),
//
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//
//
// }


import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
import '../../../../widgets/stoppage_Planner_widgets/StreetViewScreen.dart';
import '../../../../widgets/stoppage_Planner_widgets/location_search_bar.dart';
import '../../../../widgets/stoppage_Planner_widgets/marker_editinfo_bottom_sheet.dart';
import '../../../../widgets/stoppage_Planner_widgets/marker_info_bottom_sheet.dart';

typedef OnWidgetSizeChange = void Function(Size? size);

class MeasureSize extends StatefulWidget {
  final Widget child;
  final OnWidgetSizeChange onChange;

  const MeasureSize({super.key, required this.onChange, required this.child});

  @override
  _MeasureSizeState createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contextBox = context.findRenderObject() as RenderBox?;
      if (contextBox != null) widget.onChange(contextBox.size);
    });
    return widget.child;
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final GlobalKey locationSearchBarKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    // Fetch current location when page opens
    Future.microtask(() =>
        Provider.of<MapViewModel>(context, listen: false).fetchCurrentLocation());
  }

  // Wrapper for LocationSearchBar
  void _onLocationSelected(LatLng latLng, String address, int? id) async {
    final vm = context.read<MapViewModel>();

    if (vm.searchMode == 'google') {
      await vm.goToSearchLocation(target: latLng);
    } else {
      await vm.goToSearchLocation(target: latLng);
    }

    // Hide overlay
    (locationSearchBarKey.currentState as dynamic)?.hideOverlay();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: "Stoppage Planner",
      ),
      // appBar: AppBar(
      //   backgroundColor: const Color(0xFF00559D),
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
      //     onPressed: () => Navigator.of(context).pop(),
      //   ),
      //   title: const Text(
      //     "Stoppage Planner",
      //     style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      //   ),
      // ),
      body: Consumer<MapViewModel>(
        builder: (context, vm, _) {
          final location = vm.currentLocation;
          if (location == null) {
            return const Center(child: CircularProgressIndicator());
          }

          // Build all markers
          Set<Marker> allMarkers = {
            // Current location marker
            Marker(
              markerId: const MarkerId("current_location"),
              position: LatLng(location.latitude, location.longitude),
              infoWindow: InfoWindow(
                title: location.name,
                snippet: location.address,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(SizeConfig.adaptiveWidth(16)),
                      ),
                    ),
                    builder: (sheetCtx) => MarkerInfoBottomSheet(sheetContext: sheetCtx),
                  );
                },
              ),
            ),
            // Other markers from ViewModel
            ...vm.markers.map((m) {
              final position = m.position;
              final isCurrentLocation = m.markerId.value == "current_location";

              return m.copyWith(
                draggableParam: true,
                onDragEndParam: (newPosition) async {
                  if (vm.searchMode == 'database') {
                    final currentCenter =
                    LatLng(vm.currentLocation!.latitude, vm.currentLocation!.longitude);
                    final isWithin = vm.isInsideRadius(currentCenter, newPosition, vm.radius);
                    if (!isWithin) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("You can't move the marker outside the allowed radius"),
                        ),
                      );
                      return;
                    }
                  }

                  vm.updateMarkerPosition(newPosition);
                  await vm.goToSearchLocation(target: newPosition);
                },
                infoWindowParam: InfoWindow(
                  title: isCurrentLocation
                      ? vm.currentLocation?.name ?? "My Location"
                      : vm.nearbyPOIs
                      .firstWhere(
                        (poi) => LatLng(poi.latitude, poi.longitude) == position,
                    orElse: () => LocationModel(
                      id: 0,
                      name: "POI",
                      stoppageCategory: "Unknown",
                      radius: 0.0,
                      stoppageCode: "",
                      suffix: "",
                      parentId: 0,
                      parentName: null,
                      latitude: 0.0,
                      longitude: 0.0,
                      address: "",
                      districtRegion: "",
                      districtCode: "",
                      stateCode: null,
                      towardsDirections: "",
                      nearbyLandmarks: "",
                      stoppageDescription: null,
                      bqsType: "",
                      noOfBqs: 0,
                      alias: "",
                      newCode: "",
                      wheelchairAccessible: "",
                      stoppageStatus: "",
                      SurveyStatus: "",
                      ApprovedStatus: "",
                      shapeType: "",
                      shapeCoordinates: "",
                      images: "",
                      planner: null,
                      distance: null,
                    ),
                  )
                      .name ??
                      "POI",
                  snippet: isCurrentLocation
                      ? vm.currentLocation?.address ?? ""
                      : vm.nearbyPOIs
                      .firstWhere(
                        (poi) => LatLng(poi.latitude, poi.longitude) == position,
                    orElse: () => LocationModel(
                      id: 0,
                      name: "POI",
                      stoppageCategory: "Unknown",
                      radius: vm.radius,
                      stoppageCode: "",
                      suffix: "",
                      parentId: 0,
                      parentName: null,
                      latitude: 0.0,
                      longitude: 0.0,
                      address: "",
                      districtRegion: "",
                      districtCode: "",
                      stateCode: null,
                      towardsDirections: "",
                      nearbyLandmarks: "",
                      stoppageDescription: null,
                      bqsType: "",
                      noOfBqs: 0,
                      alias: "",
                      newCode: "",
                      wheelchairAccessible: "",
                      stoppageStatus: "",
                      SurveyStatus: "",
                      ApprovedStatus: "",
                      shapeType: "",
                      shapeCoordinates: "",
                      images: "",
                      planner: null,
                      distance: null,
                    ),
                  )
                      .address ??
                      "",
                ),

                // onTapParam: () {
                //   LocationModel selectedLocation;
                //
                //   if (isCurrentLocation) {
                //     selectedLocation = vm.currentLocation!;
                //   } else if (vm.searchMode == 'database') {
                //     // Get full POI from database (already loaded in nearbyPOIs)
                //     selectedLocation = vm.nearbyPOIs.firstWhere(
                //           (poi) => LatLng(poi.latitude, poi.longitude) == position,
                //       orElse: () => LocationModel(
                //         latitude: position.latitude,
                //         longitude: position.longitude,
                //         name: location.name,
                //         address: location.stoppageCode,
                //         stoppageCode: location.stoppageCode,
                //         id: location.id,
                //         radius: location.radius,
                //         ApprovedStatus: location.ApprovedStatus,
                //         SurveyStatus: location.SurveyStatus,
                //         shapeType: location.shapeType,
                //       ),
                //     );
                //   } else {
                //     // Default for other modes
                //     selectedLocation = LocationModel(
                //       latitude: position.latitude,
                //       longitude: position.longitude,
                //       name: "Unknown",
                //       address: "",
                //       stoppageCode: "",
                //       id: 0,
                //       radius: 0,
                //       ApprovedStatus: "",
                //       SurveyStatus: "",
                //       shapeType: "",
                //     );
                //   }
                //
                //   showModalBottomSheet(
                //     context: context,
                //     isScrollControlled: true,
                //     shape: RoundedRectangleBorder(
                //       borderRadius: BorderRadius.vertical(
                //         top: Radius.circular(SizeConfig.adaptiveWidth(16)),
                //       ),
                //     ),
                //     // builder: (sheetCtx) => MarkerEditinfoBottomSheet(
                //     builder: (sheetCtx) => MarkerEditinfoBottomSheet(
                //       sheetContext: sheetCtx,
                //       locationModel: selectedLocation, // ✅ Pass the full object here
                //     ),
                //   );
                // },

                onTapParam: () {
                  LocationModel selectedLocation;

                  if (isCurrentLocation) {
                    selectedLocation = vm.currentLocation!;
                  } else if (vm.searchMode == 'database') {
                    // Get full POI from database (already loaded in nearbyPOIs)
                    selectedLocation = vm.nearbyPOIs.firstWhere(
                          (poi) => LatLng(poi.latitude, poi.longitude) == position,
                      orElse: () =>
                      //     LocationModel(
                      //   latitude: position.latitude,
                      //   longitude: position.longitude,
                      //   name: location.name,
                      //   address: location.stoppageCode,
                      //   stoppageCode: location.stoppageCode,
                      //   id: location.id,
                      //   radius: location.radius,
                      //   ApprovedStatus: location.ApprovedStatus,
                      //   SurveyStatus: location.SurveyStatus,
                      //   shapeType: location.shapeType,
                      // ),
                      LocationModel(
                        id: location.id,
                        name: location.name,
                        stoppageCategory: location.stoppageCategory,
                        radius: location.radius,
                        stoppageCode: location.stoppageCode,
                        suffix: location.suffix,
                        parentId: location.parentId,
                        parentName: location.parentName,
                        latitude: position.latitude,
                        longitude: position.longitude,
                        address: location.address.isNotEmpty ? location.address : location.stoppageCode,
                        districtRegion: location.districtRegion,
                        districtCode: location.districtCode,
                        stateCode: location.stateCode,
                        towardsDirections: location.towardsDirections,
                        nearbyLandmarks: location.nearbyLandmarks,
                        stoppageDescription: location.stoppageDescription,
                        bqsType: location.bqsType,
                        noOfBqs: location.noOfBqs,
                        alias: location.alias,
                        newCode: location.newCode,
                        wheelchairAccessible: location.wheelchairAccessible,
                        stoppageStatus: location.stoppageStatus,
                        SurveyStatus: location.SurveyStatus,
                        ApprovedStatus: location.ApprovedStatus,
                        shapeType: location.shapeType,
                        shapeCoordinates: location.shapeCoordinates,
                        images: location.images,
                        planner: location.planner,
                        distance: location.distance,
                      ),

                    );
                  } else {
                    // Default for Google or other modes
                    // selectedLocation = LocationModel(
                    //   latitude: position.latitude,
                    //   longitude: position.longitude,
                    //   name: "Unknown",
                    //   address: "",
                    //   stoppageCode: "",
                    //   id: 0,
                    //   radius: 0,
                    //   ApprovedStatus: "",
                    //   SurveyStatus: "",
                    //   shapeType: "",
                    // );

                    selectedLocation = LocationModel(
                      id: 0,
                      name: "Unknown",
                      stoppageCategory: "Unknown",
                      radius: 0.0,
                      stoppageCode: "",
                      suffix: "",
                      parentId: 0,
                      parentName: null,
                      latitude: position.latitude,
                      longitude: position.longitude,
                      address: "",
                      districtRegion: "",
                      districtCode: "",
                      stateCode: null,
                      towardsDirections: "",
                      nearbyLandmarks: "",
                      stoppageDescription: null,
                      bqsType: "",
                      noOfBqs: 0,
                      alias: "",
                      newCode: "",
                      wheelchairAccessible: "",
                      stoppageStatus: "",
                      SurveyStatus: "",
                      ApprovedStatus: "",
                      shapeType: "",
                      shapeCoordinates: "",
                      images: "",
                      planner: null,
                      distance: null,
                    );
                  }
                  // Open bottom sheet based on searchMode
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(SizeConfig.adaptiveWidth(16)),
                      ),
                    ),
                    builder: (sheetCtx) => vm.searchMode == 'database'
                        ? MarkerEditinfoBottomSheet(
                      sheetContext: sheetCtx,
                      locationModel: selectedLocation,
                      // isEditMode: true,
                    )
                        : MarkerInfoBottomSheet(sheetContext: sheetCtx),
                  );
                },
              );
            }),
          };

          return Stack(
            children: [
              Center(child: Text( "Stoppage Planner Service Temporarily Closed", style: TextStyle(
            fontSize: 14,
            color: Colors.black,
            fontWeight: FontWeight.w400,
          ),)),
              ///----------------------Temporarily service closed--------------------------
              // GoogleMap(
              //   onMapCreated: (controller) {
              //     vm.onMapCreated(controller);
              //   },
              //   initialCameraPosition: CameraPosition(
              //     target: LatLng(location.latitude, location.longitude),
              //     zoom: 16,
              //   ),
              //   markers: allMarkers,
              //   polygons: vm.polygons,
              //   circles: vm.circles,
              //   myLocationEnabled: true,
              // ),

              //Location search bar
              // Positioned(
              //   top: SizeConfig.adaptiveHeight(50),
              //   left: SizeConfig.adaptiveWidth(10),
              //   right: SizeConfig.adaptiveWidth(10),
              //   child: LocationSearchBar(
              //     key: locationSearchBarKey,
              //     onLocationSelected: _onLocationSelected,
              //   ),
              // ),

              //Street view button
              // Positioned(
              //   top: SizeConfig.adaptiveHeight(120),
              //   right: SizeConfig.adaptiveWidth(10),
              //   child: FloatingActionButton(
              //     onPressed: () {
              //       LatLng? target = vm.currentLocation != null
              //           ? LatLng(vm.currentLocation!.latitude, vm.currentLocation!.longitude)
              //           : null;

              //       if (target == null) return;
              //       Navigator.push(
              //         context,
              //         MaterialPageRoute(
              //           builder: (_) => StreetViewScreen(
              //             latitude: target.latitude,
              //             longitude: target.longitude,
              //           ),
              //         ),
              //       );
              //     },
              //     child: const Icon(Icons.streetview_rounded),
              //   ),
              // ),
            ],
          );
        },
      ),
    );
  }
}

