import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';

import '../../../../Utils/size_config.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Infraction_Activity/InfractionActivityViewModel.dart';
import 'InfractionActivityDetails.dart';

class InfractionActivityPage extends StatefulWidget {
  @override
  _InfractionActivityPageState createState() => _InfractionActivityPageState();
}

class _InfractionActivityPageState extends State<InfractionActivityPage> {
  TextEditingController _searchController = TextEditingController();
  TextEditingController _dateController = TextEditingController(
    text: DateTime.now().toIso8601String().split('T')[0],
  );
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InfractionActivityViewModel>(context, listen: false).fetchInfractionData(date: _dateController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return Scaffold(
      appBar: CommonAppBar(
        title: "Infraction Activity",
      ),
      body: Consumer<InfractionActivityViewModel>(
        builder: (context, viewModel, child) {
          final filteredVehicles = viewModel.vehicles.where((vehicle) {
            return vehicle.registration.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Card(
                      margin: EdgeInsets.all(SizeConfig.adaptiveHeight(12.0)),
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
                  Expanded(
                    child: Card(
                      margin: EdgeInsets.all(SizeConfig.adaptiveHeight(12.0)),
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
                              Provider.of<InfractionActivityViewModel>(context, listen: false)
                                  .fetchInfractionData(date: _dateController.text);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    String currentDate = DateTime.now().toIso8601String().split('T')[0];
                    setState(() {
                      _dateController.text = currentDate; // Update the date field
                    });
                    await Provider.of<InfractionActivityViewModel>(context, listen: false)
                        .fetchInfractionData(date: currentDate);

                  },
                  child: viewModel.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : filteredVehicles.isEmpty
                      ? Center(child: Text("No vehicles found"))
                      : ListView.builder(
                    itemCount: filteredVehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = filteredVehicles[index];
                      return GestureDetector(
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InfractionActivityDetails(
                                vehicleNumber: vehicle.registration,
                              ),
                            ),
                          );

                          // ✅ FIX: InfractionActivityDetails ab
                          // {'success': true, 'date': '...'} return karta hai

                          if (result is Map && result['success'] == true) {
                            final String? submittedDate =
                            result['date'] as String?;

                            if (submittedDate != null &&
                                submittedDate.isNotEmpty) {
                              setState(() {
                                _dateController.text = submittedDate;
                              });
                            }

                            await Provider.of<InfractionActivityViewModel>(
                              context,
                              listen: false,
                            ).fetchInfractionData(
                              date: _dateController.text,
                            );
                          }
                        },

                        child: Card(
                          margin: EdgeInsets.symmetric(
                            horizontal: SizeConfig.adaptiveWidth(12.0),
                            vertical: SizeConfig.adaptiveHeight(6.0),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(SizeConfig.adaptiveHeight(12.0)),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.directions_bus_filled_outlined,
                                                color: Colors.blue,
                                                size: SizeConfig.adaptiveFontSize(28.0),
                                              ),
                                              SizedBox(width: SizeConfig.adaptiveWidth(12.0)),
                                              Text(
                                                vehicle.registration,
                                                style: TextStyle(
                                                  color: Colors.blueGrey,
                                                  fontSize: SizeConfig.adaptiveFontSize(18.0),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
                                          _buildInfoRow('ID', vehicle.vehicleId?.toString() ?? 'N/A'),
                                          _buildInfoRow('Date', vehicle.date ?? 'N/A'),
                                          _buildInfoRow(
                                            'Status',
                                            vehicle.status ?? 'Unknown',
                                            isStatus: true,
                                            statusColor: vehicle.status == 'Pending' ? Colors.orange : Colors.green,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Center(
                                      child: Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                                if (vehicle.status == 'Added') // Replace 'Active' with dynamic status
                                  Center(
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        _showInfractionDetailsBottomSheet(context, vehicle.registration);
                                      },
                                      icon: Icon(Icons.visibility, color: Colors.yellow),
                                      label: Text('View'),
                                      style: ElevatedButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          vertical: SizeConfig.adaptiveHeight(8.0),
                                          horizontal: SizeConfig.adaptiveWidth(20.0),
                                        ),
                                        backgroundColor: Color(0xFF00559D),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8.0)),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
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

  Widget _buildInfoRow(String label, String value, {bool isStatus = false, Color? statusColor}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4.0),horizontal: SizeConfig.adaptiveWidth(8.0),),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: SizeConfig.adaptiveFontSize(16.0),
            ),
          ),
          isStatus
              ? Container(
            padding: EdgeInsets.symmetric(
              vertical: SizeConfig.adaptiveHeight(4.0),
              horizontal: SizeConfig.adaptiveWidth(8.0),
            ),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8.0)),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: SizeConfig.adaptiveFontSize(16.0),
              ),
            ),
          )
              : Text(
            value,
            style: TextStyle(
              color: Colors.grey,
              fontSize: SizeConfig.adaptiveFontSize(16.0),
            ),
          ),
        ],
      ),
    );
  }

  void _showInfractionDetailsBottomSheet(BuildContext context, String vehicleNumber) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(12.0))),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Container(
            padding: SizeConfig.adaptivePadding(16),
            height: MediaQuery.of(context).size.height * 0.8,
            child: Column(
              children: [
                // Title and Close Button Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Incident View Details",
                        style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18), fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
                const Divider(),

                // Table Header Row
                Container(
                  padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
                  color: Colors.blue.shade50,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          "Date",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                            fontSize: SizeConfig.adaptiveFontSize(14),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          "Remark",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                            fontSize: SizeConfig.adaptiveFontSize(14),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          "View",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                            fontSize: SizeConfig.adaptiveFontSize(14),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Infraction List
                Expanded(
                  child: FutureBuilder<List<dynamic>?>(
                    future: Provider.of<InfractionActivityViewModel>(context, listen: false)
                        .onViewClicked(vehicleNumber),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}"));
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text("No infraction data found."));
                      }

                      final List<dynamic> data = snapshot.data!;

                      int? expandedIndex;

                      return StatefulBuilder(
                        builder: (context, setState) {
                          return ListView.separated(
                            itemCount: data.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final item = data[index];

                              String fixUrl(String url) {
                                return url.replaceAll("..", "");
                              }

                              final bool isOpenStatus =
                                  (item["status"]?.toString().toLowerCase() ?? "") == "open";

                              final bool isExpanded = expandedIndex == index;

                              return Card(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 3,
                                margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
                                child: Padding(
                                  padding:SizeConfig.adaptivePadding(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Top row with Date, Remark, Status or Eye icon
                                      Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              item["date"] ?? "N/A",
                                              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 4,
                                            child: Text(
                                              (item["remark"] == null ||
                                                  item["remark"].toString().trim().isEmpty ||
                                                  item["remark"].toString().toUpperCase() == "N/A")
                                                  ? "Incident Remark not available"
                                                  : item["remark"],
                                              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: isOpenStatus
                                                ? Center(
                                              child: IconButton(
                                                icon: Icon(
                                                  isExpanded ? Icons.visibility_off : Icons.remove_red_eye,
                                                  color: Colors.blue,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    if (expandedIndex == index) {
                                                      expandedIndex = null;
                                                    } else {
                                                      expandedIndex = index;
                                                    }
                                                  });
                                                },
                                              ),
                                            )
                                                : Center(
                                              child: Text(
                                                item["status"] ?? "N/A",
                                                style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Expanded content
                                      AnimatedCrossFade(
                                        firstChild: const SizedBox.shrink(),
                                        secondChild: Padding(
                                          padding: EdgeInsets.only(top: SizeConfig.adaptiveHeight(12)),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              _rowWithTitleBelow("Incident", item["incident"] ?? "N/A"),
                                              _rowWithTitleBelow("Point Remark", item["points_remark"] ?? "N/A"),
                                              SizedBox(height: SizeConfig.adaptiveHeight(8)),

                                              // Evidence Image Section with badge style title
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(8), vertical: SizeConfig.adaptiveHeight(4)),
                                                decoration: BoxDecoration(
                                                  color: Colors.blueGrey.shade100,
                                                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8)),
                                                ),
                                                child: Text(
                                                  "Evidence",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.teal,
                                                    fontSize: SizeConfig.adaptiveFontSize(14),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height: SizeConfig.adaptiveHeight(8)),
                                              if (item["point_picture"] != null &&
                                                  item["point_picture"].toString().trim().isNotEmpty)
                                                GestureDetector(
                                                  onTap: () {
                                                    showDialog(
                                                      context: context,
                                                      barrierDismissible: false,
                                                      builder: (_) {
                                                        return Scaffold(
                                                          backgroundColor: Colors.black,
                                                          body: Stack(
                                                            children: [
                                                              SafeArea(
                                                                child: Center(
                                                                  child: InteractiveViewer(
                                                                    panEnabled: true,
                                                                    minScale: 0.5,
                                                                    maxScale: 4,
                                                                    child: Image.network(
                                                                      fixUrl(item["point_picture"]),
                                                                      fit: BoxFit.contain,
                                                                      loadingBuilder:
                                                                          (context, child, loadingProgress) {
                                                                        if (loadingProgress == null) return child;
                                                                        return const Center(
                                                                            child: CircularProgressIndicator());
                                                                      },
                                                                      errorBuilder: (_, __, ___) => const Center(
                                                                        child: Text(
                                                                          "Image failed to load",
                                                                          style: TextStyle(color: Colors.red),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              Positioned(
                                                                top: SizeConfig.adaptiveHeight(40),
                                                                right: SizeConfig.adaptiveWidth(20),
                                                                child: GestureDetector(
                                                                  onTap: () => Navigator.of(context).pop(),
                                                                  child: const CircleAvatar(
                                                                    backgroundColor: Colors.white,
                                                                    child: Icon(Icons.close, color: Colors.black),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  },
                                                  child: Image.network(
                                                    fixUrl(item["point_picture"]),
                                                    height: SizeConfig.adaptiveHeight(100),
                                                    width: SizeConfig.adaptiveWidth(100),
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, __, ___) => const Text(
                                                      "Image failed to load",
                                                      style: TextStyle(color: Colors.red),
                                                    ),
                                                  ),
                                                )
                                              else
                                                const Text(
                                                  "Evidence Image not available",
                                                  style: TextStyle(color: Colors.grey),
                                                ),
                                            ],
                                          ),
                                        ),
                                        crossFadeState: isExpanded
                                            ? CrossFadeState.showSecond
                                            : CrossFadeState.showFirst,
                                        duration: const Duration(milliseconds: 300),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

// Updated helper widget for row with badge title below text
  Widget _rowWithTitleBelow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge container for title
          Container(
            padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(8), vertical: SizeConfig.adaptiveHeight(4)),
            decoration: BoxDecoration(
              color: Colors.blueGrey.shade100,
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8)),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.teal,
                fontSize: SizeConfig.adaptiveFontSize(14),
              ),
            ),
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(6)),
          Text(value),
        ],
      ),
    );
  }

}