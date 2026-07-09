// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';
// import '../../../../widgets/RefreshWidget.dart'; // Import RefreshWidget
//
// class DriversPage extends StatefulWidget {
//   @override
//   _DriversPageState createState() => _DriversPageState();
// }
//
// class _DriversPageState extends State<DriversPage> {
//   // Variable to store selected filter
//   String _selectedFilter = 'All';
//
//   @override
//   void initState() {
//     super.initState();
//     // Fetch drivers data when the page is initialized
//     final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//     if (driverViewModel.drivers.isEmpty) {
//       driverViewModel.fetchDrivers();
//     }
//   }
//
//   // Method to build a badge for status like Verified/Unverified
//   Widget _buildStatusBadge(String status) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//       decoration: BoxDecoration(
//         color: status == 'Verified' ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(12.0),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           color: status == 'Verified' ? Colors.green : Colors.red,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final driverViewModel = Provider.of<DriverViewModel>(context);
//
//     // Count the total drivers, verified, and unverified drivers
//     int totalDrivers = driverViewModel.filteredDrivers.length;
//     int totalVerified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification == 'Verified')
//         .toList()
//         .length;
//     int totalUnverified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification != 'Verified')
//         .toList()
//         .length;
//
//     // Sort the drivers: Verified drivers first, then unverified drivers
//     driverViewModel.filteredDrivers.sort((a, b) {
//       if (a.driverVerification == 'Verified' && b.driverVerification != 'Verified') {
//         return -1; // Move 'Verified' drivers to the front
//       } else if (a.driverVerification != 'Verified' && b.driverVerification == 'Verified') {
//         return 1; // Move 'Unverified' drivers to the back
//       }
//       return 0; // No change if both are the same
//     });
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Drivers',
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: RefreshWidget(
//         onRefresh: driverViewModel.performRefresh,
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Card(
//                 elevation: 2,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           decoration: InputDecoration(
//                             labelText: 'Search Drivers',
//                             border: InputBorder.none,
//                             prefixIcon: Icon(Icons.search),
//                           ),
//                           onChanged: (query) {
//                             driverViewModel.setSearchQuery(query);
//                           },
//                         ),
//                       ),
//                       PopupMenuButton<String>(
//                         onSelected: (value) {
//                           setState(() {
//                             _selectedFilter = value;  // Update selected filter
//                           });
//                           driverViewModel.setFilter(value);
//                         },
//                         icon: Icon(Icons.filter_list),
//                         itemBuilder: (context) => [
//                           PopupMenuItem(value: "All", child: Text("All")),
//                           PopupMenuItem(value: "Alloted", child: Text("Alloted")),
//                           PopupMenuItem(value: "Unalloted", child: Text("Unalloted")),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             // Display selected filter message only when selected
//             if (_selectedFilter != 'All')  // Don't show message for 'All'
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//                 child: Text(
//                   'Showing results for: $_selectedFilter', // Dynamic message based on selected filter
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: _selectedFilter == 'Alloted' ? Colors.green : (_selectedFilter == 'Unalloted' ? Colors.red : Colors.blue),
//                   ),
//                 ),
//               ),
//             // Display driver count information with badges
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Chip(
//                     label: Text('Total Drivers: $totalDrivers'),
//                     backgroundColor: Colors.blue,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                   Chip(
//                     label: Text('Verified: $totalVerified'),
//                     backgroundColor: Colors.green,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                   Chip(
//                     label: Text('Unverified: $totalUnverified'),
//                     backgroundColor: Colors.red,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: driverViewModel.isLoading
//                   ? Center(child: CircularProgressIndicator())
//                   : ListView.builder(
//                 itemCount: driverViewModel.filteredDrivers.length,
//                 itemBuilder: (context, index) {
//                   final driver = driverViewModel.filteredDrivers[index];
//                   return Card(
//                     margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                     child: ListTile(
//                       onTap: () {
//                         Navigator.pushNamed(context, '/driver-detail', arguments: driver);
//                       },
//                       title: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           // Conditional color for the name
//                           Text(
//                             driver.name,
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 18,
//                               color: driver.isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
//                             ),
//                           ),
//                           Row(
//                             children: [
//                               Icon(
//                                 driver.isVerified ? Icons.check_circle : Icons.error,
//                                 color: driver.isVerified ? Colors.green : Colors.red,
//                               ),
//                               Icon(
//                                 Icons.arrow_forward_ios,
//                                 color: Colors.blue, // Set the color of the forward icon here
//                                 size: 20, // Optional: adjust the size as needed
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // License No and its corresponding data
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'License No',
//                                   style: TextStyle(color: Colors.black),
//                                 ),
//                                 Text(
//                                   driver.licenseNumber,
//                                   style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           // Driver Code and its corresponding data
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Driver Code',
//                                   style: TextStyle(color: Colors.black),
//                                 ),
//                                 Text(
//                                   driver.driverDepotCode,
//                                   style: TextStyle(color: Colors.grey),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           // Status and its corresponding data wrapped in badge
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Status',
//                                   style: TextStyle(color: Colors.black),
//                                 ),
//                                 _buildStatusBadge(driver.driverVerification),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.pushNamed(context, '/create-driver');
//         },
//         backgroundColor: Color(0xFF00559D),
//         child: Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
  // import 'package:provider/provider.dart';
  // import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';
  // import '../../../../widgets/RefreshWidget.dart'; // Import RefreshWidget
  //
  // class DriversPage extends StatefulWidget {
  //   @override
  //   _DriversPageState createState() => _DriversPageState();
  // }
  //
  // class _DriversPageState extends State<DriversPage> {
  //   String _selectedFilter = 'All';
  //
  //   @override
  //   void initState() {
  //     super.initState();
  //     final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
  //     if (driverViewModel.drivers.isEmpty) {
  //       driverViewModel.fetchDrivers();
  //     }
  //   }
  //
  //   // Method to build a badge for status like Verified/Unverified
  //   Widget _buildStatusBadge(String? status) {
  //     final badgeStatus = (status ?? 'Unverified').toLowerCase() == 'verified' ? 'Verified' : 'Unverified';
  //     return Container(
  //       padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
  //       decoration: BoxDecoration(
  //         color: badgeStatus == 'Verified' ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
  //         borderRadius: BorderRadius.circular(12.0),
  //       ),
  //       child: Text(
  //         badgeStatus,
  //         style: TextStyle(
  //           color: badgeStatus == 'Verified' ? Colors.green : Colors.red,
  //           fontWeight: FontWeight.bold,
  //         ),
  //       ),
  //     );
  //   }
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     final driverViewModel = Provider.of<DriverViewModel>(context);
  //
  //     int totalDrivers = driverViewModel.filteredDrivers.length;
  //     int totalVerified = driverViewModel.filteredDrivers
  //         .where((driver) => driver.driverVerification?.toLowerCase() == 'verified')
  //         .toList()
  //         .length;
  //     int totalUnverified = driverViewModel.filteredDrivers
  //         .where((driver) => driver.driverVerification?.toLowerCase() != 'verified')
  //         .toList()
  //         .length;
  //
  //     // Sort drivers, move verified ones to the front
  //     driverViewModel.filteredDrivers.sort((a, b) {
  //       if ((a.driverVerification?.toLowerCase() ?? '') == 'verified' &&
  //           (b.driverVerification?.toLowerCase() ?? '') != 'verified') {
  //         return -1; // Move 'Verified' drivers to the front
  //       } else if ((a.driverVerification?.toLowerCase() ?? '') != 'verified' &&
  //           (b.driverVerification?.toLowerCase() ?? '') == 'verified') {
  //         return 1; // Move 'Unverified' drivers to the back
  //       }
  //       return 0; // No change if both are the same
  //     });
  //
  //     return Scaffold(
  //       appBar: AppBar(
  //         title: Text('Drivers', style: TextStyle(color: Colors.white)),
  //         backgroundColor: Color(0xFF00559D),
  //         leading: IconButton(
  //           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
  //           onPressed: () {
  //             Navigator.pop(context);
  //           },
  //         ),
  //       ),
  //       body: RefreshWidget(
  //         onRefresh: driverViewModel.performRefresh,
  //         child: Column(
  //           children: [
  //             Padding(
  //               padding: const EdgeInsets.all(8.0),
  //               child: Card(
  //                 elevation: 2,
  //                 shape: RoundedRectangleBorder(
  //                   borderRadius: BorderRadius.circular(8.0),
  //                 ),
  //                 child: Padding(
  //                   padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
  //                   child: Row(
  //                     children: [
  //                       Expanded(
  //                         child: TextField(
  //                           decoration: InputDecoration(
  //                             labelText: 'Search Drivers',
  //                             border: InputBorder.none,
  //                             prefixIcon: Icon(Icons.search),
  //                           ),
  //                           onChanged: (query) {
  //                             driverViewModel.setSearchQuery(query);
  //                           },
  //                         ),
  //                       ),
  //                       PopupMenuButton<String>(
  //                         onSelected: (value) {
  //                           setState(() {
  //                             _selectedFilter = value;
  //                           });
  //                           driverViewModel.setFilter(value);  // Update filter
  //                         },
  //                         icon: Icon(Icons.filter_list),
  //                         itemBuilder: (context) => [
  //                           PopupMenuItem(value: "All", child: Text("All")),
  //                           PopupMenuItem(value: "Alloted", child: Text("Alloted")),
  //                           PopupMenuItem(value: "Unalloted", child: Text("Unalloted")),
  //                         ],
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //             if (_selectedFilter != 'All')
  //               Padding(
  //                 padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
  //                 child: Text(
  //                   'Showing results for: $_selectedFilter',
  //                   style: TextStyle(
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.bold,
  //                     color: _selectedFilter == 'Alloted' ? Colors.green : (_selectedFilter == 'Unalloted' ? Colors.red : Colors.blue),
  //                   ),
  //                 ),
  //               ),
  //             Padding(
  //               padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   Chip(
  //                     label: Text('Total Drivers: $totalDrivers'),
  //                     backgroundColor: Colors.blue,
  //                     labelStyle: TextStyle(color: Colors.white),
  //                   ),
  //                   Chip(
  //                     label: Text('Verified: $totalVerified'),
  //                     backgroundColor: Colors.green,
  //                     labelStyle: TextStyle(color: Colors.white),
  //                   ),
  //                   Chip(
  //                     label: Text('Unverified: $totalUnverified'),
  //                     backgroundColor: Colors.red,
  //                     labelStyle: TextStyle(color: Colors.white),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             Expanded(
  //               child: driverViewModel.isLoading
  //                   ? Center(child: CircularProgressIndicator())
  //                   : ListView.builder(
  //                 itemCount: driverViewModel.filteredDrivers.length,
  //                 itemBuilder: (context, index) {
  //                   final driver = driverViewModel.filteredDrivers[index];
  //                   return Card(
  //                     margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
  //                     child: ListTile(
  //                       onTap: () {
  //                         Navigator.pushNamed(context, '/driver-detail', arguments: driver);
  //                       },
  //                       title: Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         children: [
  //                           Text(
  //                             driver.name,
  //                             style: TextStyle(
  //                               fontWeight: FontWeight.bold,
  //                               fontSize: 18,
  //                               color: driver.isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
  //                             ),
  //                           ),
  //                           Row(
  //                             children: [
  //                               Icon(
  //                                 driver.isVerified ? Icons.check_circle : Icons.error,
  //                                 color: driver.isVerified ? Colors.green : Colors.red,
  //                               ),
  //                               Icon(
  //                                 Icons.arrow_forward_ios,
  //                                 color: Colors.blue,
  //                                 size: 20,
  //                               ),
  //                             ],
  //                           ),
  //                         ],
  //                       ),
  //                       subtitle: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Padding(
  //                             padding: const EdgeInsets.symmetric(vertical: 4.0),
  //                             child: Row(
  //                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                               children: [
  //                                 Text('License No', style: TextStyle(color: Colors.black)),
  //                                 Text(driver.licenseNumber, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
  //                               ],
  //                             ),
  //                           ),
  //                           Padding(
  //                             padding: const EdgeInsets.symmetric(vertical: 4.0),
  //                             child: Row(
  //                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                               children: [
  //                                 Text('Driver Code', style: TextStyle(color: Colors.black)),
  //                                 Text(driver.driverDepotCode, style: TextStyle(color: Colors.grey)),
  //                               ],
  //                             ),
  //                           ),
  //                           Padding(
  //                             padding: const EdgeInsets.symmetric(vertical: 4.0),
  //                             child: Row(
  //                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                               children: [
  //                                 Text('Status', style: TextStyle(color: Colors.black)),
  //                                 _buildStatusBadge(driver.driverVerification),
  //                               ],
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   );
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       floatingActionButton: FloatingActionButton(
  //         onPressed: () {
  //           Navigator.pushNamed(context, '/create-driver');
  //         },
  //         backgroundColor: Color(0xFF00559D),
  //         child: Icon(Icons.add, color: Colors.white),
  //       ),
  //     );
  //   }
  // }

// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../Utils/bottom_sheet_util.dart';
// import '../../../../Utils/size_config.dart';
// import '../../../../models/Dashboard/Masters_Model/DriverModel.dart';
// import '../../../../services/ApiErrorHandler.dart';
// import '../../../../services/api_service.dart';
// import '../../../../services/network_service.dart';
// import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';
// import '../../../../widgets/RefreshWidget.dart';
//
// class DriversPage extends StatefulWidget {
//   @override
//   _DriversPageState createState() => _DriversPageState();
// }
//
// class _DriversPageState extends State<DriversPage> {
//   final ScrollController _scrollController = ScrollController();
//   String _selectedFilter = 'All'; // Default filter
//   String _selectedSearchBy = 'Select Search By'; // Default to "Select Search By"
//   String _searchQuery = ''; // Query for searching
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<DriverViewModel>(context, listen: false).fetchDrivers();
//     });
//
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<NetworkService>(context, listen: false).initialize(context);
//     });
//
//     final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//     if (driverViewModel.drivers.isEmpty) {
//       driverViewModel.fetchDrivers();
//       _scrollController.addListener(_onScroll);
//
//     } else {
//       driverViewModel.performRefresh();
//       driverViewModel.fetchDrivers();
//       _scrollController.addListener(_onScroll);
//
//     }
//   }
//
//   void _onScroll() {
//     final viewModel = Provider.of<DriverViewModel>(context, listen: false);
//     if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100 &&
//         !viewModel.isLoading &&
//         viewModel.hasMoreDrivers) {
//       viewModel.fetchNextPage();
//     }
//   }
//
//   /// Build the verification badge icon (check-circle for Verified, error for Unverified).
//   Widget _buildVerificationBadge(String status) {
//     final isVerified = (status.toLowerCase() == 'verified');
//     return Positioned(
//       top: 8.0,
//       right: 8.0,
//       child: Icon(
//         isVerified ? Icons.check_circle : Icons.error,
//         color: isVerified ? Colors.green : Colors.red,
//         size: 24.0,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final driverViewModel = Provider.of<DriverViewModel>(context);
//     print("Filtered drivers count: ${driverViewModel.filteredDrivers.length}");
//     // Statistics
//     final totalDrivers = driverViewModel.filteredDrivers.length;
//     final totalVerified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification.toLowerCase() == 'verified')
//         .length;
//     final totalUnverified = totalDrivers - totalVerified;
//     final totalAlloted = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverAllotment?.toLowerCase() == 'allotted')
//         .length;
//     final totalUnalloted = totalDrivers - totalAlloted;
//
//     return Scaffold(
//
//       appBar: AppBar(
//         title: Text('Drivers', style: TextStyle(color: Colors.white)),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//         body: Consumer<DriverViewModel>(
//
//           builder: (context, viewModel, child) {
//             WidgetsBinding.instance.addPostFrameCallback((_) async {
//               if (!viewModel.hasFetchedData) {
//                 viewModel.clearAllData(); // Clear data when entering the page
//                 await viewModel.performRefresh(); // Fetch fresh data only once
//                 viewModel.hasFetchedData = true; // Prevent continuous refreshing
//               }
//             });
//
//             return RefreshIndicator(
//               onRefresh: () async {
//                 _searchQuery = ""; // Clear search query on manual refresh
//                 viewModel.clearAllData();
//                 await viewModel.performRefresh(); // Manually fetch fresh data
//               },
//               child: viewModel.isLoading && viewModel.pagedDrivers.isEmpty
//                   ? Center(child: CircularProgressIndicator())
//                   : viewModel.errorMessage.isNotEmpty
//                   ? ListView(
//                 physics: AlwaysScrollableScrollPhysics(),
//                 children: [
//                   Center(
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Text(viewModel.errorMessage, style: TextStyle(color: Colors.red)),
//                     ),
//                   ),
//                 ],
//               )
//                   : viewModel.pagedDrivers.isEmpty
//                   ? ListView(
//                 physics: AlwaysScrollableScrollPhysics(),
//                 children: [
//                   Center(
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Text("No Drivers found."),
//                     ),
//                   ),
//                 ],
//               )
//                   : Column(
//                 children: [
//                   _buildSearchField(viewModel),
//                   _buildStatistics(totalDrivers, totalVerified, totalUnverified, totalAlloted, totalUnalloted, viewModel),
//                   Expanded(
//                     child: ListView.builder(
//                       controller: _scrollController,
//                       itemCount: viewModel.pagedDrivers.length + (viewModel.hasMoreDrivers ? 1 : 0),
//                       itemBuilder: (context, index) {
//                         if (index == viewModel.pagedDrivers.length && _searchQuery.isEmpty) {
//                           return viewModel.hasMoreDrivers
//                               ? Center(
//                             child: Padding(
//                               padding: EdgeInsets.all(10),
//                               child: CircularProgressIndicator(),
//                             ),
//                           )
//                               : Center(
//                             child: Padding(
//                               padding: EdgeInsets.all(10),
//                               child: Text(
//                                 "No more Drivers to load",
//                                 style: TextStyle(color: Colors.grey, fontSize: 16),
//                               ),
//                             ),
//                           );
//                         }
//                         final driver = viewModel.pagedDrivers[index];
//                         return _buildDriverCard(context, driver);
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//
//         floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.pushNamed(context, '/driver-verification');
//         },
//         backgroundColor: Color(0xFF00559D),
//         child: Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
//
//   Widget _buildSearchField(DriverViewModel viewModel) {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: ConstrainedBox(
//         constraints: BoxConstraints(minWidth: double.infinity), // Ensure it takes full width
//         child: Card(
//           elevation: 2,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     decoration: InputDecoration(
//                       labelText: _selectedSearchBy == 'Select Search By'
//                           ? 'Search Drivers'
//                           : 'Search by $_selectedSearchBy',
//                       border: InputBorder.none,
//                       prefixIcon: Icon(Icons.search),
//                       suffixIcon: _searchQuery.isNotEmpty
//                           ? IconButton(
//                         icon: Icon(Icons.clear),
//                         onPressed: () {
//                           setState(() {
//                             _searchQuery = "";
//                             _selectedSearchBy = 'Select Search By';
//                           });
//                           viewModel.setSearchQuery("");
//                           viewModel.setSearchCriteria(null);
//                           viewModel.performRefresh();
//                         },
//                       )
//                           : null,
//                     ),
//                     onChanged: (query) {
//                       setState(() {
//                         _searchQuery = query;
//                       });
//
//                       if (query.isEmpty) {
//                         setState(() {
//                           _selectedSearchBy = 'Select Search By';
//                         });
//                         viewModel.setSearchQuery("");
//                         viewModel.setSearchCriteria(null);
//                         viewModel.performRefresh();
//                       } else {
//                         viewModel.setSearchQuery(query);
//                         if (_selectedSearchBy != 'Select Search By') {
//                           viewModel.fetchDriversBySearchCriteria(
//                               _getSearchKey(_selectedSearchBy), query);
//                         } else {
//                           viewModel.debounceSearch(query);
//                         }
//                       }
//                     },
//                   ),
//                 ),
//                 IconButton(
//                   icon: Icon(Icons.filter_list),
//                   onPressed: _showSearchByDropdown,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// Show the search by dropdown on filter icon click
//   // void _showSearchByDropdown() {
//   //   showDialog(
//   //     context: context,
//   //     builder: (context) => AlertDialog(
//   //       title: Text('Search By'),
//   //       content: Column(
//   //         mainAxisSize: MainAxisSize.min,
//   //         children: [
//   //           ...['Select Search By', 'Driver Name', 'Driver Code', 'Driver Mobile No', 'Driver Aadhaar No', 'Driver License No']
//   //               .map((value) => RadioListTile<String>(
//   //             title: Text(value),
//   //             value: value,
//   //             groupValue: _selectedSearchBy,
//   //             onChanged: (newValue) {
//   //               setState(() {
//   //                 _selectedSearchBy = newValue!;
//   //               });
//   //               Navigator.of(context).pop();
//   //             },
//   //           ))
//   //               .toList(),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//
//   void _showSearchByDropdown() {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) {
//         return Consumer<DriverViewModel>(
//           builder: (context, viewModel, child) {
//             return Container(
//               padding: EdgeInsets.all(10),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text('Search By', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                   Divider(),
//                   ...[
//                     'Driver Name', 'Driver Code', 'Driver Mobile No', 'Driver Aadhaar No', 'Driver License No'
//                   ].map((value) => RadioListTile<String>(
//                     title: Text(value),
//                     value: value,
//                     groupValue: _selectedSearchBy,
//                     onChanged: (newValue) {
//                       setState(() {
//                         _selectedSearchBy = newValue!;
//                       });
//                       viewModel.setSearchCriteria(_getSearchKey(newValue!));
//                       if (_searchQuery.isNotEmpty) {
//                         viewModel.fetchDriversBySearchCriteria(
//                             _getSearchKey(newValue!), _searchQuery);
//                       }
//                       Navigator.of(context).pop();
//                     },
//                   )),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//   String? _getSearchKey(String criteria) {
//     const searchCriteriaMap = {
//       'Driver Name': 'driver_name',
//       'Driver Code': 'driver_depot_code',
//       'Driver Mobile No': 'driver_mobile',
//       'Driver Aadhaar No': 'adhar_card',
//       'Driver License No': 'driver_licence_no',
//
//     };
//     return searchCriteriaMap[criteria];
//   }
//   /// Helper method to create filter option buttons
//   Widget _buildFilterOption(String label, int count) {
//     return ListTile(
//       title: Text('$label: $count'),
//       onTap: () {
//         setState(() {
//           _selectedFilter = label;
//         });
//         final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//         driverViewModel.setFilter(_selectedFilter);
//         Navigator.pop(context); // Close dialog after selection
//       },
//     );
//   }
//
//   /// Build the statistics section with two rows.
//   Widget _buildStatistics(int total, int verified, int unverified, int allotted, int unallotted, DriverViewModel viewModel) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // Left: Verified and Allotted
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildChip('Verified', verified, Colors.green.withOpacity(0.2), Colors.green, 'Verified',viewModel),
//                   const SizedBox(height: 8.0),// Add spacing between chips
//                   _buildChip('Allotted', allotted, Colors.teal.withOpacity(0.2), Colors.teal, 'Allotted',viewModel),
//                 ],
//               ),
//               // Center: Total Drivers
//               Expanded(
//                 child: Center(
//                   child: _buildChip('Total Drivers', total, Colors.blue.withOpacity(0.2), Colors.blue, 'All', viewModel),
//                 ),
//               ),
//               // Right: Unverified and Unallotted
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   _buildChip('Unverified', unverified, Colors.red.withOpacity(0.2), Colors.red, 'Unverified', viewModel),
//                   const SizedBox(height: 8.0), // Add spacing between chips
//                   _buildChip('Unallotted', unallotted, Colors.brown.withOpacity(0.2), Colors.brown, 'Unallotted', viewModel),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildChip(String label, int count, Color fillColor, Color borderColor, String filter, DriverViewModel viewModel) {
//     bool isSelected = _selectedFilter == filter;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _selectedFilter = filter;
//         });
//         // final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//         // driverViewModel.setFilter(_selectedFilter);
//         // Update filter in ViewModel
//         Future.delayed(Duration(milliseconds: 50), () {
//           viewModel.setFilter(_selectedFilter);
//         });
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
//         margin: const EdgeInsets.only(right: 8.0), // Space between chips
//         decoration: BoxDecoration(
//           color: isSelected ? borderColor : fillColor, // Fill color for the chip
//           borderRadius: BorderRadius.circular(16.0), // Rounded corners
//           border: Border.all(color: borderColor, width: 1.5), // Border with specified color and width
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min, // Makes the chip size adapt to its content
//           children: [
//             Text(
//               label,
//               style: TextStyle(
//                 color: isSelected ? Colors.white : borderColor,
//                 // color: borderColor, // Text color matches the border color
//                 fontWeight: FontWeight.bold,
//                 fontSize: 14.0,
//               ),
//             ),
//             const SizedBox(width: 8.0), // Space between label and count
//             Text(
//               count.toString(),
//               style: TextStyle(
//                 color: isSelected ? Colors.white : borderColor,
//                 // color: borderColor, // Text color matches the border color
//                 fontSize: 14.0,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//
//   Widget _buildBadge(String value, Color fillColor, Color borderColor) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
//       margin: const EdgeInsets.only(right: 8.0), // Space between badges if displayed side by side
//       decoration: BoxDecoration(
//         color: fillColor, // Background color of the badge
//         borderRadius: BorderRadius.circular(12.0), // Rounded corners
//         border: Border.all(color: borderColor, width: 1.5), // Border color and thickness
//       ),
//       child: Text(
//         value,
//         style: TextStyle(
//           color: borderColor, // Text color matches the border
//           fontWeight: FontWeight.bold,
//           fontSize: 14.0, // Adjust font size as needed
//         ),
//         textAlign: TextAlign.center,
//       ),
//     );
//   }
//
//   Widget _buildDriverCard(BuildContext context, Driver driver) {
//     final driverAllotment = driver.driverAllotment.toLowerCase();
//     final allotmentColor = driverAllotment == 'allotted' ? Colors.green : Colors.red;
//     final isVerified = driver.driverVerification.toLowerCase() == 'verified';
//     final driverStatus = driver.driverStatus.toLowerCase();
//     final statusColor = driverStatus == 'active'
//         ? Colors.green
//         : Colors.red;
//
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//       child: Stack(
//         children: [
//           Column(
//             children: [
//               Container(
//                 alignment: Alignment.topCenter,
//                 padding: const EdgeInsets.all(8.0),
//                 child: GestureDetector(
//                   onTap: () {
//                     if (driver.photoFile != null && driver.photoFile!.isNotEmpty) {
//                       showDialog(
//                         context: context,
//                         builder: (BuildContext context) {
//                           return Dialog(
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10.0),
//                             ),
//                             child: Container(
//                               width: double.infinity,
//                               height: MediaQuery.of(context).size.height * 0.7,
//                               child: Stack(
//                                 children: [
//                                   driver.photoFile != null && driver.photoFile!.isNotEmpty
//                                       ? Image.network(
//                                     driver.photoFile!,
//                                     fit: BoxFit.contain,
//                                     errorBuilder: (context, error, stackTrace) {
//                                       return Center(
//                                         child: Column(
//                                           mainAxisSize: MainAxisSize.min,
//                                           children: [
//                                             Icon(Icons.person, size: 100, color: Colors.grey),
//                                             SizedBox(height: 10),
//                                             Text(
//                                               'Failed to load image',
//                                               style: TextStyle(fontSize: 16, color: Colors.grey),
//                                             ),
//                                           ],
//                                         ),
//                                       );
//                                     },
//                                   )
//                                       : Center(
//                                     child: Column(
//                                       mainAxisSize: MainAxisSize.min,
//                                       children: [
//                                         Icon(Icons.person, size: 100, color: Colors.grey),
//                                         SizedBox(height: 10),
//                                         Text(
//                                           'No image available',
//                                           style: TextStyle(fontSize: 16, color: Colors.grey),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   Positioned(
//                                     top: 8,
//                                     right: 8,
//                                     child: IconButton(
//                                       icon: Icon(Icons.close, color: Colors.red),
//                                       onPressed: () => Navigator.of(context).pop(),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       );
//                     }
//                   },
//                   child: CircleAvatar(
//                     radius: 40,
//                     backgroundColor: Colors.grey[300], // Light grey background
//                     backgroundImage: driver.photoFile != null && driver.photoFile!.isNotEmpty
//                         ? NetworkImage(driver.photoFile!)
//                         : null,
//                     child: driver.photoFile == null || driver.photoFile!.isEmpty
//                         ? Icon(Icons.person, size: 40, color: Colors.white)
//                         : null,
//                   ),
//                 ),
//               ),
//               ListTile(
//                 onTap: () {
//                   Navigator.pushNamed(context, '/driver-detail', arguments: driver);
//                 },
//                 title: Text(
//                   driver.driverName,
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 20,
//                     color: isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
//                   ),
//                 ),
//                 subtitle: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoRow('License No', driver.driverLicenseNo),
//                     _buildInfoRow('Driver Depot Code', driver.driverDepotCode),
//
//                     Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8.0),
//                       child: Row(
//                         children: [
//                           _buildBadge(
//                             driver.driverStatus, // Value to display inside the badge
//                             statusColor.withOpacity(0.2), // Fill color
//                             statusColor, // Border and text color
//                           ),
//                           _buildBadge(
//                             driver.driverAllotment, // Value to display inside the badge
//                             allotmentColor.withOpacity(0.2), // Fill color
//                             allotmentColor, // Border and text color
//                           ),
//                         ],
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.only(top: 8.0),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           ElevatedButton(
//                             onPressed: () {
//                               String statusMessage = driver.driverStatus == 'Active'
//                                   ? 'Are you sure you want to change status to Inactive?'
//                                   : 'Are you sure you want to change status to Active?';
//                               showCustomBottomSheet(
//                                 context: context,
//                                 message: statusMessage,
//                                 onConfirm: () async {
//                                   await _changeDriverStatus(context, driver);
//                                 },
//                                 onCancel: () => Navigator.pop(context),
//                               );
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF00559D),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10.0),
//                               ),
//                             ),
//                             child: Text(
//                               _getLeftButtonLabel(driver),
//                               style: const TextStyle(color: Colors.white),
//                             ),
//                           ),
//                           ElevatedButton(
//                             onPressed: () {
//                               _handleRightButtonAction(context, driver);
//                             },
//                             style: ElevatedButton.styleFrom(
//                               foregroundColor: Colors.white,
//                               backgroundColor: _getRightButtonLabel(driver).buttonColor,
//                             ),
//                             child: Row(
//                               children: [
//                                 Text(
//                                   _getRightButtonLabel(driver).label,
//                                   style: TextStyle(color: Colors.white),
//                                 ),
//                                 if (_getRightButtonLabel(driver).hasPendingBadge)
//                                   Padding(
//                                     padding: const EdgeInsets.only(left: 8.0),
//                                     child: Container(
//                                       padding: EdgeInsets.all(4.0),
//                                       decoration: BoxDecoration(
//                                         color: Colors.red,
//                                         shape: BoxShape.circle,
//                                       ),
//                                       child: Icon(
//                                         Icons.error,
//                                         color: Colors.white,
//                                         size: 18.0,
//                                       ),
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 trailing: Icon(Icons.arrow_forward_ios, color: Colors.blue),
//               ),
//             ],
//           ),
//           Positioned(
//             top: 8,
//             right: 8,
//             child: _buildVerificationBadge(driver.driverVerification),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _changeDriverStatus(BuildContext context, Driver driver) async {
//     try {
//       Navigator.pop(context);
//       final token = await ApiService().getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('No token available. Please log in again.');
//       }
//       final response = await ApiService().postRequest<Map<String, dynamic>>(
//         'changestatus.php',
//         body: {
//           'type': 'driver',
//           'id': driver.driverId,
//           'update': 'driver_status',
//           'token': token,
//         },
//         onSuccess: (data) => data,
//       );
//       if (response['status'] == 'success' && response.containsKey('driver_status')) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Status updated successfully!')),
//         );
//         // Refresh driver data
//         final viewModel = Provider.of<DriverViewModel>(context, listen: false);
//         await viewModel.performRefresh();
//
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to update status: ${response['message'] ?? 'Unknown error'}')),
//         );
//       }
//     } catch (error) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Failed to update status. Please try again later.')),
//       );
//     }
//   }
//
//   void _handleRightButtonAction(BuildContext context, Driver driver) {
//     if (driver.driverAllotment.toLowerCase() == 'allotted' &&
//         driver.driverVerification.toLowerCase() == 'verified') {
//       String allotmentMessage = 'Are you sure! you want to Deallocate the Driver?';
//       showCustomBottomSheet(
//           context: context,
//           message: allotmentMessage,
//           onConfirm: () async {
//             _deallocateDriver(driver);
//           },
//           onCancel: () => Navigator.pop(context),
//       );
//       // _deallocateDriver(driver);
//     } else if (_getRightButtonLabel(driver).label == 'Update Details') {
//       Navigator.pushNamed(context, '/driver-detail', arguments: driver);
//     } else {
//       _verifyDriver(context, driver);
//     }
//
//   }
//
//
//   /// Build an info row for driver details.
//   // Widget _buildInfoRow(String label, String value,
//   //     {Color textColor = Colors.black, bool bordered = false}) {
//   //   return Padding(
//   //     padding: const EdgeInsets.symmetric(vertical: 4.0),
//   //     child: Row(
//   //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //       children: [
//   //         Text(label, style: TextStyle(color: Colors.black)),
//   //         Container(
//   //           decoration: bordered
//   //               ? BoxDecoration(
//   //             border: Border.all(color: textColor),
//   //             borderRadius: BorderRadius.circular(4.0),
//   //           )
//   //               : null,
//   //           padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//   //           child: Text(
//   //             value,
//   //             style: TextStyle(
//   //               fontWeight: FontWeight.bold,
//   //               color: textColor,
//   //             ),
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   Widget _buildInfoRow(String label, String value, {Color? textColor, bool bordered = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Container(
//         decoration: BoxDecoration(
//           border: bordered
//               ? Border(bottom: BorderSide(color: Colors.grey.shade300, width: 1.0))
//               : null,
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               label,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: textColor ?? Colors.black,// Make label bold
//                 fontSize: 18.0, // Font size for label
//               ),
//             ),
//             Text(
//               value,
//               style: TextStyle(
//                 color: Colors.grey.shade600, // Greyish color for the label
//                 fontSize: 18.0, // Font size for value
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//
//
//
//   /// Get the filter message for display
//   String _getFilterMessage() {
//     switch (_selectedFilter) {
//       case 'Verified':
//         return 'Showing Verified Drivers';
//       case 'Unverified':
//         return 'Showing Unverified Drivers';
//       case 'Allotted':
//         return 'Showing Allotted Drivers';
//       case 'Unallotted':
//         return 'Showing Unallotted Drivers';
//       default:
//         return 'Showing All Drivers';
//     }
//   }
//
//   String _getLeftButtonLabel(driver) {
//     if (driver.driverStatus == 'Active') {
//       return 'Inactivate Status';
//     } else if (driver.driverStatus == 'InActive') {
//       return 'Activate Status';
//     }
//     return '';
//   }
//
//   // String _getRightButtonLabel(driver) {
//   //   // List of required fields
//   //   List<String> requiredFields = [
//   //     driver.aadhaarCard ?? '',
//   //     driver.driverMobile ?? '',
//   //     driver.driverLicenseNo ?? '',
//   //     driver.driverDepotCode ?? '',
//   //     driver.driverName ?? '',
//   //   ];
//   //
//   //   bool hasPendingDetails = requiredFields.any((field) => field.isEmpty);
//   //   bool hasAllRequiredDetails  = !hasPendingDetails;
//   //
//   //   // Debugging: Print individual driver details
//   //   print('Driver Details:');
//   //   print('Adhar Card: ${driver.aadhaarCard}');
//   //   print('Driver Mobile: ${driver.driverMobile}');
//   //   print('Driver License No: ${driver.driverLicenseNo}');
//   //   print('Driver Depot Code: ${driver.driverDepotCode}');
//   //   print('Driver Name: ${driver.driverName}');
//   //   print('Is OTP Verified: ${driver.isOtpVerified}');
//   //   print('Has Pending Details: $hasPendingDetails');
//   //
//   //   if (driver.driverAllotment == 'Allotted') {
//   //     return 'Deallocate Driver';
//   //   } else if (driver.driverAllotment != 'Allotted' && driver.driverVerification != 'verified' && !hasPendingDetails) {
//   //     return 'Verify Driver';
//   //   }
//   //   // else if((driver.isOtpVerified == false && hasPendingDetails ) || ( driver.isOtpVerified == true && hasPendingDetails)) {
//   //   //   return 'Update Details';
//   //   else if (hasPendingDetails) { // Simplified condition
//   //     return 'Update Details';
//   //
//   //   }
//   //   return '';
//   // }
//
//
//
//
//   // Color _getButtonColor(Driver driver, List<String> requiredFields) {
//   //   bool hasPendingDetails = driver.hasEmptyFields(requiredFields);
//   //
//   //   // Change button color specifically for "Update Details"
//   //   if ((driver.isOtpVerified == false && hasPendingDetails ) || ( driver.isOtpVerified == true && hasPendingDetails)) {
//   //     return Colors.orange; // Change color to red for "Update Details"
//   //
//   //   }
//   //   else {
//   //     return Color(0xFF00559D); //
//   //   }
//   // }
//
//   ButtonDetails _getRightButtonLabel(Driver driver) {
//     // List of required fields
//     List<String> requiredFields = [
//       driver.aadhaarCard ?? '', // Use '' if it's null
//       driver.driverMobile ?? '', // Use '' if it's null
//       driver.driverLicenseNo ?? '', // Use '' if it's null
//       driver.driverDepotCode ?? '', // Use '' if it's null
//       driver.driverName ?? '', // Use '' if it's null
//     ];
//
//     // Check if any field is empty
//     bool hasPendingDetails = requiredFields.any((field) => field.isEmpty);
//
//     // Debugging: Print individual driver details
//     print('Driver Details:');
//     print('Adhar Card: ${driver.aadhaarCard}');
//     print('Driver Mobile: ${driver.driverMobile}');
//     print('Driver License No: ${driver.driverLicenseNo}');
//     print('Driver Depot Code: ${driver.driverDepotCode}');
//     print('Driver Name: ${driver.driverName}');
//     print('Is OTP Verified: ${driver.isOtpVerified}');
//     print('Has Pending Details: $hasPendingDetails');
//
//     // Determine button text, badge, and color
//     if (driver.driverAllotment == 'Allotted' && driver.driverVerification.toLowerCase() == 'verified') {
//       return ButtonDetails(
//         label: 'Deallocate Driver',
//         hasPendingBadge: false,
//         hasVerifyBadge: false,
//         buttonColor: Color(0xFF00559D), // Color for deallocate
//       );
//     } else if (driver.driverAllotment != 'Allotted' &&
//         driver.driverVerification != 'verified' &&
//         !hasPendingDetails) {
//       return ButtonDetails(
//         label: 'Verify Driver',
//         hasPendingBadge: false,
//         hasVerifyBadge: true,
//         buttonColor: Colors.teal, // Color for verify
//       );
//     } else if (hasPendingDetails) {
//       return ButtonDetails(
//         label: 'Update Details',
//         hasPendingBadge: true,// Pending badge is shown
//         hasVerifyBadge: false,
//         buttonColor: Colors.orange, // Color for pending update
//       );
//     }
//
//     return ButtonDetails(
//       label: '',
//       hasPendingBadge: false,
//       hasVerifyBadge: false,
//       buttonColor: Colors.grey, // Default color
//     );
//   }
//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _verifyDriver(BuildContext context, Driver driver) async {
//     final messenger = ScaffoldMessenger.of(context);
//
//     try {
//       final token = await ApiService().getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('No token available. Please log in again.');
//       }
//
//       final requestBody = {
//         'type': 'driver',
//         'id': driver.driverId,
//         'update': 'driver_verification',
//         'token': token,
//       };
//       print('Request body: $requestBody');
//
//       final response = await ApiService().postRequest<Map<String, dynamic>>(
//         'changestatus.php',
//         body: requestBody,
//         onSuccess: (data) => data,
//       );
//
//       print('API Response: $response');
//
//       if (response['status'] == 'success') {
//         messenger.showSnackBar(
//           const SnackBar(content: Text('Driver Verified successfully!'),backgroundColor: Colors.green),
//         );
//
//         // Refresh driver data
//         final viewModel = Provider.of<DriverViewModel>(context, listen: false);
//         await viewModel.performRefresh();
//       } else {
//         // Handle server errors (like status code 500 with JSON error)
//         final errorMessage = response['message'] ?? 'Unknown error occurred.';
//         messenger.showSnackBar(
//           SnackBar(content: Text('Failed to verify: $errorMessage'),backgroundColor: Colors.red),
//         );
//       }
//     } catch (error) {
//       print('Caught error: $error');
//
//       // Check if error contains server response (like status 500 with JSON body)
//       if (error is Exception && error.toString().contains('status code 500')) {
//         try {
//           final errorJson = RegExp(r'({.*})').firstMatch(error.toString())?.group(0);
//           if (errorJson != null) {
//             final errorResponse = json.decode(errorJson);
//             messenger.showSnackBar(
//               SnackBar(content: Text('${errorResponse['message']}'),backgroundColor: Colors.red),
//             );
//             return;
//           }
//         } catch (e) {
//           print('Failed to parse error JSON: $e');
//         }
//       }
//
//       // Fallback for unexpected errors
//       messenger.showSnackBar(
//         SnackBar(content: Text('Unexpected error: ${error.toString()}')),
//       );
//     }
//   }
//
//   Future<void> _deallocateDriver(Driver driver) async {
//     Navigator.pop(context);
//     try {
//       final token = await ApiService().getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('No token available. Please log in again.');
//       }
//
//       final response = await ApiService().postRequest<Map<String, dynamic>>(
//         'changestatus.php',
//         body: {
//           'type': 'driver',
//           'id': driver.driverId,
//           'update': 'driver_allotment',
//           'token': token,
//         },
//         onSuccess: (data) => data,
//       );
//
//       if (response['status'] == 'success') {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Driver Deallocated successfully')),
//         );
//
//         // Refresh driver data
//         final viewModel = Provider.of<DriverViewModel>(context, listen: false);
//         await viewModel.performRefresh();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to deallocate: ${response['message'] ?? 'Unknown error'}')),
//         );
//       }
//     } catch (error) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: ${error.toString()}')),
//       );
//     }
//   }
//
//
//
// }

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';
// import '../../../../widgets/RefreshWidget.dart'; // Import RefreshWidget
//
// class DriversPage extends StatefulWidget {
//   @override
//   _DriversPageState createState() => _DriversPageState();
// }
//
// class _DriversPageState extends State<DriversPage> {
//   // Variable to store selected filter
//   String _selectedFilter = 'All';
//
//   @override
//   void initState() {
//     super.initState();
//     // Fetch drivers data when the page is initialized
//     final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//     if (driverViewModel.drivers.isEmpty) {
//       driverViewModel.fetchDrivers();
//     }
//   }
//
//   // Method to build a badge for status like Verified/Unverified
//   Widget _buildStatusBadge(String status) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//       decoration: BoxDecoration(
//         color: status == 'Verified' ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(12.0),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           color: status == 'Verified' ? Colors.green : Colors.red,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final driverViewModel = Provider.of<DriverViewModel>(context);
//
//     // Count the total drivers, verified, and unverified drivers
//     int totalDrivers = driverViewModel.filteredDrivers.length;
//     int totalVerified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification == 'Verified')
//         .toList()
//         .length;
//     int totalUnverified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification != 'Verified')
//         .toList()
//         .length;
//
//     // Sort the drivers: Verified drivers first, then unverified drivers
//     driverViewModel.filteredDrivers.sort((a, b) {
//       if (a.driverVerification == 'Verified' && b.driverVerification != 'Verified') {
//         return -1; // Move 'Verified' drivers to the front
//       } else if (a.driverVerification != 'Verified' && b.driverVerification == 'Verified') {
//         return 1; // Move 'Unverified' drivers to the back
//       }
//       return 0; // No change if both are the same
//     });
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Drivers',
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: RefreshWidget(
//         onRefresh: driverViewModel.performRefresh,
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Card(
//                 elevation: 2,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           decoration: InputDecoration(
//                             labelText: 'Search Drivers',
//                             border: InputBorder.none,
//                             prefixIcon: Icon(Icons.search),
//                           ),
//                           onChanged: (query) {
//                             driverViewModel.setSearchQuery(query);
//                           },
//                         ),
//                       ),
//                       PopupMenuButton<String>(
//                         onSelected: (value) {
//                           setState(() {
//                             _selectedFilter = value;  // Update selected filter
//                           });
//                           driverViewModel.setFilter(value);
//                         },
//                         icon: Icon(Icons.filter_list),
//                         itemBuilder: (context) => [
//                           PopupMenuItem(value: "All", child: Text("All")),
//                           PopupMenuItem(value: "Alloted", child: Text("Alloted")),
//                           PopupMenuItem(value: "Unalloted", child: Text("Unalloted")),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             // Display selected filter message only when selected
//             if (_selectedFilter != 'All')  // Don't show message for 'All'
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//                 child: Text(
//                   'Showing results for: $_selectedFilter', // Dynamic message based on selected filter
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: _selectedFilter == 'Alloted' ? Colors.green : (_selectedFilter == 'Unalloted' ? Colors.red : Colors.blue),
//                   ),
//                 ),
//               ),
//             // Display driver count information with badges
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Chip(
//                     label: Text('Total Drivers: $totalDrivers'),
//                     backgroundColor: Colors.blue,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                   Chip(
//                     label: Text('Verified: $totalVerified'),
//                     backgroundColor: Colors.green,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                   Chip(
//                     label: Text('Unverified: $totalUnverified'),
//                     backgroundColor: Colors.red,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: driverViewModel.isLoading
//                   ? Center(child: CircularProgressIndicator())
//                   : ListView.builder(
//                 itemCount: driverViewModel.filteredDrivers.length,
//                 itemBuilder: (context, index) {
//                   final driver = driverViewModel.filteredDrivers[index];
//                   return Card(
//                     margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                     child: ListTile(
//                       onTap: () {
//                         Navigator.pushNamed(context, '/driver-detail', arguments: driver);
//                       },
//                       title: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           // Conditional color for the name
//                           Text(
//                             driver.name,
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 18,
//                               color: driver.isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
//                             ),
//                           ),
//                           Row(
//                             children: [
//                               Icon(
//                                 driver.isVerified ? Icons.check_circle : Icons.error,
//                                 color: driver.isVerified ? Colors.green : Colors.red,
//                               ),
//                               Icon(
//                                 Icons.arrow_forward_ios,
//                                 color: Colors.blue, // Set the color of the forward icon here
//                                 size: 20, // Optional: adjust the size as needed
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // License No and its corresponding data
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'License No',
//                                   style: TextStyle(color: Colors.black),
//                                 ),
//                                 Text(
//                                   driver.licenseNumber,
//                                   style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           // Driver Code and its corresponding data
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Driver Code',
//                                   style: TextStyle(color: Colors.black),
//                                 ),
//                                 Text(
//                                   driver.driverDepotCode,
//                                   style: TextStyle(color: Colors.grey),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           // Status and its corresponding data wrapped in badge
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Status',
//                                   style: TextStyle(color: Colors.black),
//                                 ),
//                                 _buildStatusBadge(driver.driverVerification),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.pushNamed(context, '/create-driver');
//         },
//         backgroundColor: Color(0xFF00559D),
//         child: Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';
// import '../../../../widgets/RefreshWidget.dart'; // Import RefreshWidget
//
// class DriversPage extends StatefulWidget {
//   @override
//   _DriversPageState createState() => _DriversPageState();
// }
//
// class _DriversPageState extends State<DriversPage> {
//   String _selectedFilter = 'All';
//
//   @override
//   void initState() {
//     super.initState();
//     final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//     if (driverViewModel.drivers.isEmpty) {
//       driverViewModel.fetchDrivers();
//     }
//   }
//
//   // Method to build a badge for status like Verified/Unverified
//   Widget _buildStatusBadge(String? status) {
//     final badgeStatus = (status ?? 'Unverified').toLowerCase() == 'verified' ? 'Verified' : 'Unverified';
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//       decoration: BoxDecoration(
//         color: badgeStatus == 'Verified' ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(12.0),
//       ),
//       child: Text(
//         badgeStatus,
//         style: TextStyle(
//           color: badgeStatus == 'Verified' ? Colors.green : Colors.red,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final driverViewModel = Provider.of<DriverViewModel>(context);
//
//     int totalDrivers = driverViewModel.filteredDrivers.length;
//     int totalVerified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification?.toLowerCase() == 'verified')
//         .toList()
//         .length;
//     int totalUnverified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification?.toLowerCase() != 'verified')
//         .toList()
//         .length;
//
//     // Sort drivers, move verified ones to the front
//     driverViewModel.filteredDrivers.sort((a, b) {
//       if ((a.driverVerification?.toLowerCase() ?? '') == 'verified' &&
//           (b.driverVerification?.toLowerCase() ?? '') != 'verified') {
//         return -1; // Move 'Verified' drivers to the front
//       } else if ((a.driverVerification?.toLowerCase() ?? '') != 'verified' &&
//           (b.driverVerification?.toLowerCase() ?? '') == 'verified') {
//         return 1; // Move 'Unverified' drivers to the back
//       }
//       return 0; // No change if both are the same
//     });
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Drivers', style: TextStyle(color: Colors.white)),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: RefreshWidget(
//         onRefresh: driverViewModel.performRefresh,
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Card(
//                 elevation: 2,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           decoration: InputDecoration(
//                             labelText: 'Search Drivers',
//                             border: InputBorder.none,
//                             prefixIcon: Icon(Icons.search),
//                           ),
//                           onChanged: (query) {
//                             driverViewModel.setSearchQuery(query);
//                           },
//                         ),
//                       ),
//                       PopupMenuButton<String>(
//                         onSelected: (value) {
//                           setState(() {
//                             _selectedFilter = value;
//                           });
//                           driverViewModel.setFilter(value);  // Update filter
//                         },
//                         icon: Icon(Icons.filter_list),
//                         itemBuilder: (context) => [
//                           PopupMenuItem(value: "All", child: Text("All")),
//                           PopupMenuItem(value: "Alloted", child: Text("Alloted")),
//                           PopupMenuItem(value: "Unalloted", child: Text("Unalloted")),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             if (_selectedFilter != 'All')
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//                 child: Text(
//                   'Showing results for: $_selectedFilter',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: _selectedFilter == 'Alloted' ? Colors.green : (_selectedFilter == 'Unalloted' ? Colors.red : Colors.blue),
//                   ),
//                 ),
//               ),
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Chip(
//                     label: Text('Total Drivers: $totalDrivers'),
//                     backgroundColor: Colors.blue,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                   Chip(
//                     label: Text('Verified: $totalVerified'),
//                     backgroundColor: Colors.green,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                   Chip(
//                     label: Text('Unverified: $totalUnverified'),
//                     backgroundColor: Colors.red,
//                     labelStyle: TextStyle(color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: driverViewModel.isLoading
//                   ? Center(child: CircularProgressIndicator())
//                   : ListView.builder(
//                 itemCount: driverViewModel.filteredDrivers.length,
//                 itemBuilder: (context, index) {
//                   final driver = driverViewModel.filteredDrivers[index];
//                   return Card(
//                     margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                     child: ListTile(
//                       onTap: () {
//                         Navigator.pushNamed(context, '/driver-detail', arguments: driver);
//                       },
//                       title: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             driver.name,
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 18,
//                               color: driver.isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
//                             ),
//                           ),
//                           Row(
//                             children: [
//                               Icon(
//                                 driver.isVerified ? Icons.check_circle : Icons.error,
//                                 color: driver.isVerified ? Colors.green : Colors.red,
//                               ),
//                               Icon(
//                                 Icons.arrow_forward_ios,
//                                 color: Colors.blue,
//                                 size: 20,
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text('License No', style: TextStyle(color: Colors.black)),
//                                 Text(driver.licenseNumber, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
//                               ],
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text('Driver Code', style: TextStyle(color: Colors.black)),
//                                 Text(driver.driverDepotCode, style: TextStyle(color: Colors.grey)),
//                               ],
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text('Status', style: TextStyle(color: Colors.black)),
//                                 _buildStatusBadge(driver.driverVerification),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.pushNamed(context, '/create-driver');
//         },
//         backgroundColor: Color(0xFF00559D),
//         child: Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../Utils/bottom_sheet_util.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Masters_Model/DriverModel.dart';
import '../../../../services/ApiErrorHandler.dart';
import '../../../../services/api_service.dart';
import '../../../../services/authentication_service.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';
import '../../../../widgets/RefreshWidget.dart';

// class DriversPage extends StatefulWidget {
//   @override
//   _DriversPageState createState() => _DriversPageState();
// }
//
// class _DriversPageState extends State<DriversPage> {
//   String _selectedFilter = 'All';  // Default filter
//   String _selectedSearchBy = 'Select Search By';  // Default to "Select Search By"
//   String _searchQuery = ''; // Query for searching
//   // String? selectedSearchCriteria;
//
//
//   @override
//   void initState() {
//     super.initState();
//     final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//     if (driverViewModel.drivers.isEmpty) {
//       driverViewModel.fetchDrivers();
//     }
//   }
//
//   /// Build the verification badge icon (check-circle for Verified, error for Unverified).
//   Widget _buildVerificationBadge(String status) {
//     final isVerified = (status.toLowerCase() == 'verified');
//     return Positioned(
//       top: 8.0,
//       right: 8.0,
//       child: Icon(
//         isVerified ? Icons.check_circle : Icons.error,
//         color: isVerified ? Colors.green : Colors.red,
//         size: 24.0,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final driverViewModel = Provider.of<DriverViewModel>(context);
//
//     // Statistics
//     final totalDrivers = driverViewModel.filteredDrivers.length;
//     final totalVerified = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverVerification.toLowerCase() == 'verified')
//         .length;
//     final totalUnverified = totalDrivers - totalVerified;
//     final totalAlloted = driverViewModel.filteredDrivers
//         .where((driver) => driver.driverAllotment?.toLowerCase() == 'allotted')
//         .length;
//     final totalUnalloted = totalDrivers - totalAlloted;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Drivers', style: TextStyle(color: Colors.white)),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: RefreshWidget(
//         onRefresh: driverViewModel.performRefresh,
//         child: SingleChildScrollView(  // Wrapping body in SingleChildScrollView
//           child: Column(
//             children: [
//               _buildSearchField(driverViewModel),
//               _buildFilterField(),
//               _buildStatistics(totalDrivers, totalVerified, totalUnverified, totalAlloted, totalUnalloted),
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//                 child: Text(
//                   _getFilterMessage(),
//                   style: TextStyle(fontSize: 16, color: Colors.blue),
//                 ),
//               ),
//               driverViewModel.isLoading
//                   ? Center(child: CircularProgressIndicator())
//                   : driverViewModel.errorMessage.isNotEmpty
//                   ? Center(child: Text(driverViewModel.errorMessage))
//                   : _buildDriverList(driverViewModel),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.pushNamed(context, '/create-driver');
//         },
//         backgroundColor: Color(0xFF00559D),
//         child: Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
//
//   /// Build the search field with a dropdown for selection
//
//
//   Widget _buildSearchField(DriverViewModel viewModel) {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Card(
//         elevation: 2,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//           child: Row(
//             children: [
//               Expanded(
//                 child: TextField(
//                   decoration: InputDecoration(
//                     labelText: 'Search Drivers',
//                     border: InputBorder.none,
//                     prefixIcon: Icon(Icons.search),
//                   ),
//                   onChanged: (query) {
//                     setState(() {
//                       _searchQuery = query;
//                     });
//                     viewModel.setSearchQuery(query);
//
//                     if (_selectedSearchBy != 'Select Search By') {
//                       final searchCriteriaMap = {
//                         'Driver Name': 'driver_name',
//                         'Driver Code': 'driver_depot_code',
//                         'Driver Mobile No': 'driver_mobile',
//                         'Driver Aadhaar No': 'adhar_card',
//                         'Driver License No': 'driver_licence_no',
//                       };
//                       final searchByKey = searchCriteriaMap[_selectedSearchBy];
//
//                       if (searchByKey != null && query.isNotEmpty) {
//                         viewModel.setSearchCriteria(searchByKey);
//                         viewModel.fetchDriversBySearchCriteria(searchByKey, query);
//                       }
//                     }
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
//
//   /// Build the filter field with search by options
//
//
//   Widget _buildFilterField() {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Card(
//         elevation: 2,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//           child: Row(
//             children: [
//               Icon(Icons.filter_list),
//               SizedBox(width: 8),
//               DropdownButton<String>(
//                 value: _selectedSearchBy,
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedSearchBy = value!;
//                     _searchQuery = ''; // Clear previous search query
//                   });
//
//                   if (_selectedSearchBy != 'Select Search By') {
//                     final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//                     driverViewModel.setSearchCriteria(value);
//                   }
//                 },
//                 items: <String>[
//                   'Select Search By', // Placeholder option
//                   'Driver Name',
//                   'Driver Code',
//                   'Driver Mobile No',
//                   'Driver Aadhaar No',
//                   'Driver License No',
//                 ].map<DropdownMenuItem<String>>((String value) {
//                   return DropdownMenuItem<String>(
//                     value: value,
//                     child: Text(value),
//                   );
//                 }).toList(),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// Build the statistics section with two rows.
//   Widget _buildStatistics(int total, int verified, int unverified, int alloted, int unalloted) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _buildChip('Total Drivers', total, Colors.blue, 'All'),
//               _buildChip('Verified', verified, Colors.green, 'Verified'),
//               _buildChip('Unverified', unverified, Colors.red, 'Unverified'),
//             ],
//           ),
//           SizedBox(height: 8),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _buildChip('Alloted', alloted, Colors.teal, 'Allotted'),
//               _buildChip('Unalloted', unalloted, Colors.brown, 'Unallotted'),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildChip(String label, int count, Color color, String filter) {
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _selectedFilter = filter;
//         });
//         final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
//         driverViewModel.setFilter(_selectedFilter);
//       },
//       child: Chip(
//         label: Text('$label: $count'),
//         backgroundColor: color,
//         labelStyle: TextStyle(color: Colors.white),
//       ),
//     );
//   }
//
//   /// Build the driver list view.
//   Widget _buildDriverList(DriverViewModel viewModel) {
//     return ListView.separated(
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       itemCount: viewModel.filteredDrivers.length,
//       separatorBuilder: (context, index) => Divider(height: 1),
//       itemBuilder: (context, index) {
//         final driver = viewModel.filteredDrivers[index];
//         final driverAllotment = driver.driverAllotment.toLowerCase() ?? '';
//         final allotmentColor = driverAllotment == 'allotted' ? Colors.green : Colors.red;
//
//         final isVerified = driver.driverVerification.toLowerCase() == 'verified';
//         final driverStatus = driver.driverStatus.toLowerCase();
//         final statusColor = driverStatus == 'active' ? Colors.green : Colors.red;
//
//         return Card(
//           margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//           child: Stack(
//             children: [
//               ListTile(
//                 onTap: () {
//                   Navigator.pushNamed(context, '/driver-detail', arguments: driver);
//                 },
//                 title: Text(
//                   driver.driverName,
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
//                   ),
//                 ),
//                 subtitle: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoRow('License No', driver.driverLicenseNo),
//                     _buildInfoRow('Driver Code', driver.driverDepotCode),
//                     _buildInfoRow('Allotment', driver.driverAllotment,
//                         textColor: allotmentColor, bordered: true),
//                     _buildInfoRow('Status', driver.driverStatus,
//                         textColor: statusColor, bordered: true),
//                   ],
//                 ),
//                 trailing: Icon(Icons.arrow_forward_ios, color: Colors.blue),
//               ),
//               _buildVerificationBadge(driver.driverVerification),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   /// Build an info row for driver details.
//   Widget _buildInfoRow(String label, String value,
//       {Color textColor = Colors.black, bool bordered = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: TextStyle(color: Colors.black)),
//           Container(
//             decoration: bordered
//                 ? BoxDecoration(
//               border: Border.all(color: textColor),
//               borderRadius: BorderRadius.circular(4.0),
//             )
//                 : null,
//             padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//             child: Text(
//               value,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: textColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// Get the filter message for display
//   String _getFilterMessage() {
//     switch (_selectedFilter) {
//       case 'Verified':
//         return 'Showing Verified Drivers';
//       case 'Unverified':
//         return 'Showing Unverified Drivers';
//       case 'Allotted':
//         return 'Showing Allotted Drivers';
//       case 'Unallotted':
//         return 'Showing Unallotted Drivers';
//       default:
//         return 'Showing All Drivers';
//     }
//   }
// }

class DriversPage extends StatefulWidget {
  @override
  _DriversPageState createState() => _DriversPageState();
}

class _DriversPageState extends State<DriversPage> {
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'All'; // Default filter
  String _selectedSearchBy = 'Select Search By'; // Default to "Select Search By"
  String _searchQuery = ''; // Query for searching

  @override
  void initState() {
    super.initState();
    //_validateToken();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<NetworkService>(context, listen: false).initialize(context);
    // });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DriverViewModel>(context, listen: false).clearAllData();
      Provider.of<DriverViewModel>(context, listen: false).fetchDrivers();
    });

    final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
    if (driverViewModel.drivers.isEmpty) {
      driverViewModel.fetchDrivers();
      _scrollController.addListener(_onScroll);

    } else {
      driverViewModel.performRefresh();
      driverViewModel.fetchDrivers();
      _scrollController.addListener(_onScroll);

    }

  }

  // Future<void> _validateToken() async {
  //   final isValid = await AuthenticationService().checkAuthentication();
  //   if (!isValid) {
  //     // Show popup and navigate to login
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Token expired or changed. Please log in again.')),
  //     );
  //     Navigator.pushReplacementNamed(context, '/login');
  //   }
  // }

  void _onScroll() {
    final viewModel = Provider.of<DriverViewModel>(context, listen: false);
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100 &&
        !viewModel.isLoading &&
        viewModel.hasMoreDrivers) {
      viewModel.fetchNextPage();
    }
  }

  /// Build the verification badge icon (check-circle for Verified, error for Unverified).
  Widget _buildVerificationBadge(String status) {
    final isVerified = (status.toLowerCase() == 'verified');
    return Positioned(
      top: SizeConfig.adaptiveHeight(8.0),
      right: SizeConfig.adaptiveWidth(8.0),
      child: Icon(
        isVerified ? Icons.check_circle : Icons.error,
        color: isVerified ? Colors.green : Colors.red,
        size: SizeConfig.adaptiveIconSize(24.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    final driverViewModel = Provider.of<DriverViewModel>(context);
    print("Filtered drivers count: ${driverViewModel.filteredDrivers.length}");
    // Statistics
    final totalDrivers = driverViewModel.filteredDrivers.length;
    final totalVerified = driverViewModel.filteredDrivers
        .where((driver) => driver.driverVerification.toLowerCase() == 'verified')
        .length;
    final totalUnverified = totalDrivers - totalVerified;
    final totalAlloted = driverViewModel.filteredDrivers
        .where((driver) => driver.driverAllotment?.toLowerCase() == 'allotted')
        .length;
    final totalUnalloted = totalDrivers - totalAlloted;

    return Scaffold(

      appBar: AppBar(
        title: Text('Drivers', style: TextStyle(color: Colors.white,fontSize: SizeConfig.adaptiveFontSize(20))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<DriverViewModel>(

        builder: (context, viewModel, child) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!viewModel.hasFetchedData) {
              viewModel.clearAllData(); // Clear data when entering the page
              await viewModel.performRefresh(); // Fetch fresh data only once
              viewModel.hasFetchedData = true; // Prevent continuous refreshing
            }
          });

          return RefreshIndicator(
            onRefresh: () async {
              _searchQuery = ""; // Clear search query on manual refresh
              viewModel.clearAllData();
              await viewModel.performRefresh(); // Manually fetch fresh data
            },
            child: viewModel.isLoading && viewModel.pagedDrivers.isEmpty
                ? Center(child: CircularProgressIndicator())
                : viewModel.errorMessage.isNotEmpty
                ? ListView(
              physics: AlwaysScrollableScrollPhysics(),
              children: [
                Center(
                  child: Padding(
                    padding: SizeConfig.adaptivePadding(16.0),
                    child: Text(viewModel.errorMessage, style: TextStyle(color: Colors.red)),
                  ),
                ),
              ],
            )
                : viewModel.pagedDrivers.isEmpty
                ? ListView(
              physics: AlwaysScrollableScrollPhysics(),
              children: [
                Center(
                  child: Padding(
                    padding: SizeConfig.adaptivePadding(16.0),
                    child: Text("No Drivers found."),
                  ),
                ),
              ],
            )
                : Column(
              children: [
                _buildSearchField(viewModel),
                _buildStatistics(totalDrivers, totalVerified, totalUnverified, totalAlloted, totalUnalloted, viewModel),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: viewModel.pagedDrivers.length + (viewModel.hasMoreDrivers ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == viewModel.pagedDrivers.length && _searchQuery.isEmpty) {
                        return viewModel.hasMoreDrivers
                            ? Center(
                          child: Padding(
                            padding: SizeConfig.adaptivePadding(10.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                            : Center(
                          child: Padding(
                            padding: SizeConfig.adaptivePadding(10.0),
                            child: Text(
                              "No more Drivers to load",
                              style: TextStyle(color: Colors.grey, fontSize: SizeConfig.adaptiveFontSize(16.0)),
                            ),
                          ),
                        );
                      }
                      final driver = viewModel.pagedDrivers[index];
                      return _buildDriverCard(context, driver);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/driver-verification');
        },
        backgroundColor: Color(0xFF00559D),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchField(DriverViewModel viewModel) {
    return Padding(
      padding: EdgeInsets.all(SizeConfig.padding(8.0)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: double.infinity), // Ensure it takes full width
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.radius(8.0))),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: SizeConfig.padding(8.0), vertical: SizeConfig.padding(4.0)),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: _selectedSearchBy == 'Select Search By'
                          ? 'Search Drivers'
                          : 'Search by $_selectedSearchBy',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: Color(0xFF00559D)),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                        icon: Icon(Icons.clear, color: Colors.red ),
                        onPressed: () {
                          setState(() {
                            _searchQuery = "";
                            _selectedSearchBy = 'Select Search By';
                          });
                          viewModel.setSearchQuery("");
                          viewModel.setSearchCriteria(null);
                          viewModel.performRefresh();
                        },
                      )
                          : null,
                    ),
                    onChanged: (query) {
                      setState(() {
                        _searchQuery = query;
                      });

                      if (query.isEmpty) {
                        setState(() {
                          _selectedSearchBy = 'Select Search By';
                        });
                        viewModel.setSearchQuery("");
                        viewModel.setSearchCriteria(null);
                        viewModel.performRefresh();
                      } else {
                        viewModel.setSearchQuery(query);
                        if (_selectedSearchBy != 'Select Search By') {
                          viewModel.fetchDriversBySearchCriteria(
                              _getSearchKey(_selectedSearchBy), query);
                        } else {
                          viewModel.debounceSearch(query);
                        }
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.filter_list, color: Color(0xFF00559D)),
                  onPressed: _showSearchByDropdown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Show the search by dropdown on filter icon click
  // void _showSearchByDropdown() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: Text('Search By'),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ...['Select Search By', 'Driver Name', 'Driver Code', 'Driver Mobile No', 'Driver Aadhaar No', 'Driver License No']
  //               .map((value) => RadioListTile<String>(
  //             title: Text(value),
  //             value: value,
  //             groupValue: _selectedSearchBy,
  //             onChanged: (newValue) {
  //               setState(() {
  //                 _selectedSearchBy = newValue!;
  //               });
  //               Navigator.of(context).pop();
  //             },
  //           ))
  //               .toList(),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  void _showSearchByDropdown() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Consumer<DriverViewModel>(
          builder: (context, viewModel, child) {
            return Container(
              padding: SizeConfig.adaptivePadding(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Search By', style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18), fontWeight: FontWeight.bold)),
                  Divider(),
                  ...[
                    'Driver Name', 'Driver Code', 'Driver Mobile No', 'Driver Aadhaar No', 'Driver License No'
                  ].map((value) => RadioListTile<String>(
                    title: Text(value),
                    value: value,
                    groupValue: _selectedSearchBy,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedSearchBy = newValue!;
                      });
                      viewModel.setSearchCriteria(_getSearchKey(newValue!));
                      if (_searchQuery.isNotEmpty) {
                        viewModel.fetchDriversBySearchCriteria(
                            _getSearchKey(newValue!), _searchQuery);
                      }
                      Navigator.of(context).pop();
                    },
                  )),
                ],
              ),
            );
          },
        );
      },
    );
  }
  String? _getSearchKey(String criteria) {
    const searchCriteriaMap = {
      'Driver Name': 'driver_name',
      'Driver Code': 'driver_depot_code',
      'Driver Mobile No': 'driver_mobile',
      'Driver Aadhaar No': 'adhar_card',
      'Driver License No': 'driver_licence_no',

    };
    return searchCriteriaMap[criteria];
  }
  /// Helper method to create filter option buttons
  Widget _buildFilterOption(String label, int count) {
    return ListTile(
      title: Text('$label: $count'),
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
        final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
        driverViewModel.setFilter(_selectedFilter);
        Navigator.pop(context); // Close dialog after selection
      },
    );
  }

  /// Build the statistics section with two rows.
  // Widget _buildStatistics(int total, int verified, int unverified, int allotted, int unallotted, DriverViewModel viewModel) {
  //   return Padding(
  //     padding: SizeConfig.adaptivePadding(8.0),
  //     child: Column(
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             // Left: Verified and Allotted
  //             Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 _buildChip('Verified', verified, Colors.green.withOpacity(0.2), Colors.green, 'Verified',viewModel),
  //                 SizedBox(height: SizeConfig.adaptiveHeight(8.0)),// Add spacing between chips
  //                 _buildChip('Allotted', allotted, Colors.teal.withOpacity(0.2), Colors.teal, 'Allotted',viewModel),
  //               ],
  //             ),
  //             // Center: Total Drivers
  //             Expanded(
  //               child: Center(
  //                 child: _buildChip('Total Drivers', total, Colors.blue.withOpacity(0.2), Colors.blue, 'All', viewModel),
  //               ),
  //             ),
  //             // Right: Unverified and Unallotted
  //             Column(
  //               crossAxisAlignment: CrossAxisAlignment.end,
  //               children: [
  //                 _buildChip('Unverified', unverified, Colors.red.withOpacity(0.2), Colors.red, 'Unverified', viewModel),
  //                 SizedBox(height: SizeConfig.adaptiveHeight(8.0)), // Add spacing between chips
  //                 _buildChip('Unallotted', unallotted, Colors.brown.withOpacity(0.2), Colors.brown, 'Unallotted', viewModel),
  //               ],
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildStatistics(
      int total,
      int verified,
      int unverified,
      int allotted,
      int unallotted,
      DriverViewModel viewModel,
      ) {
    double screenWidth = SizeConfig.screenWidth;

    return Container(
      width: screenWidth,
      padding: SizeConfig.adaptivePadding(12.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double spacing = SizeConfig.adaptiveHeight(8.0);

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column (Verified, Allotted)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildChip('Verified', verified, Colors.green.withOpacity(0.2), Colors.green, 'Verified', viewModel),
                  SizedBox(height: spacing),
                  _buildChip('Allotted', allotted, Colors.teal.withOpacity(0.2), Colors.teal, 'Allotted', viewModel),
                ],
              ),

              // Center (Total Drivers)
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _buildChip(
                      'Total Drivers',
                      total,
                      Colors.blue.withOpacity(0.2),
                      Colors.blue,
                      'All',
                      viewModel,
                    ),
                  ),
                ),
              ),

              // Right column (Unverified, Unallotted)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildChip('Unverified', unverified, Colors.red.withOpacity(0.2), Colors.red, 'Unverified', viewModel),
                  SizedBox(height: spacing),
                  _buildChip('Unallotted', unallotted, Colors.brown.withOpacity(0.2), Colors.brown, 'Unallotted', viewModel),
                ],
              ),
            ],
          );
        },
      ),
    );
  }


  Widget _buildChip(String label, int count, Color fillColor, Color borderColor, String filter, DriverViewModel viewModel) {
    bool isSelected = _selectedFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
        // final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
        // driverViewModel.setFilter(_selectedFilter);
        // Update filter in ViewModel
        Future.delayed(Duration(milliseconds: 50), () {
          viewModel.setFilter(_selectedFilter);
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: SizeConfig.padding(12.0), vertical: SizeConfig.padding(8.0)),
        margin:  EdgeInsets.only(right: SizeConfig.margin(8.0)), // Space between chips
        decoration: BoxDecoration(
          color: isSelected ? borderColor : fillColor, // Fill color for the chip
          borderRadius: BorderRadius.circular(SizeConfig.radius(12.0)), // Rounded corners
          border: Border.all(color: borderColor, width: SizeConfig.width(1.5)), // Border with specified color and width
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, // Makes the chip size adapt to its content
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : borderColor,
                // color: borderColor, // Text color matches the border color
                fontWeight: FontWeight.bold,
                fontSize: SizeConfig.fontSize(14.0),
              ),
            ),
            SizedBox(width: SizeConfig.width(6.0)), // Space between label and count
            Text(
              count.toString(),
              style: TextStyle(
                color: isSelected ? Colors.white : borderColor,
                // color: borderColor, // Text color matches the border color
                fontSize: SizeConfig.fontSize(14.0),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildBadge(String value, Color fillColor, Color borderColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: SizeConfig.padding(10.0), vertical: SizeConfig.padding(6.0)),
      margin:  EdgeInsets.only(right: SizeConfig.margin(8.0)), // Space between badges if displayed side by side
      decoration: BoxDecoration(
        color: fillColor, // Background color of the badge
        borderRadius: BorderRadius.circular(SizeConfig.radius(12.0)), // Rounded corners
        border: Border.all(color: borderColor, width: SizeConfig.width(1.5)), // Border color and thickness
      ),
      child: Text(
        value,
        style: TextStyle(
          color: borderColor, // Text color matches the border
          fontWeight: FontWeight.bold,
          fontSize: SizeConfig.fontSize(14), // Adjust font size as needed
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  // Widget _buildDriverCard(BuildContext context, Driver driver) {
  //   final driverAllotment = driver.driverAllotment.toLowerCase();
  //   final allotmentColor = driverAllotment == 'allotted' ? Colors.green : Colors.red;
  //   final isVerified = driver.driverVerification.toLowerCase() == 'verified';
  //   final driverStatus = driver.driverStatus.toLowerCase();
  //   final statusColor = driverStatus == 'active'
  //       ? Colors.green
  //       : Colors.red;
  //
  //   return Card(
  //     margin: EdgeInsets.symmetric(vertical: SizeConfig.margin(10.0), horizontal: SizeConfig.margin(10.0)),
  //     child: Stack(
  //       children: [
  //         Column(
  //           children: [
  //             Container(
  //               alignment: Alignment.topCenter,
  //               padding: EdgeInsets.all(SizeConfig.padding(8.0)),
  //               child: GestureDetector(
  //                 onTap: () {
  //                   if (driver.photoFile != null && driver.photoFile!.isNotEmpty) {
  //                     showDialog(
  //                       context: context,
  //                       builder: (BuildContext context) {
  //                         return Dialog(
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
  //                           ),
  //                           child: Container(
  //                             width: double.infinity,
  //                             height: SizeConfig.height(0.7 * 812),
  //                             child: Stack(
  //                               children: [
  //                                 driver.photoFile != null && driver.photoFile!.isNotEmpty
  //                                     ? Image.network(
  //                                   driver.photoFile!,
  //                                   fit: BoxFit.contain,
  //                                   errorBuilder: (context, error, stackTrace) {
  //                                     return Center(
  //                                       child: Column(
  //                                         mainAxisSize: MainAxisSize.min,
  //                                         children: [
  //                                           Icon(Icons.person, size: SizeConfig.iconSize(100), color: Colors.grey),
  //                                           SizedBox(height: SizeConfig.height(10.0)),
  //                                           Text(
  //                                             'Failed to load image',
  //                                             style: TextStyle(fontSize: SizeConfig.fontSize(16), color: Colors.grey),
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     );
  //                                   },
  //                                 )
  //                                     : Center(
  //                                   child: Column(
  //                                     mainAxisSize: MainAxisSize.min,
  //                                     children: [
  //                                       Icon(Icons.person, size: SizeConfig.iconSize(100), color: Colors.grey),
  //                                       SizedBox(height: SizeConfig.height(10.0)),
  //                                       Text(
  //                                         'No image available',
  //                                         style: TextStyle(fontSize: SizeConfig.fontSize(16), color: Colors.grey),
  //                                       ),
  //                                     ],
  //                                   ),
  //                                 ),
  //                                 Positioned(
  //                                   top: SizeConfig.height(8.0),
  //                                   right: SizeConfig.width(8.0),
  //                                   child: IconButton(
  //                                     icon: Icon(Icons.close, color: Colors.red),
  //                                     onPressed: () => Navigator.of(context).pop(),
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         );
  //                       },
  //                     );
  //                   }
  //                 },
  //                 child: CircleAvatar(
  //                   radius: SizeConfig.radius(40),
  //                   backgroundColor: Colors.grey[300], // Light grey background
  //                   backgroundImage: driver.photoFile != null && driver.photoFile!.isNotEmpty
  //                       ? NetworkImage(driver.photoFile!)
  //                       : null,
  //                   child: driver.photoFile == null || driver.photoFile!.isEmpty
  //                       ? Icon(Icons.person, size: SizeConfig.iconSize(40), color: Colors.white)
  //                       : null,
  //                 ),
  //               ),
  //             ),
  //             ListTile(
  //               onTap: () {
  //                 Navigator.pushNamed(context, '/driver-detail', arguments: driver);
  //               },
  //               title: Text(
  //                 driver.driverName,
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.bold,
  //                   fontSize: SizeConfig.fontSize(20),
  //                   color: isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
  //                 ),
  //               ),
  //               subtitle: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   _buildInfoRow('License No', driver.driverLicenseNo),
  //                   _buildInfoRow('Driver Depot Code', driver.driverDepotCode),
  //
  //                   Padding(
  //                     padding: EdgeInsets.symmetric(vertical: SizeConfig.padding(8.0)),
  //                     child: Row(
  //                       children: [
  //                         _buildBadge(
  //                           driver.driverStatus, // Value to display inside the badge
  //                           statusColor.withOpacity(0.2), // Fill color
  //                           statusColor, // Border and text color
  //                         ),
  //                         _buildBadge(
  //                           driver.driverAllotment, // Value to display inside the badge
  //                           allotmentColor.withOpacity(0.2), // Fill color
  //                           allotmentColor, // Border and text color
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                   // Padding(
  //                   //   padding:  EdgeInsets.only(top: SizeConfig.padding(8.0)),
  //                   //   child: Row(
  //                   //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   //     children: [
  //                   //       ElevatedButton(
  //                   //         onPressed: () {
  //                   //           String statusMessage = driver.driverStatus == 'Active'
  //                   //               ? 'Are you sure you want to change status to Inactive?'
  //                   //               : 'Are you sure you want to change status to Active?';
  //                   //           showCustomBottomSheet(
  //                   //             context: context,
  //                   //             message: statusMessage,
  //                   //             onConfirm: () async {
  //                   //               await _changeDriverStatus(context, driver);
  //                   //             },
  //                   //             onCancel: () => Navigator.pop(context),
  //                   //           );
  //                   //         },
  //                   //         style: ElevatedButton.styleFrom(
  //                   //           backgroundColor: const Color(0xFF00559D),
  //                   //           shape: RoundedRectangleBorder(
  //                   //             borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
  //                   //           ),
  //                   //         ),
  //                   //         child: Text(
  //                   //           _getLeftButtonLabel(driver),
  //                   //           style: const TextStyle(color: Colors.white),
  //                   //         ),
  //                   //       ),
  //                   //       ElevatedButton(
  //                   //         onPressed: () {
  //                   //           _handleRightButtonAction(context, driver);
  //                   //         },
  //                   //         style: ElevatedButton.styleFrom(
  //                   //           foregroundColor: Colors.white,
  //                   //           backgroundColor: _getRightButtonLabel(driver).buttonColor,
  //                   //         ),
  //                   //         child: Row(
  //                   //           children: [
  //                   //             Text(
  //                   //               _getRightButtonLabel(driver).label,
  //                   //               style: TextStyle(color: Colors.white),
  //                   //             ),
  //                   //             if (_getRightButtonLabel(driver).hasPendingBadge)
  //                   //               Padding(
  //                   //                 padding: EdgeInsets.only(left: SizeConfig.padding(8.0)),
  //                   //                 child: Container(
  //                   //                   padding: EdgeInsets.all(SizeConfig.padding(4.0)),
  //                   //                   decoration: BoxDecoration(
  //                   //                     color: Colors.red,
  //                   //                     shape: BoxShape.circle,
  //                   //                   ),
  //                   //                   child: Icon(
  //                   //                     Icons.error,
  //                   //                     color: Colors.white,
  //                   //                     size: SizeConfig.iconSize(18.0),
  //                   //                   ),
  //                   //                 ),
  //                   //               ),
  //                   //           ],
  //                   //         ),
  //                   //       ),
  //                   //     ],
  //                   //   ),
  //                   // ),
  //                   Padding(
  //                     padding: EdgeInsets.only(top: SizeConfig.padding(8.0)),
  //                     child: Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         Flexible(
  //                           child: ElevatedButton(
  //                             onPressed: () {
  //                               String statusMessage = driver.driverStatus == 'Active'
  //                                   ? 'Are you sure you want to change status to Inactive?'
  //                                   : 'Are you sure you want to change status to Active?';
  //                               showCustomBottomSheet(
  //                                 context: context,
  //                                 message: statusMessage,
  //                                 onConfirm: () async {
  //                                   await _changeDriverStatus(context, driver);
  //                                 },
  //                                 onCancel: () => Navigator.pop(context),
  //                               );
  //                             },
  //                             style: ElevatedButton.styleFrom(
  //                               backgroundColor: const Color(0xFF00559D),
  //                               shape: RoundedRectangleBorder(
  //                                 borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
  //                               ),
  //                             ),
  //                             child: Text(
  //                               _getLeftButtonLabel(driver),
  //                               style: const TextStyle(color: Colors.white),
  //                             ),
  //                           ),
  //                         ),
  //                         SizedBox(width: SizeConfig.width(10.0)), // Dynamic spacing between buttons
  //                         Flexible(
  //                           child: ElevatedButton(
  //                             onPressed: () {
  //                               _handleRightButtonAction(context, driver);
  //                             },
  //                             style: ElevatedButton.styleFrom(
  //                               foregroundColor: Colors.white,
  //                               backgroundColor: _getRightButtonLabel(driver).buttonColor,
  //                             ),
  //                             child: Row(
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 Text(
  //                                   _getRightButtonLabel(driver).label,
  //                                   style: TextStyle(color: Colors.white),
  //                                 ),
  //                                 if (_getRightButtonLabel(driver).hasPendingBadge)
  //                                   Padding(
  //                                     padding: EdgeInsets.only(left: SizeConfig.padding(3.0)),
  //                                     child: Container(
  //                                       padding: EdgeInsets.all(SizeConfig.padding(2.0)),
  //                                       decoration: const BoxDecoration(
  //                                         color: Colors.red,
  //                                         shape: BoxShape.circle,
  //                                       ),
  //                                       child: Icon(
  //                                         Icons.error,
  //                                         color: Colors.white,
  //                                         size: SizeConfig.iconSize(16.0).clamp(12.0, 24.0), // Ensures size stays within a safe range
  //                                       ),
  //
  //                                     ),
  //                                   ),
  //                               ],
  //                             ),
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   )
  //
  //                 ],
  //               ),
  //               trailing: Icon(Icons.arrow_forward_ios, color: Colors.blue),
  //             ),
  //           ],
  //         ),
  //         Positioned(
  //           top: SizeConfig.height(8),
  //           right: SizeConfig.width(8),
  //           child: _buildVerificationBadge(driver.driverVerification),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildDriverCard(BuildContext context, Driver driver) {
  //   final driverAllotment = driver.driverAllotment.toLowerCase();
  //   final allotmentColor = driverAllotment == 'allotted' ? Colors.green : Colors.red;
  //   final isVerified = driver.driverVerification.toLowerCase() == 'verified';
  //   final driverStatus = driver.driverStatus.toLowerCase();
  //   final statusColor = driverStatus == 'active' ? Colors.green : Colors.red;
  //
  //   return Card(
  //     margin: EdgeInsets.all(SizeConfig.margin(10.0)),
  //     child: Stack(
  //       children: [
  //         Padding(
  //           padding: EdgeInsets.all(SizeConfig.padding(10.0)),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             children: [
  //               // Profile Image with Tap Gesture
  //               GestureDetector(
  //                 onTap: () {
  //                   if (driver.photoFile != null && driver.photoFile!.isNotEmpty) {
  //                     showDialog(
  //                       context: context,
  //                       builder: (BuildContext context) {
  //                         return Dialog(
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
  //                           ),
  //                           child: SizedBox(
  //                             width: double.infinity,
  //                             height: SizeConfig.height(0.7 * 812),
  //                             child: Stack(
  //                               children: [
  //                                 driver.photoFile != null && driver.photoFile!.isNotEmpty
  //                                     ? Image.network(
  //                                   driver.photoFile!,
  //                                   fit: BoxFit.contain,
  //                                   errorBuilder: (context, error, stackTrace) {
  //                                     return _buildPlaceholderImage();
  //                                   },
  //                                 )
  //                                     : _buildPlaceholderImage(),
  //                                 Positioned(
  //                                   top: SizeConfig.height(8.0),
  //                                   right: SizeConfig.width(8.0),
  //                                   child: IconButton(
  //                                     icon: Icon(Icons.close, color: Colors.red),
  //                                     onPressed: () => Navigator.of(context).pop(),
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         );
  //                       },
  //                     );
  //                   }
  //                 },
  //                 child: CircleAvatar(
  //                   radius: SizeConfig.radius(40),
  //                   backgroundColor: Colors.grey[300],
  //                   backgroundImage: driver.photoFile != null && driver.photoFile!.isNotEmpty
  //                       ? NetworkImage(driver.photoFile!)
  //                       : null,
  //                   child: driver.photoFile == null || driver.photoFile!.isEmpty
  //                       ? Icon(Icons.person, size: SizeConfig.iconSize(40), color: Colors.white)
  //                       : null,
  //                 ),
  //               ),
  //
  //               // Name and Status Badges
  //               Padding(
  //                 padding: EdgeInsets.symmetric(vertical: SizeConfig.padding(8.0)),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: [
  //                     Text(
  //                       driver.driverName,
  //                       style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: SizeConfig.fontSize(18.0),
  //                         color: isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
  //                       ),
  //                     ),
  //                     SizedBox(height: SizeConfig.height(6.0)),
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.center,
  //                       children: [
  //                         _buildBadge(driver.driverStatus, statusColor.withOpacity(0.2), statusColor),
  //                         SizedBox(width: SizeConfig.width(6.0)),
  //                         _buildBadge(driver.driverAllotment, allotmentColor.withOpacity(0.2), allotmentColor),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //
  //               // License & Depot Code
  //               _buildInfoRow('License No', driver.driverLicenseNo),
  //               _buildInfoRow('Depot Code', driver.driverDepotCode),
  //
  //               // Buttons (Fully Responsive)
  //               Padding(
  //                 padding: EdgeInsets.only(top: SizeConfig.padding(10.0)),
  //                 child: Row(
  //                   children: [
  //                     Expanded(
  //                       child: ElevatedButton(
  //                         onPressed: () {
  //                           String statusMessage = driver.driverStatus == 'active'
  //                               ? 'Are you sure you want to change status to Inactive?'
  //                               : 'Are you sure you want to change status to Active?';
  //                           showCustomBottomSheet(
  //                             context: context,
  //                             message: statusMessage,
  //                             onConfirm: () async {
  //                               await _changeDriverStatus(context, driver);
  //                             },
  //                             onCancel: () => Navigator.pop(context),
  //                           );
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: const Color(0xFF00559D),
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
  //                           ),
  //                         ),
  //                         child: FittedBox(
  //                           child: Text(
  //                             _getLeftButtonLabel(driver),
  //                             style: const TextStyle(color: Colors.white),
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                     SizedBox(width: SizeConfig.width(8.0)), // Dynamic spacing
  //                     Expanded(
  //                       child: ElevatedButton(
  //                         onPressed: () {
  //                           _handleRightButtonAction(context, driver);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           foregroundColor: Colors.white,
  //                           backgroundColor: _getRightButtonLabel(driver).buttonColor,
  //                         ),
  //                         child: FittedBox(
  //                           child: Row(
  //                             children: [
  //                               Text(
  //                                 _getRightButtonLabel(driver).label,
  //                                 style: const TextStyle(color: Colors.white),
  //                               ),
  //                               if (_getRightButtonLabel(driver).hasPendingBadge)
  //                                 Padding(
  //                                   padding: EdgeInsets.only(left: SizeConfig.padding(3.0)),
  //                                   child: Container(
  //                                     padding: EdgeInsets.all(SizeConfig.padding(2.0)),
  //                                     decoration: const BoxDecoration(
  //                                       color: Colors.red,
  //                                       shape: BoxShape.circle,
  //                                     ),
  //                                     child: Icon(
  //                                       Icons.error,
  //                                       color: Colors.white,
  //                                       size: SizeConfig.iconSize(16.0).clamp(12.0, 24.0),
  //                                     ),
  //                                   ),
  //                                 ),
  //                             ],
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         // Verification Badge Positioned at the Top Right
  //         Positioned(
  //           top: SizeConfig.height(8),
  //           right: SizeConfig.width(8),
  //           child: _buildVerificationBadge(driver.driverVerification),
  //         ),
  //         // iOS Arrow Icon (Centered on the Right)
  //         Positioned.fill(
  //           child: Align(
  //             alignment: Alignment.centerRight,
  //             child: Padding(
  //               padding: EdgeInsets.only(right: SizeConfig.width(12.0)),
  //               child: Icon(
  //                 Icons.arrow_forward_ios,
  //                 color: Colors.blue,
  //                 size: SizeConfig.iconSize(18.0),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

// Helper Function for Placeholder Image

  Widget _buildDriverCard(BuildContext context, Driver driver) {
    final driverAllotment = driver.driverAllotment.toLowerCase();
    final allotmentColor = driverAllotment == 'allotted' ? Colors.green : Colors.red;
    final isVerified = driver.driverVerification.toLowerCase() == 'verified';
    final driverStatus = driver.driverStatus.toLowerCase();
    final statusColor = driverStatus == 'active' ? Colors.green : Colors.red;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/driver-detail', arguments: driver);
      },
      child: Card(
        margin: EdgeInsets.all(SizeConfig.margin(10.0)),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(SizeConfig.padding(10.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Image
                  GestureDetector(
                    onTap: () {
                      if (driver.photoFile != null && driver.photoFile!.isNotEmpty) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return Dialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                height: SizeConfig.height(0.7 * 812),
                                child: Stack(
                                  children: [
                                    Image.network(
                                      driver.photoFile!,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) {
                                        return _buildPlaceholderImage();
                                      },
                                    ),
                                    Positioned(
                                      top: SizeConfig.height(8.0),
                                      right: SizeConfig.width(8.0),
                                      child: IconButton(
                                        icon: Icon(Icons.close, color: Colors.red),
                                        onPressed: () => Navigator.of(context).pop(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }
                    },
                    child: CircleAvatar(
                      radius: SizeConfig.radius(40),
                      backgroundColor: Colors.grey[300],
                      backgroundImage: driver.photoFile != null && driver.photoFile!.isNotEmpty
                          ? NetworkImage(driver.photoFile!)
                          : null,
                      child: driver.photoFile == null || driver.photoFile!.isEmpty
                          ? Icon(Icons.person, size: SizeConfig.iconSize(40), color: Colors.white)
                          : null,
                    ),
                  ),

                  // Name and Status Badges
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: SizeConfig.padding(8.0)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          driver.driverName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: SizeConfig.fontSize(18.0),
                            color: isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
                          ),
                        ),
                        SizedBox(height: SizeConfig.height(6.0)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildBadge(driver.driverStatus, statusColor.withOpacity(0.2), statusColor),
                            SizedBox(width: SizeConfig.width(6.0)),
                            _buildBadge(driver.driverAllotment, allotmentColor.withOpacity(0.2), allotmentColor),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // License & Depot Code
                  _buildInfoRow('License No', driver.driverLicenseNo),
                  _buildInfoRow('Driver Code', driver.driverDepotCode),

                  // Buttons (Status & Actions)
                  Padding(
                    padding: EdgeInsets.only(top: SizeConfig.padding(10.0)),
                    child: Row(
                      children: [
                        // Left Button: Change Status
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              String statusMessage = driver.driverStatus == 'active'
                                  ? 'Are you sure you want to change status to Inactive?'
                                  : 'Are you sure you want to change status to Active?';
                              showCustomBottomSheet(
                                context: context,
                                message: statusMessage,
                                onConfirm: () async {
                                  await _changeDriverStatus(context, driver);
                                },
                                onCancel: () => Navigator.pop(context),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00559D),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
                              ),
                            ),
                            child: FittedBox(
                              child: Text(
                                _getLeftButtonLabel(driver),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: SizeConfig.width(8.0)), // Spacer

                        // Right Button: Actions
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              _handleRightButtonAction(context, driver);
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: _getRightButtonLabel(driver).buttonColor,
                            ),
                            child: FittedBox(
                              child: Row(
                                children: [
                                  Text(
                                    _getRightButtonLabel(driver).label,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  if (_getRightButtonLabel(driver).hasPendingBadge)
                                    Padding(
                                      padding: EdgeInsets.only(left: SizeConfig.padding(3.0)),
                                      child: Container(
                                        padding: EdgeInsets.all(SizeConfig.padding(2.0)),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.error,
                                          color: Colors.white,
                                          size: SizeConfig.iconSize(16.0).clamp(12.0, 24.0),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Verification Badge
            Positioned(
              top: SizeConfig.height(8),
              right: SizeConfig.width(8),
              child: _buildVerificationBadge(driver.driverVerification),
            ),

            // Navigation Arrow (like ListTile's arrow)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: SizeConfig.width(12.0)),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.blue,
                    size: SizeConfig.iconSize(18.0),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildPlaceholderImage() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person, size: SizeConfig.iconSize(100), color: Colors.grey),
          SizedBox(height: SizeConfig.height(10.0)),
          Text(
            'No image available',
            style: TextStyle(fontSize: SizeConfig.fontSize(16), color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Future<void> _changeDriverStatus(BuildContext context, Driver driver) async {
    try {
      Navigator.pop(context);
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }
      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'changeStatus.php',
        body: {
          'type': 'driver',
          'id': driver.driverId,
          'update': 'driver_status',
          'token': token,
        },
        onSuccess: (data) => data

    );
      print('Response: $response');
      print('Driver Status: ${response['driver_status']}');

      if (response['status'] == 'success' && response.containsKey('driver_status')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status updated successfully!')),
        );
        // Refresh driver data
        final viewModel = Provider.of<DriverViewModel>(context, listen: false);
        await viewModel.performRefresh();

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: ${response['message'] ?? 'Unknown error'}')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update status. Please try again later.')),
      );
    }
  }

  void _handleRightButtonAction(BuildContext context, Driver driver) {
    if (driver.driverAllotment.toLowerCase() == 'allotted' &&
        driver.driverVerification.toLowerCase() == 'verified') {
      String allotmentMessage = 'Are you sure! you want to Deallocate the Driver?';
      showCustomBottomSheet(
        context: context,
        message: allotmentMessage,
        onConfirm: () async {
          _deallocateDriver(driver);
        },
        onCancel: () => Navigator.pop(context),
      );
      // _deallocateDriver(driver);
    } else if (_getRightButtonLabel(driver).label == 'Update Details') {
      Navigator.pushNamed(context, '/driver-detail', arguments: driver);
    } else {
      _verifyDriver(context, driver);
    }

  }


  /// Build an info row for driver details.
  // Widget _buildInfoRow(String label, String value,
  //     {Color textColor = Colors.black, bool bordered = false}) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 4.0),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Text(label, style: TextStyle(color: Colors.black)),
  //         Container(
  //           decoration: bordered
  //               ? BoxDecoration(
  //             border: Border.all(color: textColor),
  //             borderRadius: BorderRadius.circular(4.0),
  //           )
  //               : null,
  //           padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
  //           child: Text(
  //             value,
  //             style: TextStyle(
  //               fontWeight: FontWeight.bold,
  //               color: textColor,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildInfoRow(String label, String value, {Color? textColor, bool bordered = false}) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(vertical: SizeConfig.padding(4.0)),
  //     child: Container(
  //       decoration: BoxDecoration(
  //         border: bordered
  //             ? Border(bottom: BorderSide(color: Colors.grey.shade300, width: SizeConfig.width(1.0)))
  //             : null,
  //       ),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(
  //             label,
  //             style: TextStyle(
  //               fontWeight: FontWeight.bold,
  //               color: textColor ?? Colors.black,// Make label bold
  //               fontSize: SizeConfig.fontSize(18.0), // Font size for label
  //             ),
  //           ),
  //           Text(
  //             value,
  //             style: TextStyle(
  //               color: Colors.grey.shade600, // Greyish color for the label
  //               fontSize: SizeConfig.fontSize(18.0), // Font size for value
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildInfoRow(String label, String value, {Color? textColor, bool bordered = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.padding(4.0)),
      child: Container(
        decoration: BoxDecoration(
          border: bordered
              ? Border(bottom: BorderSide(color: Colors.grey.shade300, width: SizeConfig.width(1.0)))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start, // Align text at the top to prevent misalignment
          children: [
            Expanded(
              flex: 2, // Adjusts the proportion of space given to label
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textColor ?? Colors.black,
                  fontSize: SizeConfig.fontSize(16.0), // Responsive font size
                ),
                overflow: TextOverflow.ellipsis, // Prevents overflow
                maxLines: 2, // Allows wrapping for long labels
              ),
            ),
            SizedBox(width: SizeConfig.width(8.0)), // Responsive spacing
            Expanded(
              flex: 3, // Adjusts the proportion of space given to value
              child: Text(
                value,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: SizeConfig.fontSize(16.0),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2, // Allows wrapping for long values
                textAlign: TextAlign.right, // Align values to the right
              ),
            ),
          ],
        ),
      ),
    );
  }




  /// Get the filter message for display
  String _getFilterMessage() {
    switch (_selectedFilter) {
      case 'Verified':
        return 'Showing Verified Drivers';
      case 'Unverified':
        return 'Showing Unverified Drivers';
      case 'Allotted':
        return 'Showing Allotted Drivers';
      case 'Unallotted':
        return 'Showing Unallotted Drivers';
      default:
        return 'Showing All Drivers';
    }
  }

  String _getLeftButtonLabel(driver) {
    if (driver.driverStatus == 'Active') {
      return 'Inactivate Status';
    } else if (driver.driverStatus == 'InActive') {
      return 'Activate Status';
    }
    return '';
  }

  ButtonDetails _getRightButtonLabel(Driver driver) {
    // List of required fields
    List<String> requiredFields = [
      driver.aadhaarCard ?? '', // Use '' if it's null
      driver.driverMobile ?? '', // Use '' if it's null
      driver.driverLicenseNo ?? '', // Use '' if it's null
      driver.driverDepotCode ?? '', // Use '' if it's null
      driver.driverName ?? '', // Use '' if it's null
    ];

    // Check if any field is empty
    bool hasPendingDetails = requiredFields.any((field) => field.isEmpty);

    // Debugging: Print individual driver details
    print('Driver Details:');
    print('Adhar Card: ${driver.aadhaarCard}');
    print('Driver Mobile: ${driver.driverMobile}');
    print('Driver License No: ${driver.driverLicenseNo}');
    print('Driver Depot Code: ${driver.driverDepotCode}');
    print('Driver Name: ${driver.driverName}');
    print('Is OTP Verified: ${driver.isOtpVerified}');
    print('Has Pending Details: $hasPendingDetails');

    // Determine button text, badge, and color
    if (driver.driverAllotment == 'Allotted' && driver.driverVerification.toLowerCase() == 'verified') {
      return ButtonDetails(
        label: 'Deallocate Driver',
        hasPendingBadge: false,
        hasVerifyBadge: false,
        buttonColor: Color(0xFF00559D), // Color for deallocate
      );
    } else if (driver.driverAllotment != 'Allotted' &&
        driver.driverVerification != 'verified' &&
        !hasPendingDetails) {
      return ButtonDetails(
        label: 'Verify Driver',
        hasPendingBadge: false,
        hasVerifyBadge: true,
        buttonColor: Colors.teal, // Color for verify
      );
    } else if (hasPendingDetails) {
      return ButtonDetails(
        label: 'Update Details',
        hasPendingBadge: true,// Pending badge is shown
        hasVerifyBadge: false,
        buttonColor: Colors.orange, // Color for pending update
      );
    }

    return ButtonDetails(
      label: '',
      hasPendingBadge: false,
      hasVerifyBadge: false,
      buttonColor: Colors.grey, // Default color
    );
  }
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _verifyDriver(BuildContext context, Driver driver) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final requestBody = {
        'type': 'driver',
        'id': driver.driverId,
        'update': 'driver_verification',
        'token': token,
      };
      print('Request body: $requestBody');

      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'changeStatus.php',
        body: requestBody,
        onSuccess: (data) => data,
      );

      print('API Response: $response');

      if (response['status'] == 'success') {
        messenger.showSnackBar(
          const SnackBar(content: Text('Driver Verified successfully!'),
              backgroundColor: Colors.green),
        );

        // Refresh driver data
        final viewModel = Provider.of<DriverViewModel>(context, listen: false);
        await viewModel.performRefresh();
      } else {
        // Handle server errors (like status code 500 with JSON error)
        final errorMessage = response['message'] ?? 'Unknown error occurred.';
        messenger.showSnackBar(
          SnackBar(content: Text('Failed to verify: $errorMessage'),
              backgroundColor: Colors.red),
        );
      }
    }catch (error) {
      final msg = error.toString().replaceAll('Exception:', '').trim();

      messenger.showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red,
        ),
      );
    }
    // } catch (error) {
    //   print('Caught error: $error');
    //
    //   // Check if error contains server response (like status 500 with JSON body)
    //   if (error is Exception && error.toString().contains('status code 500')) {
    //     try {
    //       final errorJson = RegExp(r'({.*})').firstMatch(error.toString())?.group(0);
    //       if (errorJson != null) {
    //         final errorResponse = json.decode(errorJson);
    //         messenger.showSnackBar(
    //           SnackBar(content: Text('${errorResponse['message']}'),backgroundColor: Colors.red),
    //         );
    //         return;
    //       }
    //     } catch (e) {
    //       print('Failed to parse error JSON: $e');
    //     }
    //   }
    //
    //   // Fallback for unexpected errors
    //   messenger.showSnackBar(
    //     SnackBar(content: Text('Unexpected error: ${error.toString()}')),
    //   );
    // }
  }

  Future<void> _deallocateDriver(Driver driver) async {
    Navigator.pop(context);
    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'changeStatus.php',
        body: {
          'type': 'driver',
          'id': driver.driverId,
          'update': 'driver_allotment',
          'token': token,
        },
        onSuccess: (data) => data,
      );

      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Driver Deallocated successfully')),
        );

        // Refresh driver data
        final viewModel = Provider.of<DriverViewModel>(context, listen: false);
        await viewModel.performRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to deallocate: ${response['message'] ?? 'Unknown error'}')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${error.toString()}')),
      );
    }
  }
}
