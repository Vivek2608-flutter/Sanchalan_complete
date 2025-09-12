import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../Utils/size_config.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/map_view_model.dart';

class POISearchWidget extends StatefulWidget {
  const POISearchWidget({super.key});

  @override
  State<POISearchWidget> createState() => _POISearchWidgetState();
}

class _POISearchWidgetState extends State<POISearchWidget> {
  bool _showPOI = false;
  double _searchRange = 200; // default range

  @override
  Widget build(BuildContext context) {
    final vm = context.read<MapViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // POI Toggle Row
        Row(
          children: [
            GestureDetector(
              onTap: () async {
                setState(() {
                  _showPOI = !_showPOI;
                });

                vm.clearNearbyMarkers();

                if (_showPOI && vm.currentLocation != null) {
                  if (vm.searchMode == 'database') {
                    await vm.fetchNearbyStoppagesFromDB(vm.currentLocation!,
                        searchRange: _searchRange, onSuccess: (nearbyList) {});
                  } else if (vm.searchMode == 'google') {
                    await vm.fetchNearbyPOIsFromGoogle(vm.currentLocation!,
                        radius: _searchRange.toInt());
                  }
                }
              },
              child: Container(
                width: SizeConfig.adaptiveWidth(24),
                height: SizeConfig.adaptiveHeight(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _showPOI ? Colors.green : Colors.grey.shade400,
                ),
                child: Icon(
                  _showPOI ? Icons.check : Icons.close,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "Show POI locations",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),

        SizedBox(height: SizeConfig.adaptiveHeight(12)),

        // Search Range Slider
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Search Range: ${_searchRange.toInt()} m"),
            Slider(
              min: 200,
              max: 1000,
              divisions: 8,
              value: _searchRange.clamp(200, 1000),
              label: "${_searchRange.toInt()} m",
              onChanged: (val) async {
                setState(() {
                  _searchRange = val;
                });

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
          ],
        ),
      ],
    );
  }
}
