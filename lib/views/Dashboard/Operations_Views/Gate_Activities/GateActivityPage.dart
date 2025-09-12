import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';

import '../../../../services/network_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/GateActivity_Management_System/GateActivityViewModel.dart';
import 'GateActivityDetails.dart';


class GateActivityPage extends StatefulWidget {
  @override
  _GateActivityPageState createState() => _GateActivityPageState();
}

class _GateActivityPageState extends State<GateActivityPage> {
  TextEditingController _searchController = TextEditingController();
  TextEditingController _dateController = TextEditingController(
    text: DateTime.now().toIso8601String().split('T')[0],
  );
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _dateController = TextEditingController(
      text: DateTime.now().toIso8601String().split('T')[0],
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<GateActivityViewModel>(context, listen: false)
            .fetchVehicleData(date: _dateController.text);
      }
    });

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //
    //   Provider.of<GateActivityViewModel>(context, listen: false).fetchVehicleData();
    // });

  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Gate Activity", style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(20.0))),
        backgroundColor: Color(0xFF00559D), // Set AppBar color to blue
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white), // White back icon
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<GateActivityViewModel>(
        builder: (context, viewModel, child) {
          final vehicles = viewModel.vehicleData?.vehicles ?? [];
          List filteredVehicles = vehicles.where((vehicle) {
            return vehicle.bus
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());
          }).toList();

          // return Column(
          //   children: [
          //     // Search Bar inside a Card
          //     Card(
          //       margin: EdgeInsets.all(SizeConfig.margin(12.0)),
          //       child: Padding(
          //         padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0)),
          //         child: TextField(
          //           controller: _searchController,
          //           decoration: InputDecoration(
          //             hintText: "Search vehicle...",
          //             border: InputBorder.none,
          //             icon: Icon(Icons.search, color: Colors.grey),
          //           ),
          //           onChanged: (query) {
          //             setState(() {
          //               _searchQuery = query;
          //             });
          //           },
          //         ),
          //       ),
          //     ),
          //     Expanded(
          //       child: RefreshIndicator(
          //         onRefresh: () async {
          //           await viewModel.fetchVehicleData();
          //         },
          //         child: viewModel.isLoading
          //             ? Center(child: CircularProgressIndicator())
          //             : filteredVehicles.isEmpty
          //             ? ListView(
          //               physics: AlwaysScrollableScrollPhysics(),
          //               children: [
          //                 SizedBox(height: 200),
          //                 Center(child: Text("No vehicles found")),
          //               ],
          //             )
          //             //? Center(child: Text("No vehicles found"))
          //             : ListView.builder(
          //           itemCount: filteredVehicles.length,
          //           itemBuilder: (context, index) {
          //             return Card(
          //               margin: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12), vertical: SizeConfig.adaptiveHeight(6)),
          //               child: ListTile(
          //                 title: Text(filteredVehicles[index]),
          //                 trailing: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey),
          //                 onTap: () {
          //                   Navigator.push(
          //                     context,
          //                     MaterialPageRoute(
          //                       builder: (context) =>
          //                           GateActivityDetailsPage(vehicleNumber: filteredVehicles[index]),
          //                     ),
          //                   );
          //
          //                   Provider.of<GateActivityViewModel>(context,listen: false).fetchVehicleData();
          //
          //                 },
          //               ),
          //             );
          //           },
          //         ),
          //       ),
          //     ),
          //   ],
          // );
          return Column(
            children: [
              // Search and Date Picker Row
              Row(
                children: [
                  // Search Field
                  Expanded(
                    child: Card(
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
                  ),
                  SizedBox(width: SizeConfig.adaptiveWidth(10.0)),
                  // Date Picker Field
                  Expanded(
                    child: Card(
                      margin: EdgeInsets.all(SizeConfig.margin(12.0)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0)),
                        child: TextField(
                          controller: _dateController,
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: "Select date",
                            border: InputBorder.none,
                            icon: Icon(Icons.calendar_today, color: Color(0xFF00559D)),
                          ),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              setState(() {
                                _dateController.text = pickedDate.toIso8601String().split('T')[0];
                              });
                              Provider.of<GateActivityViewModel>(context, listen: false)
                                  .fetchVehicleData(date: _dateController.text);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Vehicle List
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    String today = DateTime.now().toIso8601String().split('T')[0];
                    // _dateController.text = today;
                    // await viewModel.fetchVehicleData(date: _dateController.text);
                    // await viewModel.fetchVehicleData(date: today);
                    setState(() {
                    _dateController.text = today;
                    _searchQuery = '';
                    _searchController.clear();
                    });

                    await viewModel.fetchVehicleData(date: today);
                  },
                  child: viewModel.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : filteredVehicles.isEmpty
                      ? ListView(
                    physics: AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: SizeConfig.adaptiveHeight(200)),
                      Center(child: Text(viewModel.vehicleData?.message ?? "No Allotted or Out Sheded buses found for today.")),
                    ],
                  )
                  //     : ListView.builder(
                  //   itemCount: filteredVehicles.length,
                  //   itemBuilder: (context, index) {
                  //     return Card(
                  //       margin: EdgeInsets.symmetric(
                  //         horizontal: SizeConfig.adaptiveWidth(12),
                  //         vertical: SizeConfig.adaptiveHeight(6),
                  //       ),
                  //       child: ListTile(
                  //         title: Text(filteredVehicles[index]),
                  //         trailing: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey),
                  //         onTap: () {
                  //           Navigator.push(
                  //             context,
                  //             MaterialPageRoute(
                  //               builder: (context) => GateActivityDetailsPage(
                  //                 vehicleNumber: filteredVehicles[index],
                  //                 operationDate: _dateController.text,
                  //               ),
                  //             ),
                  //           );
                  //
                  //           Provider.of<GateActivityViewModel>(context, listen: false)
                  //               .fetchVehicleData(date: _dateController.text);
                  //         },
                  //       ),
                  //     );
                  //   },
                  // ),
                  :ListView.builder(
                    itemCount: filteredVehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = filteredVehicles[index];
                      return Card(
                        margin: EdgeInsets.symmetric(
                          horizontal: SizeConfig.adaptiveWidth(12),
                          vertical: SizeConfig.adaptiveHeight(6),
                        ),
                        child: ListTile(
                          leading: Icon(
                            Icons.directions_bus_filled_outlined,
                            color: Colors.blue,
                            size: SizeConfig.adaptiveFontSize(28.0),
                          ),
                          //SizedBox(width: SizeConfig.adaptiveWidth(12.0)),
                          title: Text(vehicle.bus,
                            style: TextStyle(
                              color: Colors.blueGrey.shade900, // Or any other color
                              fontSize: SizeConfig.adaptiveFontSize(16),                // Adjust font size as needed
                              fontWeight: FontWeight.w600, // Optional: makes text semi-bold
                            ),
                          ),
                          subtitle: Padding(
                            padding: EdgeInsets.only(top: SizeConfig.adaptiveWidth(8)),
                            // child: Row(
                            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            //   children: [
                            //     // Status badge
                            //     Container(
                            //       padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(8), vertical: SizeConfig.adaptiveHeight(4)),
                            //       decoration: BoxDecoration(
                            //         // color: Colors.blue.shade100,
                            //         color: vehicle.status.toLowerCase() == 'Alloted'
                            //             ? Colors.teal.shade100
                            //             : Colors.blueGrey.shade100,
                            //         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                            //       ),
                            //       child: Text(
                            //         vehicle.status,
                            //         style: TextStyle(
                            //           color: Colors.teal.shade900,
                            //           fontWeight: FontWeight.bold,
                            //           fontSize: SizeConfig.adaptiveFontSize(12),
                            //         ),
                            //       ),
                            //     ),
                            //     SizedBox(height: SizeConfig.adaptiveHeight(4)), // space between status and shift
                            //     Container(
                            //       padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(8), vertical: SizeConfig.adaptiveHeight(4)),
                            //       decoration: BoxDecoration(
                            //         color: vehicle.shift.toLowerCase() == 'Evening'
                            //             ? Colors.red.shade100
                            //             : Colors.green.shade100,
                            //         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                            //       ),
                            //       child: Text(
                            //         "Shift: ${vehicle.shift}", // assuming vehicle.shift is available
                            //         style: TextStyle(
                            //           color: Colors.green.shade900,
                            //           fontWeight: FontWeight.bold,
                            //           fontSize: SizeConfig.adaptiveFontSize(12),
                            //         ),
                            //       ),
                            //     ),
                            //
                            //
                            //     // Operation date
                            //     Text(
                            //       vehicle.operationDate,
                            //       style: TextStyle(
                            //         fontSize: SizeConfig.adaptiveFontSize(12),
                            //         color: Colors.teal,
                            //       ),
                            //     ),
                            //   ],
                            // ),
                            // child: Row(
                            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            //   crossAxisAlignment: CrossAxisAlignment.start,
                            //   children: [
                            //     // LEFT SIDE: Duty Name + Shift
                            //     Column(
                            //       crossAxisAlignment: CrossAxisAlignment.start,
                            //       children: [
                            //         // Duty Name
                            //         Container(
                            //           padding: EdgeInsets.symmetric(
                            //               horizontal: SizeConfig.adaptiveWidth(8),
                            //               vertical: SizeConfig.adaptiveHeight(4)),
                            //           decoration: BoxDecoration(
                            //             color: Colors.indigo.shade100,
                            //             borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                            //           ),
                            //           child: Text(
                            //             "Duty Name: ${vehicle.DutyName}",
                            //             style: TextStyle(
                            //               color: Colors.indigo.shade900,
                            //               fontWeight: FontWeight.bold,
                            //               fontSize: SizeConfig.adaptiveFontSize(12),
                            //             ),
                            //           ),
                            //         ),
                            //         SizedBox(height: SizeConfig.adaptiveHeight(4)),
                            //
                            //         // Shift badge
                            //         Container(
                            //           padding: EdgeInsets.symmetric(
                            //               horizontal: SizeConfig.adaptiveWidth(8),
                            //               vertical: SizeConfig.adaptiveHeight(4)),
                            //           decoration: BoxDecoration(
                            //             color: vehicle.shift.toLowerCase() == 'Evening'
                            //                 ? Colors.red.shade100
                            //                 : Colors.green.shade100,
                            //             borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                            //           ),
                            //           child: Text(
                            //             "Shift: ${vehicle.shift}",
                            //             style: TextStyle(
                            //               color: Colors.green.shade900,
                            //               fontWeight: FontWeight.bold,
                            //               fontSize: SizeConfig.adaptiveFontSize(12),
                            //             ),
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //
                            //     // RIGHT SIDE: Operation Date + Status
                            //     Column(
                            //       crossAxisAlignment: CrossAxisAlignment.end,
                            //       children: [
                            //         // Operation Date
                            //         Container(
                            //           padding: EdgeInsets.symmetric(
                            //               horizontal: SizeConfig.adaptiveWidth(8),
                            //               vertical: SizeConfig.adaptiveHeight(4)),
                            //           decoration: BoxDecoration(
                            //             color: Colors.orange.shade100,
                            //             borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                            //           ),
                            //           child: Text(
                            //             "Date: ${vehicle.operationDate}",
                            //             style: TextStyle(
                            //               color: Colors.orange.shade900,
                            //               fontWeight: FontWeight.bold,
                            //               fontSize: SizeConfig.adaptiveFontSize(12),
                            //             ),
                            //           ),
                            //         ),
                            //         SizedBox(height: SizeConfig.adaptiveHeight(4)),
                            //
                            //         // Status badge
                            //         Container(
                            //           padding: EdgeInsets.symmetric(
                            //               horizontal: SizeConfig.adaptiveWidth(8),
                            //               vertical: SizeConfig.adaptiveHeight(4)),
                            //           decoration: BoxDecoration(
                            //             color: vehicle.status.toLowerCase() == 'Alloted'
                            //                 ? Colors.teal.shade100
                            //                 : Colors.blueGrey.shade100,
                            //             borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                            //           ),
                            //           child: Text(
                            //             "Status: ${vehicle.status}",
                            //             style: TextStyle(
                            //               color: Colors.teal.shade900,
                            //               fontWeight: FontWeight.bold,
                            //               fontSize: SizeConfig.adaptiveFontSize(12),
                            //             ),
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ],
                            // ),

                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // LEFT SIDE: Duty Name + Shift
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Duty Name badge
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: SizeConfig.adaptiveWidth(8),
                                          vertical: SizeConfig.adaptiveHeight(4),
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.indigo.shade100,
                                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                                        ),
                                        child: Text(
                                          "Duty Name: ${vehicle.DutyName}",
                                          style: TextStyle(
                                            color: Colors.indigo.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: SizeConfig.adaptiveFontSize(12),
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                      SizedBox(height: SizeConfig.adaptiveHeight(4)),

                                      // Shift badge
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: SizeConfig.adaptiveWidth(8),
                                          vertical: SizeConfig.adaptiveHeight(4),
                                        ),
                                        decoration: BoxDecoration(
                                          color: vehicle.shift.toLowerCase() == 'evening'
                                              ? Colors.red.shade100
                                              : Colors.green.shade100,
                                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                                        ),
                                        child: Text(
                                          "Shift: ${vehicle.shift}",
                                          style: TextStyle(
                                            color: Colors.green.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: SizeConfig.adaptiveFontSize(12),
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(width: SizeConfig.adaptiveWidth(8)),

                                // RIGHT SIDE: Operation Date + Status
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      // Operation Date badge
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: SizeConfig.adaptiveWidth(8),
                                          vertical: SizeConfig.adaptiveHeight(4),
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade100,
                                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                                        ),
                                        child: Text(
                                          "Date: ${vehicle.operationDate}",
                                          style: TextStyle(
                                            color: Colors.orange.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: SizeConfig.adaptiveFontSize(12),
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                      SizedBox(height: SizeConfig.adaptiveHeight(4)),

                                      // Status badge
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: SizeConfig.adaptiveWidth(8),
                                          vertical: SizeConfig.adaptiveHeight(4),
                                        ),
                                        decoration: BoxDecoration(
                                          color: vehicle.status.toLowerCase() == 'alloted'
                                              ? Colors.teal.shade100
                                              : Colors.blueGrey.shade100,
                                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                                        ),
                                        child: Text(
                                          "Status: ${vehicle.status}",
                                          style: TextStyle(
                                            color: Colors.teal.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: SizeConfig.adaptiveFontSize(12),
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),


                          ),
                          trailing: Icon(Icons.arrow_forward_ios_rounded, color: Colors.blueGrey),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GateActivityDetailsPage(
                                  vehicleNumber: vehicle.bus,
                                  operationDate: _dateController.text,
                                ),
                              ),
                            );

                            Provider.of<GateActivityViewModel>(context, listen: false)
                                .fetchVehicleData(date: _dateController.text);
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
