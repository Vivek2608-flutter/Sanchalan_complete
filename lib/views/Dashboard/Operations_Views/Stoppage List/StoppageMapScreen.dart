import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../Utils/size_config.dart';

class StoppageMapScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String name;
  final double radius; // in meters, e.g., 500
  final String? approvalStatus;
  final String? surveyStatus;
  final List<Map<String, dynamic>> allStoppages;

  const StoppageMapScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.radius,
    this.approvalStatus,
    this.surveyStatus,
    this.allStoppages = const [],  });

  @override
  State<StoppageMapScreen> createState() => _StoppageMapScreenState();
}
///working code
// class _StoppageMapScreenState extends State<StoppageMapScreen> {
//   late CameraPosition _initialPosition;
//   late Set<Marker> _markers;
//   late Set<Circle> _circles;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _initialPosition = CameraPosition(
//       target: LatLng(widget.latitude, widget.longitude),
//       zoom: 15,
//     );
//
//     _markers = {
//       Marker(
//         markerId: MarkerId('stoppage_marker'),
//         position: LatLng(widget.latitude, widget.longitude),
//         infoWindow: InfoWindow(title: widget.name,
//           snippet: "Lat: ${widget.latitude.toStringAsFixed(6)}, Long: ${widget.longitude.toStringAsFixed(6)}",
//         ),
//       )
//     };
//
//     _circles = {
//       Circle(
//         circleId: CircleId('stoppage_radius'),
//         center: LatLng(widget.latitude, widget.longitude),
//         radius: widget.radius,
//         fillColor: Colors.blue.withOpacity(0.2),
//         strokeColor: Colors.blue.withOpacity(0.5),
//         strokeWidth: 2,
//       )
//     };
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // appBar: AppBar(
//       //   title: Text(widget.name),
//       //   backgroundColor: const Color(0xFF00559D),
//       // ),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF00559D),
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios,
//             color: Colors.white,
//           ),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         title:Text(
//           widget.name,
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//       body: GoogleMap(
//         initialCameraPosition: _initialPosition,
//         markers: _markers,
//         circles: _circles,
//         myLocationButtonEnabled: true,
//         zoomControlsEnabled: true,
//       ),
//     );
//   }
// }

class _StoppageMapScreenState extends State<StoppageMapScreen> {
  late CameraPosition _initialPosition;
  // late Set<Marker> _markers;
  late Set<Marker> _markers = {};
  late Set<Circle> _circles;
  late GoogleMapController _mapController;

  @override
  void initState() {
    super.initState();

    _initialPosition = CameraPosition(
      target: LatLng(widget.latitude, widget.longitude),
      zoom: 15,
    );

    // _markers = {
    //   Marker(
    //     markerId: MarkerId('stoppage_marker'),
    //     position: LatLng(widget.latitude, widget.longitude),
    //     icon: _getMarkerIcon(widget.approvalStatus, widget.surveyStatus), // <-- set color based on status
    //     infoWindow: InfoWindow(
    //       title: widget.name,
    //       snippet:
    //       "Lat: ${widget.latitude.toStringAsFixed(6)}, Long: ${widget.longitude.toStringAsFixed(6)}",
    //     ),
    //   )
    // };

    _circles = {
      Circle(
        circleId: CircleId('stoppage_radius'),
        center: LatLng(widget.latitude, widget.longitude),
        radius: widget.radius,
        fillColor: Colors.blue.withAlpha((0.2 * 255).round()),
        strokeColor: Colors.blue.withAlpha((0.5 * 255).round()),
        strokeWidth: 2,
      )
    };

    _loadMarkers();
  }

  // Future<void> _loadMarkers() async {
  //   final markerIcon = await _getMarkerIcon(widget.approvalStatus, widget.surveyStatus);
  //
  //   setState(() {
  //     _markers = {
  //       Marker(
  //         markerId: MarkerId('stoppage_marker'),
  //         position: LatLng(widget.latitude, widget.longitude),
  //         icon: markerIcon,
  //         infoWindow: InfoWindow(
  //           title: widget.name,
  //           snippet: "Lat: ${widget.latitude.toStringAsFixed(6)}, Long: ${widget.longitude.toStringAsFixed(6)}",
  //         ),
  //       ),
  //     };
  //   });
  // }

  /// Load main marker + nearby stoppages with status-based icons
  Future<void> _loadMarkers() async {
    final mainMarkerIcon =
    await _getMarkerIcon(widget.approvalStatus, widget.surveyStatus);

    Set<Marker> markers = {
      Marker(
        markerId: const MarkerId('stoppage_marker'),
        position: LatLng(widget.latitude, widget.longitude),
        icon: mainMarkerIcon,
        infoWindow: InfoWindow(
          title: widget.name,
          snippet:
          "Lat: ${widget.latitude.toStringAsFixed(6)}, Long: ${widget.longitude.toStringAsFixed(6)}\nRadius: ${widget.radius.toStringAsFixed(0)} m",
        ),
      ),
    };

    // Start with the main circle
    Set<Circle> circles = {
      Circle(
        circleId: const CircleId('stoppage_radius'),
        center: LatLng(widget.latitude, widget.longitude),
        radius: widget.radius,
        fillColor: Colors.blue.withAlpha((0.2 * 255).round()),
        strokeColor: Colors.blue.withAlpha((0.5 * 255).round()),
        strokeWidth: 2,
      ),
    };

    // Add nearby stoppages within 200 meters
    for (var stoppage in widget.allStoppages) {
      // Skip the main stoppage itself
      if ((stoppage['latitude'] as double) == widget.latitude &&
          (stoppage['longitude'] as double) == widget.longitude) continue;

      double distance = Geolocator.distanceBetween(
        widget.latitude,
        widget.longitude,
        stoppage['latitude'] as double,
        stoppage['longitude'] as double,
      );
      print("Nearby: ${stoppage['name']}, distance: $distance"); // debug

      if (distance <= 200) {
        final nearbyMarkerIcon = await _getMarkerIcon(
          stoppage['approvalStatus'],
          stoppage['surveyStatus'],
        );

        markers.add(
          Marker(
            markerId: MarkerId('nearby_${stoppage['name']}'),
            position: LatLng(
                stoppage['latitude'] as double, stoppage['longitude'] as double),
            icon: nearbyMarkerIcon,
            infoWindow: InfoWindow(
              title: stoppage['name'],
              snippet: "Lat: ${widget.latitude.toStringAsFixed(6)}, "
                  "Long: ${widget.longitude.toStringAsFixed(6)}, "
                  "Radius: ${widget.radius.toStringAsFixed(0)} m",

              // snippet:
              // "Lat: ${(stoppage['latitude'] as double).toStringAsFixed(6)}, Long: ${(stoppage['longitude'] as double).toStringAsFixed(6)}\nDistance: ${distance.toStringAsFixed(1)} m",
            ),
          ),
        );

        // Add a radius circle around nearby stoppage
        circles.add(
          Circle(
            circleId: CircleId('radius_${stoppage['name']}'),
            center: LatLng(stoppage['latitude'] as double,
                stoppage['longitude'] as double),
            radius: widget.radius, // fixed 200m radius for nearby
            fillColor: Colors.red.withAlpha((0.2 * 255).round()),
            strokeColor: Colors.red.withAlpha((0.5 * 255).round()),
            strokeWidth: 2,
          ),
        );
      }
    }

    setState(() {
      _markers = markers;
      _circles = circles;
    });
  }



  /// Converts a Color to a Hue for the default marker

  Future<BitmapDescriptor> _getMarkerIcon(String? approvalStatus, String? surveyStatus) async {
    if ((approvalStatus ?? '').toLowerCase() == 'approved') {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
    } else if ((surveyStatus ?? '').toLowerCase() == 'surveyed') {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    } else if ((approvalStatus ?? '').toLowerCase() == 'pending' &&
        (surveyStatus ?? '').toLowerCase() == 'pending') {
      // Default Google marker approx size: 40x60 logical pixels
      // Divide by devicePixelRatio to compensate scaling
      // Use small size, PNG should also be small
      return await BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(48, 48)),
        'assets/images/map_pointer.png',
      );
    } else {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }
  }

  MapType _currentMapType = MapType.normal;

  void _toggleMapType() {
    setState(() {
      if (_currentMapType == MapType.normal) {
        _currentMapType = MapType.satellite;
      } else if (_currentMapType == MapType.satellite) {
        _currentMapType = MapType.hybrid;
      } else {
        _currentMapType = MapType.normal;
      }
    });
  }

  String _getMapTypeName() {
    switch (_currentMapType) {
      case MapType.normal:
        return "Normal";
      case MapType.satellite:
        return "Satellite";
      case MapType.hybrid:
        return "Hybrid";
      default:
        return "Map";
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00559D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis, // shortens long text
          maxLines: 2, // optional: allow 2 lines
          softWrap: true,
        ),

        actions: [
          TextButton.icon(
            onPressed: _toggleMapType,
            icon: const Icon(
              Icons.map,
              color: Colors.white,

            ),
            label: Text(
              _getMapTypeName(), // dynamic map type name
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: _initialPosition,
        markers: _markers,
        circles: _circles,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: true,
        zoomGesturesEnabled: true,
        mapType: _currentMapType,
        scrollGesturesEnabled: true,
        rotateGesturesEnabled: true,
        tiltGesturesEnabled: true,
        compassEnabled: true,
        trafficEnabled: false,
        buildingsEnabled: true,
        indoorViewEnabled: true,
        onMapCreated: (controller) {
          _mapController = controller;
          _mapController.showMarkerInfoWindow(const MarkerId('stoppage_marker'));
        },
      ),
    );
  }
}
