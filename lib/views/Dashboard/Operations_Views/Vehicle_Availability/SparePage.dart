// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../Utils/size_config.dart';
// import '../../../../view_models/Dashboard/Opeartions_ViewModel/Vehicle_Availability/SpareViewModel.dart';
// import 'AddSpareVehicle.dart';
//
// class SpareVehiclePage extends StatefulWidget {
//   @override
//   _SpareVehiclePageState createState() => _SpareVehiclePageState();
// }
//
// class _SpareVehiclePageState extends State<SpareVehiclePage> {
//   final TextEditingController _dateController = TextEditingController(
//     text: DateTime.now().toIso8601String().split('T')[0],
//   );
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _fetchData();
//
//     });
//   }
//
//   // void _fetchData() {
//   //   Provider.of<SpareViewModel>(context, listen: false)
//   //       .initialize(date: _dateController.text);
//   // }
//
//   void _fetchData() {
//     final viewModel = Provider.of<SpareViewModel>(context, listen: false);
//     final date = _dateController.text;
//
//     viewModel.initialize(date: date);
//     viewModel.fetchSpareDetails(date);
//   }
//
//
//   Future<void> _selectDate() async {
//     DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.tryParse(_dateController.text) ?? DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//
//     if (picked != null) {
//       setState(() {
//         _dateController.text = picked.toIso8601String().split('T')[0];
//       });
//       _fetchData();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     SizeConfig.init(context);
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(
//             Icons.arrow_back_ios, // iPhone-style back icon
//             color: Colors.white,
//             size: SizeConfig.adaptiveIconSize(20),
//           ),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               "Vehicle Availability",
//               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(20), color: Colors.white),
//             ),
//             GestureDetector(
//               onTap: _selectDate,
//               child: Row(
//                 children: [
//                   Icon(Icons.calendar_today,
//                       size: SizeConfig.adaptiveIconSize(16), color: Colors.white),
//                   SizedBox(width: SizeConfig.adaptiveWidth(6)),
//                   Text(
//                     _dateController.text,
//                     style: TextStyle(
//                         fontSize: SizeConfig.adaptiveFontSize(12),
//                         color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh, color: Colors.white),
//             onPressed: _fetchData,
//           ),
//         ],
//       ),
//       body: Consumer<SpareViewModel>(
//         builder: (context, viewModel, child) {
//           return SingleChildScrollView(
//             padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildVehicleCards(viewModel), // ✅ Always show this
//                 SizedBox(height: SizeConfig.adaptiveHeight(20)),
//
//                 if (viewModel.isLoading)
//                   Center(child: CircularProgressIndicator())
//                 else if (viewModel.errorMessage != null)
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       SizedBox(height: SizeConfig.adaptiveHeight(8)),
//                       Text(
//                         viewModel.errorMessage!,
//                         style: TextStyle(
//                           fontSize: SizeConfig.adaptiveFontSize(13),
//                           color: Colors.red,
//                         ),
//                       ),
//                       SizedBox(height: SizeConfig.adaptiveHeight(10)),
//                       ElevatedButton(
//                         onPressed: _fetchData,
//                         child: Text("Retry"),
//                       ),
//                     ],
//                   )
//                 else if (viewModel.spareDetails.isEmpty)
//                     Padding(
//                       padding: EdgeInsets.only(top: SizeConfig.adaptiveHeight(8)),
//                       child: Text(
//                         "No spare details available for today.",
//                         style: TextStyle(
//                           color: Colors.grey[600],
//                           fontSize: SizeConfig.adaptiveFontSize(13),
//                         ),
//                       ),
//                     )
//                   else
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Spare Details",
//                           style: TextStyle(
//                             fontSize: SizeConfig.adaptiveFontSize(16),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: SizeConfig.adaptiveHeight(10)),
//                         _buildSpareDetailsTable(viewModel.spareDetails),
//                       ],
//                     ),
//               ],
//             ),
//           );
//         },
//       ),
//
//
//       floatingActionButton: FloatingActionButton(
//         onPressed: () async {
//           final spareMap = Provider.of<SpareViewModel>(context, listen: false).spareData?.spareByShift ?? {};
//
//           final List<Map<String, String>> spareVehiclesWithShift = [];
//
//           spareMap.forEach((shift, data) {
//             if (data.vehicles != null && data.vehicles!.isNotEmpty) {
//               for (var vehicle in data.vehicles!) {
//                 spareVehiclesWithShift.add({
//                   "vehicle": vehicle,
//                   "shift": shift,
//                 });
//               }
//             }
//           });
//
//           if (spareVehiclesWithShift.isNotEmpty) {
//             final result = await Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => AddSpareVehicle(
//                   spareList: spareVehiclesWithShift,
//                   // selectedDate: _dateController.text, // ✅ Pass current selected date
//                 ),
//               ),
//             );
//
//             if (result == true) {
//               _fetchData(); // ✅ Refresh data
//             }
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text("No spare vehicle data available")),
//             );
//           }
//         },
//         backgroundColor: Colors.blue,
//         child: Icon(Icons.add, color: Colors.white),
//         tooltip: 'Add Spare Detail',
//       ),
//
//     );
//   }
//
//   Widget _buildVehicleCards(SpareViewModel viewModel) {
//     final fleetCount = viewModel.fleetData?.fleetCount ?? 0;
//     final outshedded = viewModel.outsheddedData?.outsheddedByShift ?? {};
//     final inshedded = viewModel.outsheddedData?.insheddedByShift ?? {};
//     final spare = viewModel.spareData?.spareByShift ?? {};
//     final spareTotal = viewModel.spareData?.totalCount ?? 0;
//
//     return Row(
//       children: [
//         Expanded(
//           child: GestureDetector(
//             onTap: () => _showVehicleListBottomSheet(context, "On Duty", {
//               "Outshedded": outshedded,
//               "Inshedded": inshedded,
//             }),
//             child: _buildCard(
//               title: "On Duty",
//               color: Colors.blue.shade50,
//               icon: Icons.directions_bus,
//               iconColor: Colors.blue,
//               sections: [
//                 _buildSection("Total Fleet", fleetCount.toString()),
//                 _buildShiftCompact("Outshedded", outshedded),
//                 _buildShiftCompact("Inshedded", inshedded),
//               ],
//             ),
//           ),
//         ),
//         SizedBox(width: SizeConfig.adaptiveWidth(12)),
//         Expanded(
//           child: GestureDetector(
//             onTap: () =>
//                 _showVehicleListBottomSheet(context, "Spare", {"By Shift": spare}),
//             child: _buildCard(
//               title: "Spare",
//               color: Colors.green.shade50,
//               icon: Icons.build,
//               iconColor: Colors.green,
//               sections: [
//                 _buildSection("Total Spare", spareTotal.toString()),
//                 _buildShiftCompact("By Shift", spare),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildCard({
//     required String title,
//     required Color color,
//     required IconData icon,
//     required Color iconColor,
//     required List<Widget> sections,
//   }) {
//     return Card(
//       color: color,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 2,
//       child: Padding(
//         padding: EdgeInsets.all(SizeConfig.adaptiveWidth(10)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(icon, color: iconColor, size: SizeConfig.adaptiveIconSize(20)),
//                 SizedBox(width: SizeConfig.adaptiveWidth(6)),
//                 Text(title,
//                     style: TextStyle(
//                       fontSize: SizeConfig.adaptiveFontSize(14),
//                       fontWeight: FontWeight.bold,
//                     )),
//               ],
//             ),
//             Divider(),
//             ...sections,
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSection(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label,
//               style: TextStyle(fontWeight: FontWeight.w500, fontSize: SizeConfig.adaptiveFontSize(12))),
//           Text(value, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(12))),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildShiftCompact(String label, Map<String, dynamic> shiftMap) {
//     if (shiftMap.isEmpty) {
//       return Padding(
//         padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(2)),
//         child: Text("No $label data",
//             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(11), color: Colors.grey)),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: shiftMap.entries.map((entry) {
//         final shift = entry.key;
//         final count = entry.value.count ?? 0;
//
//         return Padding(
//           padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(2)),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text("$label - $shift",
//                   style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(11))),
//               Text("$count", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(11))),
//             ],
//           ),
//         );
//       }).toList(),
//     );
//   }
//
//   Widget _buildSpareDetailsTable(List<Map<String, dynamic>> spareDetails) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: DataTable(
//         columnSpacing: SizeConfig.adaptiveWidth(20),
//         columns: const [
//           DataColumn(label: Text("ID")),
//           DataColumn(label: Text("Vehicle")),
//           DataColumn(label: Text("Status")),
//           DataColumn(label: Text("Shift")),
//           DataColumn(label: Text("Action")),
//         ],
//         rows: spareDetails.map((item) {
//           return DataRow(
//             cells: [
//               DataCell(Text(item['id'].toString())),
//               DataCell(Text(item['vehicle'] ?? '')),
//               DataCell(Text(item['status'] ?? '')),
//               DataCell(Text(item['shift'] ?? '')),
//               DataCell(
//                   PopupMenuButton<String>(
//                     onSelected: (String value) async {
//                       if (value == 'edit') {
//                         _openEditBottomSheet(vehicle); // bottom sheet for editing
//                       } else if (value == 'delete') {
//                         await _deleteVehicle(vehicle);
//                       }
//                     },
//                     itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
//                       PopupMenuItem<String>(
//                         value: 'edit',
//                         child: Row(
//                           children: const [
//                             Icon(Icons.edit, size: 18),
//                             SizedBox(width: 8),
//                             Text('Edit'),
//                           ],
//                         ),
//                       ),
//                       PopupMenuItem<String>(
//                         value: 'delete',
//                         child: Row(
//                           children: const [
//                             Icon(Icons.delete, size: 18, color: Colors.red),
//                             SizedBox(width: 8),
//                             Text('Delete'),
//                           ],
//                         ),
//                       ),
//                     ],
//                     icon: const Icon(Icons.more_vert),
//                   ),
//
//               ),
//             ],
//           );
//         }).toList(),
//       ),
//     );
//   }
//
//
//   void _showVehicleListBottomSheet(BuildContext context, String title,
//       Map<String, Map<String, dynamic>> shiftDataMap) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (context) {
//         return DraggableScrollableSheet(
//           initialChildSize: 0.5, // Start at half screen
//           minChildSize: 0.4,     // Minimum height
//           maxChildSize: 0.9,     // Maximum height if user drags
//           expand: false,
//           builder: (context, scrollController) {
//             TextEditingController searchController = TextEditingController();
//
//             return StatefulBuilder(
//               builder: (context, setModalState) {
//                 return Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: SizeConfig.adaptiveWidth(16),
//                     vertical: SizeConfig.adaptiveHeight(10),
//                   ),
//                   child: Column(
//                     children: [
//                       Text(
//                         title,
//                         style: TextStyle(
//                           fontSize: SizeConfig.adaptiveFontSize(14),
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(height: SizeConfig.adaptiveHeight(10)),
//                       TextField(
//                         controller: searchController,
//                         decoration: InputDecoration(
//                           labelText: 'Search vehicle',
//                           border: OutlineInputBorder(),
//                           contentPadding: EdgeInsets.symmetric(horizontal: 10),
//                         ),
//                         onChanged: (_) => setModalState(() {}),
//                       ),
//                       SizedBox(height: SizeConfig.adaptiveHeight(10)),
//                       Expanded(
//                         child: ListView(
//                           controller: scrollController,
//                           children: shiftDataMap.entries.expand((entry) {
//                             final shiftTitle = entry.key;
//                             final shifts = entry.value;
//
//                             return shifts.entries.map((shiftEntry) {
//                               final shift = shiftEntry.key;
//                               final data = shiftEntry.value;
//                               final List<String> vehicles = data.vehicles ?? [];
//
//                               final filteredVehicles = vehicles
//                                   .where((v) => v.toLowerCase().contains(
//                                   searchController.text.toLowerCase()))
//                                   .toList();
//
//                               if (filteredVehicles.isEmpty) return SizedBox.shrink();
//
//                               return Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text("$shiftTitle - $shift",
//                                       style: TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: SizeConfig.adaptiveFontSize(12),
//                                       )),
//                                   SizedBox(height: SizeConfig.adaptiveHeight(4)),
//                                   Wrap(
//                                     spacing: 6,
//                                     runSpacing: -6,
//                                     children: filteredVehicles
//                                         .map((v) => Chip(
//                                       label: Text(v,
//                                           style: TextStyle(
//                                               fontSize: SizeConfig
//                                                   .adaptiveFontSize(12))),
//                                     ))
//                                         .toList(),
//                                   ),
//                                   SizedBox(height: SizeConfig.adaptiveHeight(8)),
//                                 ],
//                               );
//                             });
//                           }).toList(),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _deleteVehicle(Map<String, dynamic> vehicle) async {
//     final vm = Provider.of<SpareViewModel>(context, listen: false);
//     try {
//       await vm.submitSpareVehicles(
//         action: "delete",
//         vehicles: [vehicle],
//         date: selectedDate,
//       );
//
//       setState(() {
//         vehicleList.removeWhere((v) => v["id"] == vehicle["id"]);
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Vehicle deleted successfully")),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Delete failed: $e")),
//       );
//     }
//   }
//
//
//   void _openEditBottomSheet(Map<String, dynamic> vehicle) {
//     final reasonController = TextEditingController(text: vehicle["reason"]);
//     final shiftController = TextEditingController(text: vehicle["shift"]);
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//             top: 20,
//             left: 16,
//             right: 16,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text("Edit Vehicle", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: reasonController,
//                 decoration: const InputDecoration(labelText: "Reason"),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: shiftController,
//                 decoration: const InputDecoration(labelText: "Shift"),
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 icon: const Icon(Icons.save),
//                 label: const Text("Save Changes"),
//                 onPressed: () async {
//                   vehicle["reason"] = reasonController.text;
//                   vehicle["shift"] = shiftController.text;
//
//                   final vm = Provider.of<SpareViewModel>(context, listen: false);
//
//                   await vm.submitSpareVehicles(
//                     action: "edit",
//                     vehicles: [vehicle],
//                     date: selectedDate,
//                   );
//
//                   setState(() {
//                     final index = vehicleList.indexWhere((v) => v["id"] == vehicle["id"]);
//                     if (index != -1) {
//                       vehicleList[index] = {...vehicle};
//                     }
//                   });
//
//                   Navigator.pop(context);
//
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text("Vehicle updated successfully")),
//                   );
//                 },
//               ),
//               const SizedBox(height: 10),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../Utils/size_config.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Vehicle_Availability/SpareViewModel.dart';
import 'AddSpareVehicle.dart';

class SpareVehiclePage extends StatefulWidget {
  @override
  _SpareVehiclePageState createState() => _SpareVehiclePageState();
}

class _SpareVehiclePageState extends State<SpareVehiclePage> {
  final TextEditingController _dateController = TextEditingController(
    text: DateTime.now().toIso8601String().split('T')[0],
  );

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  void _fetchData() {
    final viewModel = Provider.of<SpareViewModel>(context, listen: false);
    final date = _dateController.text;
    viewModel.initialize(date: date);
    viewModel.fetchSpareDetails(date);
  }

// void _fetchData() async {
//   final viewModel = Provider.of<SpareViewModel>(context, listen: false);
//   final date = _dateController.text;
//   await viewModel.initialize(date: date);
//   await viewModel.fetchSpareDetails(date);
// }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dateController.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = picked.toIso8601String().split('T')[0];
      });
      _fetchData();
    }
  }


  List<Map<String, dynamic>> _filterSpareDetails(
      List<Map<String, dynamic>> details) {
    if (_searchQuery.isEmpty) return details;
    return details
        .where((detail) =>
    detail['vehicle']?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: SizeConfig.adaptiveIconSize(16)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Vehicle Availability", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.white)),
            GestureDetector(
              onTap: _selectDate,
              child: Row(
                children: [
                  Icon(Icons.calendar_today, size: SizeConfig.adaptiveIconSize(16), color: Colors.white),
                  SizedBox(width: SizeConfig.adaptiveWidth(10)),
                  Text(
                    _dateController.text,
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(12), color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.refresh, color: Colors.white), onPressed: _fetchData),
        ],
      ),
      body: Consumer<SpareViewModel>(
        builder: (context, viewModel, child) {
          final filteredSpareDetails = _filterSpareDetails(viewModel.spareDetails);
          return SingleChildScrollView(
            padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVehicleCards(viewModel),
                SizedBox(height: SizeConfig.adaptiveHeight(20)),
                if (viewModel.isLoading)
                  Center(child: CircularProgressIndicator())
                else if (viewModel.errorMessage != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: SizeConfig.adaptiveHeight(8)),
                      Text(viewModel.errorMessage!, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(13), color: Colors.red)),
                      SizedBox(height: SizeConfig.adaptiveHeight(10)),
                      ElevatedButton(onPressed: _fetchData, child: Text("Retry")),
                    ],
                  )
                else if (viewModel.spareDetails.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: SizeConfig.adaptiveHeight(8)),
                      child: Text("No spare details available for today.", style: TextStyle(color: Colors.grey[600], fontSize: SizeConfig.adaptiveFontSize(13))),
                    )
                  else
                    // Column(
                    //   crossAxisAlignment: CrossAxisAlignment.start,
                    //   children: [
                    //     Text("Spare Details", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), fontWeight: FontWeight.bold)),
                    //     SizedBox(height: SizeConfig.adaptiveHeight(10)),
                    //     _buildSpareDetailsTable(viewModel.spareDetails),
                    //   ],
                    // ),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 🔹 Title + Search Field Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Spare Details",
                              style: TextStyle(
                                fontSize: SizeConfig.adaptiveFontSize(16),
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            /// 🔍 Search Input in a Curved Card
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Container(
                                width: SizeConfig.adaptiveWidth(160),
                                height: SizeConfig.adaptiveHeight(38),
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                alignment: Alignment.center,
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (value) {
                                    setState(() {
                                      _searchQuery = value;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: "Search vehicle",
                                    border: InputBorder.none,
                                    icon: Icon(Icons.search, size: 18, color: Colors.grey[600]),
                                    isDense: true,
                                  ),
                                  style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(13)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: SizeConfig.adaptiveHeight(10)),

                        _buildSpareDetailsTable(filteredSpareDetails),
                      ],
                    ),

              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final spareMap = Provider.of<SpareViewModel>(context, listen: false).spareData?.spareByShift ?? {};
          final List<Map<String, String>> spareVehiclesWithShift = [];
          spareMap.forEach((shift, data) {
            if (data.vehicles != null && data.vehicles!.isNotEmpty) {
              for (var vehicle in data.vehicles!) {
                spareVehiclesWithShift.add({"vehicle": vehicle, "shift": shift});
              }
            }
          });

          if (spareVehiclesWithShift.isNotEmpty) {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddSpareVehicle(spareList: spareVehiclesWithShift),
              ),
            );
            if (result == true) {
              _fetchData();
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("No spare vehicle data available")));
          }
        },
        backgroundColor: Colors.blue,
        child: Icon(Icons.add, color: Colors.white),
        tooltip: 'Add Spare Detail',
      ),
    );
  }

  Widget _buildVehicleCards(SpareViewModel viewModel) {
    final fleetCount = viewModel.fleetData?.fleetCount ?? 0;
    final outshedded = viewModel.outsheddedData?.outsheddedByShift ?? {};
    final inshedded = viewModel.outsheddedData?.insheddedByShift ?? {};
    final spare = viewModel.spareData?.spareByShift ?? {};
    final spareTotal = viewModel.spareData?.totalCount ?? 0;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _showVehicleListBottomSheet(context, "On Duty", {"Outshedded": outshedded, "Inshedded": inshedded}),
            child: _buildCard(
              title: "On Duty",
              color: Colors.blue.shade50,
              icon: Icons.directions_bus,
              iconColor: Colors.blue,
              sections: [
                _buildSection("Total Fleet", fleetCount.toString()),
                _buildShiftCompact("Outshedded", outshedded),
                _buildShiftCompact("Inshedded", inshedded),
              ],
            ),
          ),
        ),
        SizedBox(width: SizeConfig.adaptiveWidth(12)),
        Expanded(
          child: GestureDetector(
            onTap: () => _showVehicleListBottomSheet(context, "Spare", {"By Shift": spare}),
            child: _buildCard(
              title: "Spare",
              color: Colors.green.shade50,
              icon: Icons.build,
              iconColor: Colors.green,
              sections: [
                _buildSection("Total Spare", spareTotal.toString()),
                _buildShiftCompact("By Shift", spare),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required String title, required Color color, required IconData icon, required Color iconColor, required List<Widget> sections}) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: SizeConfig.adaptiveIconSize(20)),
                SizedBox(width: SizeConfig.adaptiveWidth(6)),
                Text(title, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), fontWeight: FontWeight.bold)),
              ],
            ),
            Divider(),
            ...sections,
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w500, fontSize: SizeConfig.adaptiveFontSize(12))),
          Text(value, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(12))),
        ],
      ),
    );
  }

  Widget _buildShiftCompact(String label, Map<String, dynamic> shiftMap) {
    if (shiftMap.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(2)),
        child: Text("No $label data", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(11), color: Colors.grey)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: shiftMap.entries.map((entry) {
        final shift = entry.key;
        final count = entry.value.count ?? 0;
        return Padding(
          padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(2)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("$label - $shift", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(11))),
              Text("$count", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(11))),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSpareDetailsTable(List<Map<String, dynamic>> spareDetails) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: SizeConfig.adaptiveWidth(20),
        columns: const [
          DataColumn(label: Text("ID")),
          DataColumn(label: Text("Vehicle")),
          DataColumn(label: Text("Status")),
          DataColumn(label: Text("Shift")),
          DataColumn(label: Text("Action")),
        ],
        rows: spareDetails.map((vehicle) {
          return DataRow(cells: [
            DataCell(Text(vehicle['id'].toString())),
            DataCell(Text(vehicle['vehicle'] ?? '')),
            DataCell(Text(vehicle['status'] ?? '')),
            DataCell(Text(vehicle['shift'] ?? '')),
            DataCell(PopupMenuButton<String>(
              onSelected: (String value) async {
                if (value == 'edit') {
                  _openEditBottomSheet(vehicle);
                } else if (value == 'delete') {
                  // confirmDeleteVehicle(context, vehicle);
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')])),
                // PopupMenuItem<String>(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete')])),
              ],
              icon: const Icon(Icons.more_vert),
            )),
          ]);
        }).toList(),
      ),
    );
  }
///delete process for future use start
  // void confirmDeleteVehicle(BuildContext context, Map<String, dynamic> vehicle) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: Text("Confirm Delete"),
  //         content: Text("Are you sure you want to delete this vehicle?"),
  //         actions: [
  //           TextButton(
  //             child: Text("Cancel"),
  //             onPressed: () => Navigator.of(context).pop(),
  //           ),
  //           TextButton(
  //             child: Text("Delete", style: TextStyle(color: Colors.red)),
  //             onPressed: () {
  //               Navigator.of(context).pop(); // Close dialog
  //               _deleteVehicle(vehicle);     // Proceed with delete
  //             },
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // Future<void> _deleteVehicle(Map<String, dynamic> vehicle) async {
  //   final vm = Provider.of<SpareViewModel>(context, listen: false);
  //
  //   final vehicleId = vehicle["id"];
  //   if (vehicleId == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Cannot delete: missing vehicle ID")),
  //     );
  //     return;
  //   }
  //
  //   // Optional: Show loading dialog
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (_) => Center(child: CircularProgressIndicator()),
  //   );
  //
  //   try {
  //     await vm.submitSpareVehicles(
  //       action: "delete",
  //       vehicles: [], // Explicitly empty since it's not needed for delete
  //       ids: [vehicleId], // Send ID(s) for deletion
  //       date: _dateController.text,
  //     );
  //
  //     Navigator.of(context).pop(); // Close loading dialog
  //
  //     _fetchData(); // Refresh data
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Vehicle deleted successfully")),
  //     );
  //   } catch (e) {
  //     Navigator.of(context).pop(); // Ensure dialog is closed on error too
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Delete failed: ${e.toString()}")),
  //     );
  //   }
  // }

  ///delete process for future use end

  void _openEditBottomSheet(Map<String, dynamic> vehicle) async {
    final vm = Provider.of<SpareViewModel>(context, listen: false);

    if (vm.spareReason.isEmpty) {
      await vm.fetchSpareReasons();
    }

    final currentReasonText = vehicle["status"] ?? "";
    final currentReasonEntry = vm.spareReason.firstWhere(
          (e) => (e['reason'] ?? '') == currentReasonText,
      orElse: () => {},
    );

    final selectedReasonId = ValueNotifier<String?>(
      currentReasonEntry.isNotEmpty ? currentReasonEntry['id'].toString() : null,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 16,
            right: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Edit Vehicle Reason",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextFormField(
                initialValue: vehicle["vehicle"] ?? "-",
                decoration: const InputDecoration(labelText: "Vehicle"),
                enabled: false,
              ),
              const SizedBox(height: 10),

              TextFormField(
                initialValue: vehicle["shift"] ?? "-",
                decoration: const InputDecoration(labelText: "Shift"),
                enabled: false,
              ),
              const SizedBox(height: 10),

              ValueListenableBuilder<String?>(
                valueListenable: selectedReasonId,
                builder: (context, value, _) {
                  return DropdownButtonFormField<String>(
                    value: value?.isNotEmpty == true ? value : null,
                    items: vm.spareReason.map((reason) {
                      return DropdownMenuItem<String>(
                        value: reason['id'].toString(),
                        child: Text(reason['reason'] ?? ''),
                      );
                    }).toList(),
                    onChanged: (newValue) => selectedReasonId.value = newValue,
                    decoration: const InputDecoration(labelText: "Reason"),
                  );
                },
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("Save Reason"),
                onPressed: () async {
                  if (selectedReasonId.value == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please select a reason")),
                    );
                    return;
                  }

                  final selectedReasonText = vm.spareReason.firstWhere(
                          (r) => r['id'].toString() == selectedReasonId.value,
                      orElse: () => {"reason": ""}
                  )['reason'];

                  final updatedVehicle = {
                    "id": vehicle["id"],
                    "vehicle": vehicle["vehicle"], // ✅ matches what submitSpareVehicles expects
                    "shift": vehicle["shift"],
                    "date": vehicle["date"],
                    "status": selectedReasonText,  // ✅ send as status
                  };

                  print("Sending for edit: $updatedVehicle");

                  try {
                    await vm.submitSpareVehicles(
                      action: "edit",
                      vehicles: [updatedVehicle],
                      date: vehicle["date"],
                    );

                    Navigator.pop(context);
                    _fetchData();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vehicle reason updated successfully")),
                    );
                  } catch (e) {
                    print("Error during edit: $e");
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Edit failed: $e")),
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }






  void _showVehicleListBottomSheet(BuildContext context, String title, Map<String, Map<String, dynamic>> shiftDataMap) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            TextEditingController searchController = TextEditingController();
            return StatefulBuilder(
              builder: (context, setModalState) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(16), vertical: SizeConfig.adaptiveHeight(10)),
                  child: Column(
                    children: [
                      Text(title, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), fontWeight: FontWeight.bold)),
                      SizedBox(height: SizeConfig.adaptiveHeight(10)),
                      TextField(
                        controller: searchController,
                        decoration: InputDecoration(labelText: 'Search vehicle', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10)),
                        onChanged: (_) => setModalState(() {}),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(10)),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: shiftDataMap.entries.expand((entry) {
                            final shiftTitle = entry.key;
                            final shifts = entry.value;
                            return shifts.entries.map((shiftEntry) {
                              final shift = shiftEntry.key;
                              final data = shiftEntry.value;
                              final List<String> vehicles = data.vehicles ?? [];
                              final filteredVehicles = vehicles.where((v) => v.toLowerCase().contains(searchController.text.toLowerCase())).toList();
                              if (filteredVehicles.isEmpty) return SizedBox.shrink();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("$shiftTitle - $shift", style: TextStyle(fontWeight: FontWeight.bold, fontSize: SizeConfig.adaptiveFontSize(12))),
                                  SizedBox(height: SizeConfig.adaptiveHeight(4)),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: -6,
                                    children: filteredVehicles.map((v) => Chip(label: Text(v, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(12))))).toList(),
                                  ),
                                  SizedBox(height: SizeConfig.adaptiveHeight(8)),
                                ],
                              );
                            });
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
