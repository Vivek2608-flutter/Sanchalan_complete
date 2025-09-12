import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../Utils/size_config.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Fueling_Activity/FuelingActivityViewModel.dart';
import 'FuelingActivityDetailsPage.dart';

class FuelingActivityPage extends StatefulWidget {
  @override
  _FuelingActivityPageState createState() => _FuelingActivityPageState();
}

class _FuelingActivityPageState extends State<FuelingActivityPage> {
  TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance?.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<FuelingActivityViewModel>(context, listen: false)
            .fetchVehicleData("vehicle");
      }
    });
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<NetworkService>(context, listen: false).initialize(context);
    // });
  }


  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Fueling Activity", style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(20.0))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<FuelingActivityViewModel>(
        builder: (context, viewModel, child) {
          final filteredVehicles = viewModel.vehicleList
              .where((vehicle) => vehicle.registration
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()))
              .toList();

          return Column(
            children: [
              // Search Bar
              Card(
                margin: EdgeInsets.all(SizeConfig.margin(12.0)),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0)),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: "Search vehicle...",
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: Color(0xFF00559D)),
                    ),
                    onChanged: (query) {
                      setState(() {
                        _searchQuery = query;
                      });
                    },
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await viewModel.fetchVehicleData("vehicle");
                  },
                  child: viewModel.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : filteredVehicles.isEmpty
                      ? Center(child: Text("No vehicles found"))
                      : ListView.builder(
                    itemCount: filteredVehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = filteredVehicles[index];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12.0), vertical: SizeConfig.adaptiveHeight(6.0)),
                        child: ListTile(
                          title: Text(vehicle.registration,
                              style: TextStyle(
                                  fontSize: SizeConfig.adaptiveFontSize(16.0), fontWeight: FontWeight.bold)),
                          trailing:
                          Icon(Icons.directions_bus_filled_outlined, color: Colors.blueAccent),
                          onTap: () {
                            if (vehicle != null) {
                              final viewModel = Provider.of<FuelingActivityViewModel>(context, listen: false);

                              // Clear previous data
                              viewModel.clearFormFields();

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FuelingActivityDetailPage(vehicleDetails: vehicle.toJson()),
                                ),
                              );
                            } else {
                              print("Error: Vehicle data is null.");
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}


