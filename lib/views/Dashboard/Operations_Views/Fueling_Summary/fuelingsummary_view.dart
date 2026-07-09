import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../utils/size_config.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Fueling_Summary/fuelingsummary_viewmodel.dart';

class FuelingSummaryPage extends StatefulWidget {
  const FuelingSummaryPage({Key? key}) : super(key: key);

  @override
  State<FuelingSummaryPage> createState() => _FuelingSummaryPageState();
}

class _FuelingSummaryPageState extends State<FuelingSummaryPage> {
  late String selectedDate;
  late FuelingSummaryViewModel _vm;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _vm = FuelingSummaryViewModel();
    _vm.fetchFuelingSummary(selectedDate);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(selectedDate),
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
      _vm.fetchFuelingSummary(selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return ChangeNotifierProvider<FuelingSummaryViewModel>.value(
      value: _vm,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF00559D),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios,
                color: Colors.white, size: SizeConfig.adaptiveIconSize(16)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            Text(
            "Fuel Summary",
            style: TextStyle(
              fontSize: SizeConfig.adaptiveFontSize(16),
              color: Colors.white,
            ),
          ),
          GestureDetector(
            onTap: () => _selectDate(context),
            child: Row(
              children: [
                Icon(Icons.calendar_today,
                    size: SizeConfig.adaptiveIconSize(16), color: Colors.white),
                SizedBox(width: SizeConfig.adaptiveWidth(8)),
                Text(
                  selectedDate,
                  style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(14),
                      color: Colors.white),
                ),
                Icon(Icons.arrow_drop_down,
                    size: SizeConfig.adaptiveIconSize(18), color: Colors.white),
              ],
            ),
          ),
          ],
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh,
                  color: Colors.white, size: SizeConfig.adaptiveIconSize(18)),
              onPressed: () => _vm.fetchFuelingSummary(selectedDate),
            ),
          ],
        ),
        body: Consumer<FuelingSummaryViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) return const Center(child: CircularProgressIndicator());
            if (vm.error != null) return Center(child: Text('Error: ${vm.error}'));

            final summary = vm.fuelingSummary?.summary;
            final allRecords = vm.fuelingSummary?.fuelingRecords ?? [];

            if (summary == null) return const Center(child: Text('No data available.'));

            // Filter records based on search query
            final records = allRecords
                .where((r) => r.vehicle.toLowerCase().contains(_searchQuery.toLowerCase()))
                .toList();

            return Column(
              children: [
                // ---------------- Fixed Top Section ----------------
                // Padding(
                //   padding: EdgeInsets.all(SizeConfig.adaptiveWidth(8)),
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       _buildModernCard(
                //         icon: Icons.directions_car,
                //         iconColor: Colors.blue,
                //         title: 'Total Vehicles',
                //         children: [
                //           Text(
                //             '${summary.totalVehicles}',
                //             style: TextStyle(
                //                 fontSize: SizeConfig.adaptiveFontSize(20),
                //                 fontWeight: FontWeight.bold),
                //           ),
                //         ],
                //       ),
                //       _buildModernCard(
                //         icon: Icons.local_gas_station,
                //         iconColor: Colors.green,
                //         title: 'Total Fuel Quantity',
                //         children: [
                //           Text(
                //             '${summary.totalQuantity.toStringAsFixed(2)} L',
                //             style: TextStyle(
                //                 fontSize: SizeConfig.adaptiveFontSize(20),
                //                 fontWeight: FontWeight.bold),
                //           ),
                //         ],
                //       ),
                //       _buildModernCard(
                //         icon: Icons.list_alt,
                //         iconColor: Colors.orange,
                //         title: 'Total Entries',
                //         children: [
                //           Text(
                //             '${summary.totalEntries}',
                //             style: TextStyle(
                //                 fontSize: SizeConfig.adaptiveFontSize(20),
                //                 fontWeight: FontWeight.bold),
                //           ),
                //         ],
                //       ),
                //       SizedBox(height: SizeConfig.adaptiveHeight(12)),
                //
                //       Text(
                //         'Fueling Records',
                //         style: TextStyle(
                //             fontSize: SizeConfig.adaptiveFontSize(18),
                //             fontWeight: FontWeight.bold),
                //       ),
                //       SizedBox(height: SizeConfig.adaptiveHeight(12)),
                //       // Search Field (fixed)
                //       TextField(
                //         decoration: InputDecoration(
                //           hintText: 'Search by vehicle...',
                //           prefixIcon: Icon(Icons.search),
                //           border: OutlineInputBorder(
                //             borderRadius: BorderRadius.circular(12),
                //           ),
                //         ),
                //         onChanged: (val) {
                //           setState(() => _searchQuery = val);
                //         },
                //       ),
                //       SizedBox(height: SizeConfig.adaptiveHeight(12)),
                //     ],
                //   ),
                // ),

                Padding(
                  padding: EdgeInsets.all(SizeConfig.adaptiveWidth(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: SizeConfig.adaptiveWidth(12), // horizontal space
                        runSpacing: SizeConfig.adaptiveHeight(12), // vertical space
                        children: [
                          _buildSummaryCard(
                            icon: Icons.directions_car,
                            iconColor: Colors.blue,
                            title: 'Total Vehicles',
                            value: '${summary.totalVehicles}',
                          ),
                          _buildSummaryCard(
                            icon: Icons.list_alt,
                            iconColor: Colors.orange,
                            title: 'Total Entries',
                            value: '${summary.totalEntries}',
                          ),

                          _buildSummaryCard(
                            icon: Icons.local_gas_station,
                            iconColor: Colors.green,
                            title: 'Total Fuel Quantity',
                            value: summary.totalQuantity.toStringAsFixed(2),
                          ),

                          _buildSummaryCard(
                            icon: Icons.list_alt,
                            iconColor: Colors.orange,
                            title: 'Total Avg Achieved',
                            value: '${summary.totalConsumption}',
                          ),

                          // Add a placeholder card if you want to complete 2x2 even with 3 items:
                          // SizedBox(width: desiredCardWidth),
                        ],
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(20)),

                      // Text(
                      //   'Fueling Records',
                      //   style: TextStyle(
                      //     fontSize: SizeConfig.adaptiveFontSize(18),
                      //     fontWeight: FontWeight.bold,
                      //   ),
                      // ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.receipt_rounded, color: Colors.purple),
                              SizedBox(width: 8),
                              Text(
                                'Fueling Records',
                                style: TextStyle(
                                  fontSize: SizeConfig.adaptiveFontSize(18),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                  color: Colors.teal,
                                ),
                              ),
                            ],
                          ),
                          // Optional: Add action or filter icon here
                          // IconButton(onPressed: () {}, icon: Icon(Icons.filter_list))
                        ],
                      ),
                      // SizedBox(height: 4),
                      // Container(
                      //   height: 2,
                      //   width: 40,
                      //   color: Colors.purple,
                      // ),


                      SizedBox(height: SizeConfig.adaptiveHeight(12)),

                      // Search Field
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Search by vehicle...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (val) {
                          setState(() => _searchQuery = val);
                        },
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(12)),
                    ],
                  ),
                ),




                // Expanded(
                //   child: Padding(
                //     padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(16)),
                //     child: records.isEmpty
                //         ? Center(child: Text('No records found.'))
                //         : ListView.builder(
                //       itemCount: records.length,
                //       itemBuilder: (context, index) {
                //         final record = records[index];
                //         return Card(
                //           elevation: 3,
                //           margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
                //           shape: RoundedRectangleBorder(
                //             borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
                //           ),
                //           child: Padding(
                //             padding: const EdgeInsets.all(16),
                //             child: Column(
                //               crossAxisAlignment: CrossAxisAlignment.start,
                //               children: [
                //                 Row(
                //                   children: [
                //                     Icon(Icons.ev_station, color: Colors.purple),
                //                     SizedBox(width: SizeConfig.adaptiveWidth(8)),
                //                     Text(
                //                       record.vehicle,
                //                       style: TextStyle(
                //                         fontSize: SizeConfig.adaptiveFontSize(18),
                //                         fontWeight: FontWeight.bold,
                //                       ),
                //                     ),
                //                   ],
                //                 ),
                //                 SizedBox(height: SizeConfig.adaptiveHeight(12)),
                //                 _buildInfoLine("Fueling Type", record.fuelingType, Colors.teal),
                //                 _buildInfoLine("Quantity", "${record.quantity?.toStringAsFixed(2) ?? "-"} L", Colors.orange),
                //                 _buildInfoLine("Driver", record.driver, Colors.blue),
                //                 _buildInfoLine("Booth", record.fuelingBooth ?? record.booth, Colors.deepPurple),
                //                 _buildInfoLine("Vendor", record.fuelingVendor ?? record.vendor, Colors.green),
                //                 _buildInfoLine("Fueling Start Time ", record.fuelingStartDate ?? "-", Colors.blueAccent),
                //                 _buildInfoLine("Fueling Start SOC", record.fuelingStartSoc ?? "-", Colors.redAccent),
                //                 _buildInfoLine("Fueling Stop Time", record.fuelingStopDate ?? "-", Colors.purple),
                //                 _buildInfoLine("Stop SOC", record.fuelingStopSoc ?? "-", Colors.blueGrey),
                //                 _buildInfoLine(
                //                   "Consumption",
                //                   record.averageAchieved != null
                //                       ? record.averageAchieved.toString()
                //                       : "-",
                //                   Colors.red,
                //                 ),
                //                 _buildChargingTypeLine(record.gunType),
                //                 _buildInfoLine("Time", record.timeConsumption ?? "-", Colors.indigo),
                //               ],
                //             ),
                //           ),
                //         );
                //       },
                //     ),
                //   ),
                // ),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(16)),
                    child: records.isEmpty
                        ? Center(child: Text('No records found.'))
                        : ListView.builder(
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        final record = records[index];

                        // List of info items
                        final infoItems = [
                          {"title": "Fueling Type", "value": record.fuelingType, "color": Colors.teal},
                          {
                            "title": "Quantity",
                            "value": "${record.quantity?.toStringAsFixed(2) ?? "-"} ",
                            "color": Colors.orange
                          },
                          {"title": "Driver", "value": record.driver, "color": Colors.blue},
                          {
                            "title": "Booth",
                            "value": record.fuelingBooth ?? record.booth,
                            "color": Colors.deepPurple
                          },
                          {"title": "Vendor", "value": record.fuelingVendor ?? record.vendor, "color": Colors.green},
                          {"title": "Start SOC", "value": record.fuelingStartSoc ?? "-", "color": Colors.redAccent},
                          {"title": "Stop SOC", "value": record.fuelingStopSoc ?? "-", "color": Colors.blueGrey},
                          {"title": "Consumption", "value": record.averageAchieved?.toString() ?? "-", "color": Colors.red},
                          {"title": "Gun Type", "value": (int.tryParse(record.gunType ?? '') == 1 ? "Normal Charging" : int.tryParse(record.gunType ?? '') == 2 ? "Fast Charging" : "-"), "color": Colors.purple},
                          {"title": "Time", "value": record.timeConsumption ?? "-", "color": Colors.indigo},
                        ];

                        // Build rows in pairs
                        List<Widget> rows = [];
                        for (int i = 0; i < infoItems.length; i += 2) {
                          rows.add(
                            Row(
                              children: [
                                Expanded(
                                  child: _buildColumnInfo(
                                    infoItems[i]["title"] as String,
                                    infoItems[i]["value"] as String,
                                    infoItems[i]["color"] as Color,
                                  ),
                                ),
                                SizedBox(width: SizeConfig.adaptiveWidth(12)),
                                Expanded(
                                  child: i + 1 < infoItems.length
                                      ? _buildColumnInfo(
                                    infoItems[i + 1]["title"] as String,
                                    infoItems[i + 1]["value"] as String,
                                    infoItems[i + 1]["color"] as Color,
                                  )
                                      : Container(),
                                ),
                              ],
                            ),
                          );
                          rows.add(SizedBox(height: SizeConfig.adaptiveHeight(12)));
                        }

                        return Card(
                          elevation: 3,
                          margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.ev_station, color: Colors.purple),
                                    SizedBox(width: SizeConfig.adaptiveWidth(8)),
                                    Expanded(
                                      child: Text(
                                        record.vehicle,
                                        style: TextStyle(
                                          fontSize: SizeConfig.adaptiveFontSize(18),
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: SizeConfig.adaptiveHeight(12)),
                                ...rows,
                              ],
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
      ),
    );
  }


  Widget _buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    double cardWidth = (SizeConfig.screenWidth - SizeConfig.adaptiveWidth(36)) / 2;

    return Container(
      width: cardWidth,
      padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(14),
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[800],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: SizeConfig.adaptiveFontSize(20),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildInfoLineCompact(String title, String value, Color valueColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[800]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: valueColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildColumnInfo(String title, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }




}
