import 'package:custom_info_window/custom_info_window.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';

import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model_old.dart';
import '../../../../widgets/stoppage_Planner_widgets/StreetViewScreen.dart';
import '../../../../widgets/stoppage_Planner_widgets/location_search_bar_old.dart';
import 'SaveLocationPageNew.dart';
// import 'SaveLocationPage.dart';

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
  late CustomInfoWindowController _customInfoWindowController;
  // double _infoWindowWidth = SizeConfig.adaptiveWidth(300); // minimal start width
  // double _infoWindowHeight = SizeConfig.adaptiveHeight(330); // minimal start height
  late double _infoWindowWidth;
  late double _infoWindowHeight;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final GlobalKey locationSearchBarKey = GlobalKey();


  LatLng? _selectedMarker;

  bool _showPOI = false;
  double _searchRange = 200;



  @override
  void initState() {
    super.initState();
    _infoWindowWidth = SizeConfig.screenWidth * 0.80; // 80% of screen width
    _infoWindowHeight = SizeConfig.screenHeight * 0.4; // 35% of screen height
    _customInfoWindowController = CustomInfoWindowController();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);

    Future.microtask(() =>
        Provider.of<MapViewModel>(context, listen: false).fetchCurrentLocation());
  }

  @override
  void dispose() {
    _customInfoWindowController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onLocationSelected(LatLng latLng, String address, id) {
    final vm = context.read<MapViewModel>();
    vm.goToSearchLocation(latLng);

    (locationSearchBarKey.currentState as dynamic)?.hideOverlay();  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF00559D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios, // iPhone-style back icon
            color: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Stoppage Planner",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        // centerTitle: true, // optional: center the title like iOS
      ),
      body: Consumer<MapViewModel>(
        builder: (context, vm, _) {
          final location = vm.currentLocation;
          if (location == null) {
            return const Center(child: CircularProgressIndicator());
          }

          // Re-add info window immediately when mode changes
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_customInfoWindowController.addInfoWindow != null) {
              _customInfoWindowController.addInfoWindow!(
                _buildInfoWindow(vm, LatLng(location.latitude, location.longitude)),
                LatLng(location.latitude, location.longitude),
              );
            }
          });

          return Stack(
            children: [
              GoogleMap(
                onMapCreated: (controller) {
                  vm.onMapCreated(controller);
                  _customInfoWindowController.googleMapController = controller;
                },
                initialCameraPosition: CameraPosition(
                  target: LatLng(location.latitude, location.longitude),
                  zoom: 16,
                ),
                markers: {
                  ...vm.markers,
                  ...vm.polygonHandles,
                }.map((m) {
                  return m.copyWith(
                    onTapParam: () {
                      _fadeController.forward(from: 0);
                      _customInfoWindowController.addInfoWindow!(
                        _buildInfoWindow(vm, m.position),
                        m.position,
                      );
                    },
                  );
                }).toSet(),
                polygons: vm.polygons,
                circles: vm.circles,
                myLocationEnabled: true,
                onCameraMove: (position) {
                  _customInfoWindowController.onCameraMove!();
                },
              ),
              Positioned(
                top: SizeConfig.adaptiveHeight(50),
                left: SizeConfig.adaptiveWidth(10),
                right: SizeConfig.adaptiveWidth(10),
                child: LocationSearchBar( key: locationSearchBarKey, onLocationSelected: _onLocationSelected),
              ),
              CustomInfoWindow(
                controller: _customInfoWindowController,
                height: _infoWindowHeight,
                width: _infoWindowWidth,
                offset: SizeConfig.adaptiveHeight(20),
              ),

              ///nearby stoppage checkbox at bottom
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: SizeConfig.adaptiveHeight(80),
                    left: SizeConfig.adaptiveWidth(12),
                    right: SizeConfig.adaptiveWidth(12),
                  ),
                  child: Material(
                    elevation: 6,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: SizeConfig.adaptiveHeight(10),
                        horizontal: SizeConfig.adaptiveWidth(10),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // POI Checkbox with animated icon
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  setState(() {
                                    _showPOI = !_showPOI;
                                  });

                                  final vm = context.read<MapViewModel>();
                                  vm.clearNearbyMarkers();

                                  if (_showPOI) {
                                    if (vm.searchMode == 'database' && vm.currentLocation != null) {
                                      await vm.fetchNearbyStoppagesFromDB(vm.currentLocation!,
                                          searchRange: _searchRange, onSuccess: (nearbyList) {
                                            print("Nearby DB stoppages: ${nearbyList.length}");
                                          });
                                    } else if (vm.searchMode == 'google' && vm.currentLocation != null) {
                                      await vm.fetchNearbyPOIsFromGoogle(vm.currentLocation!,
                                          radius: _searchRange.toInt());
                                    }
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: SizeConfig.adaptiveWidth(24),
                                  height: SizeConfig.adaptiveHeight(24),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: _showPOI
                                        ? LinearGradient(colors: [Colors.greenAccent, Colors.green])
                                        : LinearGradient(colors: [Colors.grey.shade300, Colors.grey.shade400]),
                                    boxShadow: _showPOI
                                        ? [
                                      BoxShadow(
                                        color: Colors.green.withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                        : [],
                                  ),
                                  child: _showPOI
                                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                                      : const Icon(Icons.close, color: Colors.white, size: 20),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                "Show POI locations",
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Search Range Slider with animated thumb
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Search Range: ${_searchRange.toInt()} m",
                                style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: Colors.white,
                                  inactiveTrackColor: Colors.white54,
                                  thumbColor: Colors.white,
                                  overlayColor: Colors.white24,
                                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
                                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                                ),
                                child: Slider(
                                  min: 200,
                                  max: 1000,
                                  divisions: 8,
                                  value: _searchRange.clamp(200, 1000),
                                  label: "${_searchRange.toInt()} m",
                                  onChanged: (val) {
                                    setState(() {
                                      _searchRange = val;
                                    });

                                    final vm = context.read<MapViewModel>();
                                    vm.clearNearbyMarkers();

                                    if (_showPOI && vm.currentLocation != null) {
                                      if (vm.searchMode == 'database') {
                                        vm.fetchNearbyStoppagesFromDB(vm.currentLocation!,
                                            searchRange: _searchRange, onSuccess: (nearbyList) {});
                                      } else if (vm.searchMode == 'google') {
                                        vm.fetchNearbyPOIsFromGoogle(vm.currentLocation!,
                                            radius: _searchRange.toInt());
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Floating Street View button
              Positioned(
                top: SizeConfig.adaptiveHeight(120),
                right: SizeConfig.adaptiveWidth(10),
                child: FloatingActionButton(
                  onPressed: () {
                    final vm = context.read<MapViewModel>();
                    LatLng? target = vm.currentLocation != null
                        ? LatLng(vm.currentLocation!.latitude, vm.currentLocation!.longitude)
                        : null;

                    if (target == null) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StreetViewScreen(
                          latitude: target.latitude,
                          longitude: target.longitude,
                        ),
                      ),
                    );
                  },
                  child: const Icon(Icons.streetview_rounded),
                ),
              ),

            ],
          );
        },
      ),
    );
  }




  Widget _buildInfoWindow(MapViewModel vm, LatLng position) {
    return MeasureSize(
        onChange: (size) {
          if (size != null) {
            setState(() {
              _infoWindowWidth = size.width;
              _infoWindowHeight = size.height;
            });
          }
        },
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _fadeAnimation,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: SizeConfig.screenHeight * 0.5, // Max 50% of screen height
                maxWidth: SizeConfig.screenWidth * 0.85,  // Max 85% of screen width
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        // Main info window container
                        Container(
                          padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.white, const Color(0xfff0f0f0)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(16)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: SizeConfig.adaptiveWidth(12),
                                offset: Offset(0, SizeConfig.adaptiveHeight(6)),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title
                              Text(
                                vm.currentLocation?.name ?? "Location",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: SizeConfig.adaptiveFontSize(16),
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
                                      vm.currentLocation?.address ?? "Your current location",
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

                              // Radius input + slider
                              StatefulBuilder(
                                builder: (context, setStateSlider) {
                                  final isEnabled = vm.isCircleMode;
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextField(
                                        keyboardType: TextInputType.number,
                                        enabled: isEnabled,
                                        decoration: InputDecoration(
                                          labelText: "Radius (m)",
                                          contentPadding: EdgeInsets.symmetric(
                                            vertical: SizeConfig.adaptiveHeight(8),
                                            horizontal: SizeConfig.adaptiveWidth(8),
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8)),
                                          ),
                                        ),
                                        controller: TextEditingController(text: vm.radius.toInt().toString()),
                                        onSubmitted: isEnabled
                                            ? (value) {
                                          double? newRadius = double.tryParse(value);
                                          if (newRadius != null) {
                                            vm.updateRadius(newRadius);
                                            setStateSlider(() {});
                                          }
                                        }
                                            : null,
                                      ),
                                      SizedBox(height: SizeConfig.adaptiveHeight(8)),
                                      Slider(
                                        value: vm.radius,
                                        min: 10,
                                        max: 500,
                                        divisions: 49,
                                        label: vm.radius.toInt().toString(),
                                        onChanged: isEnabled
                                            ? (value) {
                                          setStateSlider(() {});
                                          vm.updateRadius(value);
                                        }
                                            : null,
                                      ),
                                      SizedBox(height: SizeConfig.adaptiveHeight(12)),
                                    ],
                                  );
                                },
                              ),

                              // 2x2 buttons
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final buttonWidth = (constraints.maxWidth - SizeConfig.adaptiveWidth(8)) / 2;
                                  return Wrap(
                                    spacing: SizeConfig.adaptiveWidth(8),
                                    runSpacing: SizeConfig.adaptiveHeight(8),
                                    children: [
                                      _animatedButton("Circle", Colors.deepPurple, Icons.circle, buttonWidth, vm.showCircle),
                                      _animatedButton("Polygon", Colors.red, Icons.polyline_rounded, buttonWidth, vm.showPolygon),

                                      _animatedButton(
                                        context.read<MapViewModel>().searchMode == 'database' ? "Edit" : "Save", // <-- conditional text
                                        Colors.orange,
                                        context.read<MapViewModel>().searchMode == 'database' ? Icons.edit : Icons.save, // <-- conditional icon
                                        buttonWidth,
                                            () {
                                          final vm = context.read<MapViewModel>();

                                          // Determine actual shape type and data
                                          String shapeType;
                                          double? radius;
                                          List<LatLng>? polygonPoints;

                                          if (vm.isCircleMode) {
                                            shapeType = "Circle";
                                            radius = vm.radius;
                                            polygonPoints = null;
                                          } else if (vm.polygonPoints.isNotEmpty) {
                                            shapeType = "Polygon";
                                            polygonPoints = List<LatLng>.from(vm.polygonPoints);
                                            radius = null;
                                          } else {
                                            shapeType = "None"; // No shape selected
                                            radius = null;
                                            polygonPoints = null;
                                          }

                                          // Navigator.push(
                                          //   context,
                                          //   MaterialPageRoute(
                                          //     builder: (_) => SaveLocationPageNew(
                                          //       // location: vm.currentLocation!,
                                          //       isDatabaseLocation: vm.searchMode == 'database',
                                          //       shapeType: shapeType,
                                          //       radius: radius,
                                          //       polygonPoints: polygonPoints,
                                          //     ),
                                          //   ),
                                          // );
                                        },
                                      ),

                                      _animatedButton("Lock", Colors.blue, Icons.lock, buttonWidth, () {}),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        // Close button
                        Positioned(
                          top: SizeConfig.adaptiveHeight(8),
                          right: SizeConfig.adaptiveWidth(8),
                          child: GestureDetector(
                            onTap: () {
                              _fadeController.reverse(from: 1).then((_) {
                                _customInfoWindowController.hideInfoWindow!();
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black26,
                              ),
                              padding: EdgeInsets.all(SizeConfig.adaptiveWidth(4)),
                              child: Icon(
                                Icons.close,
                                size: SizeConfig.adaptiveWidth(18),
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                      ],
                    ),

                    // Downward arrow
                    Container(
                      alignment: Alignment.bottomCenter,
                      margin: EdgeInsets.only(top: SizeConfig.adaptiveHeight(8)),
                      child: CustomPaint(
                        size: Size(SizeConfig.adaptiveWidth(20), SizeConfig.adaptiveHeight(10)),
                        painter: _TrianglePainter(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    );
    }


  Widget _animatedButton(String text, Color color, IconData icon, double width,
      VoidCallback onTap) {
    return SizedBox(
      width: width,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: SizeConfig.adaptiveWidth(16),color: Colors.white),
        label: Text(text,
            style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14),color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8))),
          padding: EdgeInsets.symmetric(
              vertical: SizeConfig.adaptiveHeight(10),
              horizontal: SizeConfig.adaptiveWidth(8)),
          elevation: 4,
          shadowColor: Colors.black26,
        ),
      ),
    );
  }
}

// Custom triangle painter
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