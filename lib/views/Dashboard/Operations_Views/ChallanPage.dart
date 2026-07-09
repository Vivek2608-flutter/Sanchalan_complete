import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';

import '../../../view_models/Dashboard/Opeartions_ViewModel/ChallanViewModel.dart';
import '../../../widgets/RefreshWidget.dart';


class ChallanPage extends StatefulWidget {
  @override
  _ChallanPageState createState() => _ChallanPageState();
}

class _ChallanPageState extends State<ChallanPage> {
  TextEditingController _busNumberController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: "Challan",
      ),
      // appBar: AppBar(
      //   backgroundColor: Color(0xFF00559D),
      //   leading: IconButton(
      //     icon: Icon(Icons.arrow_back_ios, color: Colors.white), // iOS-like back icon
      //     onPressed: () {
      //       Navigator.pop(context); // Pop the current screen
      //     },
      //   ),
      //   title: Text(
      //     'Challan',
      //     style: TextStyle(color: Colors.white), // White title text
      //   ),
      // ),
      body: Consumer<ChallanViewModel>(
        builder: (context, viewModel, child) {
          return RefreshWidget(
              onRefresh: () async {
                if (_busNumberController.text.isNotEmpty) {
                  await viewModel.fetchChallans(_busNumberController.text);
                }
              },
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 4.0,  // Card elevation
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _busNumberController,
                              decoration: InputDecoration(
                                labelText: 'Search Bus Number',
                                border: InputBorder.none,  // No border for the TextField
                                hintText: 'Enter bus number',
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.search),
                            onPressed: () {
                              if (_busNumberController.text.isNotEmpty) {
                                viewModel.fetchChallans(_busNumberController.text);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (viewModel.isLoading)
                  Center(child: CircularProgressIndicator()),
                if (viewModel.errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      viewModel.errorMessage,
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: viewModel.challans.length,
                    itemBuilder: (context, index) {
                      final challan = viewModel.challans[index];
                      return Card(
                        margin: EdgeInsets.all(8.0),
                        elevation: 4.0,
                        child: ListTile(
                          title: Text(challan.busNumber),
                          subtitle: Text('Amount: ${challan.amount} - Reason: ${challan.reason}'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
