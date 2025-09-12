// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../view_models/Dashboard/Opeartions_ViewModel/GateActivityViewModel.dart';
//
// class GateActivityPage extends StatefulWidget {
//   @override
//   _GateActivityPageState createState() => _GateActivityPageState();
// }
//
// class _GateActivityPageState extends State<GateActivityPage> {
//   TextEditingController _busNumberController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white), // iOS-like back icon
//           onPressed: () {
//             Navigator.pop(context); // Pop the current screen
//           },
//         ),
//         title: Text(
//           'Gate Activity Management',
//           style: TextStyle(color: Colors.white), // White title text
//         ),
//       ),
//       body: Consumer<GateActivityViewModel>(
//         builder: (context, viewModel, child) {
//           return Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Card(
//                   elevation: 4.0, // Card elevation
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: _busNumberController,
//                             decoration: InputDecoration(
//                               labelText: 'Search Bus Number',
//                               border: InputBorder.none, // No border for the TextField
//                               hintText: 'Enter bus number',
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           icon: Icon(Icons.search),
//                           onPressed: () {
//                             if (_busNumberController.text.isNotEmpty) {
//                               viewModel.fetchGateActivities(_busNumberController.text);
//                             }
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               if (viewModel.isLoading)
//                 Center(child: CircularProgressIndicator()),
//               if (viewModel.errorMessage.isNotEmpty)
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Text(
//                     viewModel.errorMessage,
//                     style: TextStyle(color: Colors.red, fontSize: 16),
//                   ),
//                 ),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: viewModel.gateActivities.length,
//                   itemBuilder: (context, index) {
//                     final activity = viewModel.gateActivities[index];
//                     return Card(
//                       margin: EdgeInsets.all(8.0),
//                       elevation: 4.0,
//                       child: InkWell(
//                         onTap: () {
//                           // Handle card tap here
//                           showDialog(
//                             context: context,
//                             builder: (context) {
//                               return AlertDialog(
//                                 title: Text('Activity Details'),
//                                 content: Text(
//                                   'Bus Number: ${activity.busNumber}\nActivity: ${activity.activity}',
//                                 ),
//                                 actions: [
//                                   TextButton(
//                                     onPressed: () => Navigator.pop(context),
//                                     child: Text('Close'),
//                                   ),
//                                 ],
//                               );
//                             },
//                           );
//                         },
//                         child: ListTile(
//                           title: Text(
//                             activity.busNumber,
//                             style: TextStyle(fontWeight: FontWeight.bold),
//                           ),
//                           subtitle: Text(activity.activity),
//                           trailing: Icon(Icons.arrow_forward_ios),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
