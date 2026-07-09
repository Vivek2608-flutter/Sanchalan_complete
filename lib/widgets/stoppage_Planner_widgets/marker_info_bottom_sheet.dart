// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:provider/provider.dart';
// import '../../../../Utils/size_config.dart';
// import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
// import '../../views/Dashboard/Operations_Views/Stoppage Classification/POISearchWidget.dart';
// import '../../views/Dashboard/Operations_Views/Stoppage Classification/SaveLocationPageNew.dart';
//
// // class MarkerInfoBottomSheet extends StatelessWidget {
// //   final LatLng position;
// //
// //   const MarkerInfoBottomSheet({super.key, required this.position});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     SizeConfig.init(context); // Always call this once
// //
// //     final vm = context.read<MapViewModel>();
// //
// //     return Padding(
// //       padding: EdgeInsets.only(
// //         bottom: MediaQuery.of(context).viewInsets.bottom,
// //         left: SizeConfig.adaptiveWidth(12),
// //         right: SizeConfig.adaptiveWidth(12),
// //         top: SizeConfig.adaptiveHeight(12),
// //       ),
// //       child: SingleChildScrollView(
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             Positioned(
// //               top: -10, // triangle height
// //               left: (SizeConfig.screenWidth / 2) - 10, // center horizontally, adjust as needed
// //               child: CustomPaint(
// //                 size: const Size(20, 10), // width: 20, height: 10
// //                 painter: _TrianglePainter(color: Colors.black), // match bottom sheet color
// //               ),
// //             ),
// //             // Title
// //             Text(
// //               vm.currentLocation?.name ?? "Location",
// //               style: TextStyle(
// //                 fontWeight: FontWeight.bold,
// //                 fontSize: SizeConfig.adaptiveFontSize(18),
// //               ),
// //             ),
// //             SizedBox(height: SizeConfig.adaptiveHeight(8)),
// //
// //             // Address
// //             Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text("📍 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
// //                 Flexible(
// //                   child: Text(
// //                     vm.currentLocation?.name ?? "Your current location",
// //                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: SizeConfig.adaptiveHeight(4)),
// //
// //             // Coordinates
// //             Row(
// //               children: [
// //                 Text("🌐 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
// //                 Text(
// //                   "${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}",
// //                   style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: SizeConfig.adaptiveHeight(12)),
// //           // Add POI Search Widget here
// //             POISearchWidget(),
// //
// //             SizedBox(height: SizeConfig.adaptiveHeight(12)),
// //
// //             LayoutBuilder(
// //               builder: (context, constraints) {
// //                 final buttonWidth = (constraints.maxWidth - SizeConfig.adaptiveWidth(8)) / 2;
// //                 return Wrap(
// //                   spacing: SizeConfig.adaptiveWidth(8),
// //                   runSpacing: SizeConfig.adaptiveHeight(8),
// //                   children: [
// //                     // _animatedButton(context, "Circle", Colors.deepPurple, Icons.circle, buttonWidth, vm.showCircle),
// //                     // _animatedButton(context, "Polygon", Colors.red, Icons.polyline_rounded, buttonWidth, vm.showPolygon),
// //
// //                     _animatedButton(
// //                       context,
// //                       context.read<MapViewModel>().searchMode == 'database' ? "Edit" : "Save",
// //                       Colors.orange,
// //                       context.read<MapViewModel>().searchMode == 'database' ? Icons.edit : Icons.save,
// //                       buttonWidth,
// //                           () {
// //                         String shapeType;
// //                         double? radius;
// //                         List<LatLng>? polygonPoints;
// //
// //                         if (vm.isCircleMode) {
// //                           shapeType = "Circle";
// //                           radius = vm.radius;
// //                           polygonPoints = null;
// //                         } else if (vm.polygonPoints.isNotEmpty) {
// //                           shapeType = "Polygon";
// //                           polygonPoints = List<LatLng>.from(vm.polygonPoints);
// //                           radius = null;
// //                         } else {
// //                           shapeType = "None";
// //                           radius = null;
// //                           polygonPoints = null;
// //                         }
// //
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => SaveLocationPageNew(
// //                               location: vm.currentLocation!,
// //                               isDatabaseLocation: vm.searchMode == 'database',
// //                               shapeType: shapeType,
// //                               radius: radius,
// //                               polygonPoints: polygonPoints,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //
// //                     // _animatedButton(context, "Lock", Colors.blue, Icons.lock, buttonWidth, () {}),
// //                   ],
// //                 );
// //               },
// //             ),
// //             SizedBox(height: SizeConfig.adaptiveHeight(16)),
// //
// //           ],
// //
// //
// //         ),
// //
// //       ),
// //
// //     );
// //
// //   }
// //
// //
// //   Widget _animatedButton(BuildContext context, String text, Color color, IconData icon, double width,
// //       VoidCallback onTap) {
// //     return SizedBox(
// //       width: width,
// //       child: ElevatedButton.icon(
// //         onPressed: onTap,
// //         icon: Icon(icon, size: SizeConfig.adaptiveWidth(16), color: Colors.white),
// //         label: Text(text,
// //             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.white)),
// //         style: ElevatedButton.styleFrom(
// //           backgroundColor: color,
// //           shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8))),
// //           padding: EdgeInsets.symmetric(
// //               vertical: SizeConfig.adaptiveHeight(10),
// //               horizontal: SizeConfig.adaptiveWidth(8)),
// //           elevation: 4,
// //           shadowColor: Colors.black26,
// //         ),
// //       ),
// //     );
// //   }
// //
// // }
// //
// // // Custom triangle painter
// // class _TrianglePainter extends CustomPainter {
// //   final Color color;
// //
// //   _TrianglePainter({required this.color});
// //
// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final paint = Paint()..color = color;
// //     final path = Path();
// //     path.moveTo(0, 0);
// //     path.lineTo(size.width / 2, size.height);
// //     path.lineTo(size.width, 0);
// //     path.close();
// //     canvas.drawPath(path, paint);
// //   }
// //
// //   @override
// //   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// // }
//
// class MarkerInfoBottomSheet extends StatelessWidget {
//   final LatLng position;
//
//   const MarkerInfoBottomSheet({super.key, required this.position});
//
//   @override
//   Widget build(BuildContext context) {
//     // final vm = context.read<MapViewModel>();
//     final vm = context.watch<MapViewModel>();
//
//
//     if (vm.currentLocation == null) {
//       return const SizedBox.shrink();
//     }
//
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).viewInsets.bottom,
//         left: SizeConfig.adaptiveWidth(12),
//         right: SizeConfig.adaptiveWidth(12),
//         top: SizeConfig.adaptiveHeight(12),
//       ),
//       child: ConstrainedBox(
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery.of(context).size.height * 0.7,
//         ),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Align(
//                 alignment: Alignment.topCenter,
//                 child: CustomPaint(
//                   size: const Size(20, 10),
//                   painter: _TrianglePainter(color: Colors.black),
//                 ),
//               ),
//
//               // Title
//               Text(
//                 vm.currentLocation?.name ?? "Location",
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: SizeConfig.adaptiveFontSize(18),
//                 ),
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(8)),
//
//               // Address
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("📍 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
//                   Flexible(
//                     child: Text(
//                       vm.currentLocation?.name ?? "Your current location",
//                       style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(4)),
//
//               // Coordinates
//               Row(
//                 children: [
//                   Text("🌐 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
//                   Text(
//                     "${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}",
//                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
//                   ),
//                 ],
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(12)),
//
//               // POI Search
//               POISearchWidget(),
//               SizedBox(height: SizeConfig.adaptiveHeight(12)),
//
//               // Buttons
//               LayoutBuilder(
//                 builder: (context, constraints) {
//                   final buttonWidth = (constraints.maxWidth - SizeConfig.adaptiveWidth(8)) / 2;
//                   return Wrap(
//                     spacing: SizeConfig.adaptiveWidth(8),
//                     runSpacing: SizeConfig.adaptiveHeight(8),
//                     children: [
//                       _animatedButton(
//                         context,
//                         // context.read<MapViewModel>().searchMode == 'database' ? "Edit" : "Save",
//                         // Colors.orange,
//                         // context.read<MapViewModel>().searchMode == 'database'
//                         vm.searchMode == 'database' ? "Edit" : "Save",
//                         Colors.orange,
//                         vm.searchMode == 'database'
//
//                             ? Icons.edit
//                             : Icons.save,
//                         buttonWidth,
//                             () {
//                           String shapeType;
//                           double? radius;
//                           List<LatLng>? polygonPoints;
//
//                           if (vm.isCircleMode) {
//                             shapeType = "Circle";
//                             radius = vm.radius;
//                             polygonPoints = null;
//                           } else if (vm.polygonPoints.isNotEmpty) {
//                             shapeType = "Polygon";
//                             polygonPoints = List<LatLng>.from(vm.polygonPoints);
//                             radius = null;
//                           } else {
//                             shapeType = "Circle";
//                             radius = null;
//                             polygonPoints = null;
//                           }
//
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => SaveLocationPageNew(
//                                 location: vm.currentLocation!,
//                                 isDatabaseLocation: vm.searchMode == 'database',
//                                 shapeType: shapeType,
//                                 radius: radius,
//                                 polygonPoints: polygonPoints,
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   );
//                 },
//               ),
//
//               SizedBox(height: SizeConfig.adaptiveHeight(16)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _animatedButton(BuildContext context, String text, Color color, IconData icon, double width,
//       VoidCallback onTap) {
//     return SizedBox(
//       width: width,
//       child: ElevatedButton.icon(
//         onPressed: onTap,
//         icon: Icon(icon, size: SizeConfig.adaptiveWidth(16), color: Colors.white),
//         label: Text(text,
//             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.white)),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8))),
//           padding: EdgeInsets.symmetric(
//               vertical: SizeConfig.adaptiveHeight(10),
//               horizontal: SizeConfig.adaptiveWidth(8)),
//           elevation: 4,
//           shadowColor: Colors.black26,
//         ),
//       ),
//     );
//   }
// }
//
// // Triangle Painter remains unchanged
// class _TrianglePainter extends CustomPainter {
//   final Color color;
//
//   _TrianglePainter({required this.color});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()..color = color;
//     final path = Path();
//     path.moveTo(0, 0);
//     path.lineTo(size.width / 2, size.height);
//     path.lineTo(size.width, 0);
//     path.close();
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
//

/// working code
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:provider/provider.dart';
//
// import '../../Utils/size_config.dart';
// import '../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
// import '../../views/Dashboard/Operations_Views/Stoppage Classification/POISearchWidget.dart';
// import '../../views/Dashboard/Operations_Views/Stoppage Classification/SaveLocationPageNew.dart';
//
// class MarkerInfoBottomSheet extends StatefulWidget {
//   final LatLng position;
//
//   const MarkerInfoBottomSheet({super.key, required this.position});
//
//   @override
//   State<MarkerInfoBottomSheet> createState() => _MarkerInfoBottomSheetState();
// }
//
// class _MarkerInfoBottomSheetState extends State<MarkerInfoBottomSheet> {
//   late LatLng lastPosition;
//
//   @override
//   void initState() {
//     super.initState();
//     lastPosition = widget.position;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _updateLocation();
//     });
//   }
//
//   @override
//   void didUpdateWidget(covariant MarkerInfoBottomSheet oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.position != widget.position) {
//       lastPosition = widget.position;
//       _updateLocation();
//     }
//   }
//
//   void _updateLocation() {
//     final vm = context.read<MapViewModel>();
//     vm.goToSearchLocation(target: lastPosition);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final vm = context.watch<MapViewModel>();
//
//     if (vm.currentLocation == null) {
//       return const SizedBox.shrink();
//     }
//
//     final location = vm.currentLocation!;
//
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).viewInsets.bottom,
//         left: SizeConfig.adaptiveWidth(12),
//         right: SizeConfig.adaptiveWidth(12),
//         top: SizeConfig.adaptiveHeight(12),
//       ),
//       child: ConstrainedBox(
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery.of(context).size.height * 0.7,
//         ),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Align(
//                 alignment: Alignment.topCenter,
//                 child: CustomPaint(
//                   size: const Size(20, 10),
//                   painter: _TrianglePainter(color: Colors.black),
//                 ),
//               ),
//               Text(
//                 location.name,
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: SizeConfig.adaptiveFontSize(18),
//                 ),
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(8)),
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("📍 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
//                   Flexible(
//                     child: Text(
//                       location.address,
//                       style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(4)),
//               Row(
//                 children: [
//                   Text("🌐 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
//                   Text(
//                     "${lastPosition.latitude.toStringAsFixed(6)}, ${lastPosition.longitude.toStringAsFixed(6)}",
//                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
//                   ),
//                 ],
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(12)),
//               POISearchWidget(),
//               SizedBox(height: SizeConfig.adaptiveHeight(12)),
//               LayoutBuilder(
//                 builder: (context, constraints) {
//                   final buttonWidth = (constraints.maxWidth - SizeConfig.adaptiveWidth(8)) / 2;
//                   return Wrap(
//                     spacing: SizeConfig.adaptiveWidth(8),
//                     runSpacing: SizeConfig.adaptiveHeight(8),
//                     children: [
//                       _animatedButton(
//                         context,
//                         vm.searchMode == 'database' ? "Edit" : "Save",
//                         Colors.orange,
//                         vm.searchMode == 'database' ? Icons.edit : Icons.save,
//                         buttonWidth,
//                             () {
//                           String shapeType;
//                           double? radius;
//                           List<LatLng>? polygonPoints;
//
//                           if (vm.isCircleMode) {
//                             shapeType = "Circle";
//                             radius = vm.radius;
//                             polygonPoints = null;
//                           } else if (vm.polygonPoints.isNotEmpty) {
//                             shapeType = "Polygon";
//                             polygonPoints = List<LatLng>.from(vm.polygonPoints);
//                             radius = null;
//                           } else {
//                             shapeType = "Circle";
//                             radius = null;
//                             polygonPoints = null;
//                           }
//
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => SaveLocationPageNew(
//                                 location: location,
//                                 isDatabaseLocation: vm.searchMode == 'database',
//                                 shapeType: shapeType,
//                                 radius: radius,
//                                 polygonPoints: polygonPoints,
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   );
//                 },
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(16)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _animatedButton(
//       BuildContext context, String text, Color color, IconData icon, double width, VoidCallback onTap) {
//     return SizedBox(
//       width: width,
//       child: ElevatedButton.icon(
//         onPressed: onTap,
//         icon: Icon(icon, size: SizeConfig.adaptiveWidth(16), color: Colors.white),
//         label: Text(text, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.white)),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8))),
//           padding: EdgeInsets.symmetric(
//               vertical: SizeConfig.adaptiveHeight(10), horizontal: SizeConfig.adaptiveWidth(8)),
//           elevation: 4,
//           shadowColor: Colors.black26,
//         ),
//       ),
//     );
//   }
// }
//
// // Triangle Painter remains unchanged
// class _TrianglePainter extends CustomPainter {
//   final Color color;
//
//   _TrianglePainter({required this.color});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()..color = color;
//     final path = Path();
//     path.moveTo(0, 0);
//     path.lineTo(size.width / 2, size.height);
//     path.lineTo(size.width, 0);
//     path.close();
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

///running code
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:provider/provider.dart';
// import '../../../../Utils/size_config.dart';
// import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
// import '../../views/Dashboard/Operations_Views/Stoppage Classification/POISearchWidget.dart';
// import '../../views/Dashboard/Operations_Views/Stoppage Classification/SaveLocation.dart';
//
//
// class MarkerInfoBottomSheet extends StatefulWidget {
//   final BuildContext sheetContext;
//   const MarkerInfoBottomSheet({super.key, required this.sheetContext});
//
//   @override
//   State<MarkerInfoBottomSheet> createState() => _MarkerInfoBottomSheetState();
// }
//
// class _MarkerInfoBottomSheetState extends State<MarkerInfoBottomSheet> {
//   @override
//   Widget build(BuildContext context) {
//     final vm = context.watch<MapViewModel>(); // ✅ reactive
//
//     if (vm.currentLocation == null) {
//       return const SizedBox.shrink();
//     }
//
//     final position = LatLng(
//         vm.currentLocation!.latitude, vm.currentLocation!.longitude);
//
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: MediaQuery
//             .of(context)
//             .viewInsets
//             .bottom,
//         left: SizeConfig.adaptiveWidth(12),
//         right: SizeConfig.adaptiveWidth(12),
//         top: SizeConfig.adaptiveHeight(12),
//       ),
//       child: ConstrainedBox(
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery
//               .of(context)
//               .size
//               .height * 0.7,
//         ),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Align(
//                 alignment: Alignment.topCenter,
//                 child: CustomPaint(
//                   size: const Size(20, 10),
//                   painter: _TrianglePainter(color: Colors.black),
//                 ),
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(8)),
//
//               // Title
//               Text(
//                 vm.currentLocation!.name,
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: SizeConfig.adaptiveFontSize(18),
//                 ),
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(8)),
//
//               // Address
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("📍 ", style: TextStyle(
//                       fontSize: SizeConfig.adaptiveFontSize(16))),
//                   Flexible(
//                     child: Text(
//                       vm.currentLocation!.address,
//                       style: TextStyle(
//                           fontSize: SizeConfig.adaptiveFontSize(14)),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(4)),
//
//               // Coordinates
//               Row(
//                 children: [
//                   Text("🌐 ", style: TextStyle(
//                       fontSize: SizeConfig.adaptiveFontSize(16))),
//                   Text(
//                     "${position.latitude.toStringAsFixed(6)}, ${position
//                         .longitude.toStringAsFixed(6)}",
//                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
//                   ),
//                 ],
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(12)),
//
//               // POI Search
//               const POISearchWidget(),
//               SizedBox(height: SizeConfig.adaptiveHeight(12)),
//
//               // Buttons
//               LayoutBuilder(
//                 builder: (context, constraints) {
//                   final buttonWidth = (constraints.maxWidth -
//                       SizeConfig.adaptiveWidth(8)) / 2;
//                   return Wrap(
//                     spacing: SizeConfig.adaptiveWidth(8),
//                     runSpacing: SizeConfig.adaptiveHeight(8),
//                     children: [
//                       _animatedButton(
//                         context,
//                         vm.searchMode == 'database' ? "Edit" : "Save",
//                         Colors.orange,
//                         vm.searchMode == 'database' ? Icons.edit : Icons.save,
//                         buttonWidth,
//                             () async {
//                           String shapeType;
//                           double? radius;
//                           List<LatLng>? polygonPoints;
//
//                           if (vm.isCircleMode) {
//                             shapeType = "Circle";
//                             radius = vm.radius;
//                             polygonPoints = null;
//                           } else if (vm.polygonPoints.isNotEmpty) {
//                             shapeType = "Polygon";
//                             polygonPoints = List<LatLng>.from(vm.polygonPoints);
//                             radius = null;
//                           } else {
//                             shapeType = "Circle";
//                             radius = null;
//                             polygonPoints = null;
//                           }
//
//                           final result = await Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => SaveLocation(
//                                 key: UniqueKey(), // ✅ Forces Flutter to rebuild the entire page
//                                 location: vm.currentLocation!,
//                                 isDatabaseLocation: vm.searchMode == 'database',
//                                 shapeType: shapeType,
//                                 radius: radius,
//                                 polygonPoints: polygonPoints,
//                               ),
//                             ),
//                           );
//
//                           if (result == true) {
//                             Navigator.of(context).pop(); // dismiss bottom sheet
//                             await vm.fetchCurrentLocation();   // refresh current location
//                             setState(() {});                   // rebuild the previous page if needed
//                           }
//
//                             },
//                       ),
//                     ],
//                   );
//                 },
//               ),
//               SizedBox(height: SizeConfig.adaptiveHeight(16)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
//
//   Widget _animatedButton(BuildContext context, String text, Color color, IconData icon, double width,
//       VoidCallback onTap) {
//     return SizedBox(
//       width: width,
//       child: ElevatedButton.icon(
//         onPressed: onTap,
//         icon: Icon(icon, size: SizeConfig.adaptiveWidth(16), color: Colors.white),
//         label: Text(text,
//             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.white)),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8))),
//           padding: EdgeInsets.symmetric(
//               vertical: SizeConfig.adaptiveHeight(10),
//               horizontal: SizeConfig.adaptiveWidth(8)),
//           elevation: 4,
//           shadowColor: Colors.black26,
//         ),
//       ),
//     );
//   }
// }
//
//
//
// // Triangle Painter remains unchanged
// class _TrianglePainter extends CustomPainter {
//   final Color color;
//
//   _TrianglePainter({required this.color});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()..color = color;
//     final path = Path();
//     path.moveTo(0, 0);
//     path.lineTo(size.width / 2, size.height);
//     path.lineTo(size.width, 0);
//     path.close();
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }


import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../Utils/size_config.dart';
import '../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';
import '../../views/Dashboard/Operations_Views/Stoppage Classification/POISearchWidget.dart';
import '../../views/Dashboard/Operations_Views/Stoppage Classification/SaveLocationPageNew.dart';

class MarkerInfoBottomSheet extends StatefulWidget {
  final BuildContext sheetContext;
  final bool showSaveButton;

  const MarkerInfoBottomSheet({super.key, required this.sheetContext,this.showSaveButton = true, });

  @override
  State<MarkerInfoBottomSheet> createState() => _MarkerInfoBottomSheetState();
}

class _MarkerInfoBottomSheetState extends State<MarkerInfoBottomSheet> {
  @override
  Widget build(BuildContext context) {
    // ✅ Use watch so the sheet rebuilds when the ViewModel updates
    return Consumer<MapViewModel>(
      builder: (context, vm, _) {
        if (vm.currentLocation == null) {
          return const SizedBox.shrink();
        }

        final position = LatLng(vm.currentLocation!.latitude, vm.currentLocation!.longitude);

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: SizeConfig.adaptiveWidth(12),
            right: SizeConfig.adaptiveWidth(12),
            top: SizeConfig.adaptiveHeight(12),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: CustomPaint(
                      size: const Size(20, 10),
                      painter: _TrianglePainter(color: Colors.black),
                    ),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(8)),

                  // Title
                  Text(
                    vm.currentLocation!.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.adaptiveFontSize(18),
                    ),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(8)),

                  // Address
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("📍 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
                      Flexible(
                        child: Text(
                          vm.currentLocation!.address,
                          style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(4)),

                  // Coordinates
                  Row(
                    children: [
                      Text("🌐 ", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
                      Text(
                        "${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}",
                        style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
                      ),
                    ],
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(12)),

                  // POI Search
                  const POISearchWidget(),
                  SizedBox(height: SizeConfig.adaptiveHeight(12)),



                LayoutBuilder(
                  builder: (context, constraints) {
                    final buttonWidth = (constraints.maxWidth - SizeConfig.adaptiveWidth(8)) / 2;
                    return Wrap(
                      spacing: SizeConfig.adaptiveWidth(8),
                      runSpacing: SizeConfig.adaptiveHeight(8),


                      children: [
                        if (widget.showSaveButton)
                          _animatedButton(
                            context,
                            "Save", // Always Save for MarkerInfoBottomSheet
                            Colors.blue,
                            Icons.save,
                            buttonWidth,
                                () async {
                              String shapeType;
                              double? radius;
                              List<LatLng>? polygonPoints;

                              final vm = Provider.of<MapViewModel>(context, listen: false);
                              final locationModel = vm.currentLocation!;

                              if (vm.isCircleMode) {
                                shapeType = "Circle";
                                radius = vm.radius;
                                polygonPoints = null;
                              } else if (vm.polygonPoints.isNotEmpty) {
                                shapeType = "Polygon";
                                polygonPoints = List<LatLng>.from(vm.polygonPoints);
                                radius = null;
                              } else {
                                shapeType = "Circle";
                                radius = null;
                                polygonPoints = null;
                              }

                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SaveLocationPageNew(
                                    key: UniqueKey(), // Forces rebuild
                                    location: locationModel,
                                    isDatabaseLocation: false,
                                    shapeType: shapeType,
                                    radius: radius,
                                    polygonPoints: polygonPoints,
                                  ),
                                ),
                              );

                              if (result == true) {
                                Navigator.of(widget.sheetContext).pop(); // dismiss bottom sheet
                                await vm.fetchCurrentLocation();         // refresh current location
                              }
                            },
                          ),
                      ],
                    );
                  },
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(16)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _animatedButton(
      BuildContext context, String text, Color color, IconData icon, double width, VoidCallback onTap) {
    return SizedBox(
      width: width,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: SizeConfig.adaptiveWidth(16), color: Colors.white),
        label: Text(text,
            style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8))),
          padding: EdgeInsets.symmetric(
              vertical: SizeConfig.adaptiveHeight(10), horizontal: SizeConfig.adaptiveWidth(8)),
          elevation: 4,
          shadowColor: Colors.black26,
        ),
      ),
    );
  }
}

// Triangle Painter
class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
