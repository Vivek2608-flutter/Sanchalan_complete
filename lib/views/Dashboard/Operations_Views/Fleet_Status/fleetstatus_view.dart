import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../models/Dashboard/Operations_Model/Fleet_Status/fleetstatus_model.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Fleet_Status/fleetstatus_viewmodel.dart';
import '../../../../utils/size_config.dart';
import 'showDetailsPage.dart';

class FleetStatusScreen extends StatefulWidget {
  const FleetStatusScreen({super.key});

  @override
  State<FleetStatusScreen> createState() => _FleetStatusScreenState();
}

class _FleetStatusScreenState extends State<FleetStatusScreen> {
  String selectedType = 'fleetSummary';
  late String selectedDate;
  bool _hasFetched = false;
  bool _showingMore = false;


  @override
  void initState() {
    super.initState();
    selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      final vm = Provider.of<FleetStatusViewModel>(context, listen: false);
      vm.fetchData(selectedType, selectedDate);
      _hasFetched = true;
    }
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
      Provider.of<FleetStatusViewModel>(context, listen: false)
          .fetchData(selectedType, selectedDate);
    }
  }

  void _changeType(String type) {
    setState(() {
      selectedType = type;
    });
    Provider.of<FleetStatusViewModel>(context, listen: false)
        .fetchData(type, selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return Scaffold(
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
              "Fleet Status",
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
                      size: SizeConfig.adaptiveIconSize(16),
                      color: Colors.white),
                  SizedBox(width: SizeConfig.adaptiveWidth(10)),
                  Text(
                    selectedDate,
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(12),
                      color: Colors.white,
                    ),
                  ),
                  Icon(Icons.arrow_drop_down,
                      size: SizeConfig.adaptiveIconSize(18),
                      color: Colors.white),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh,
                color: Colors.white, size: SizeConfig.adaptiveIconSize(18)),
            onPressed: () {
              Provider.of<FleetStatusViewModel>(context, listen: false)
                  .fetchData(selectedType, selectedDate);
            },
          ),
        ],
      ),
      body: Consumer<FleetStatusViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) return const Center(child: CircularProgressIndicator());
          if (vm.error != null) return Center(child: Text('Error: ${vm.error}'));

          return Column(
            children: [
              // Padding(
              //   padding: EdgeInsets.symmetric(
              //     vertical: SizeConfig.adaptiveHeight(8),
              //   ),
              //   child: ToggleButtons(
              //     isSelected: [
              //       selectedType == 'fleetSummary',
              //       selectedType == 'dutySummary'
              //     ],
              //     onPressed: (index) {
              //       _changeType(index == 0 ? 'fleetSummary' : 'dutySummary');
              //     },
              //     borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8)),
              //     children: [
              //       Padding(
              //         padding: EdgeInsets.symmetric(
              //             horizontal: SizeConfig.adaptiveWidth(16)),
              //         child: Text(
              //           "Fleet Summary",
              //           style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
              //         ),
              //       ),
              //       Padding(
              //         padding: EdgeInsets.symmetric(
              //             horizontal: SizeConfig.adaptiveWidth(16)),
              //         child: Text(
              //           "Duty Summary",
              //           style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
              //         ),
              //       ),
              //     ],
              //   ),
              //
              // ),
              // Padding(
              //   padding: EdgeInsets.symmetric(
              //     vertical: SizeConfig.adaptiveHeight(8),
              //     horizontal: SizeConfig.adaptiveWidth(12),
              //   ),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: [
              //       ToggleButtons(
              //         isSelected: [
              //           selectedType == 'fleetSummary',
              //           selectedType == 'dutySummary'
              //         ],
              //         onPressed: (index) {
              //           _changeType(index == 0 ? 'fleetSummary' : 'dutySummary');
              //         },
              //         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8)),
              //         children: [
              //           Padding(
              //             padding: EdgeInsets.symmetric(
              //                 horizontal: SizeConfig.adaptiveWidth(16)),
              //             child: Text(
              //               "Fleet Summary",
              //               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
              //             ),
              //           ),
              //           Padding(
              //             padding: EdgeInsets.symmetric(
              //                 horizontal: SizeConfig.adaptiveWidth(16)),
              //             child: Text(
              //               "Duty Summary",
              //               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
              //             ),
              //           ),
              //         ],
              //       ),
              //       ElevatedButton.icon(
              //         onPressed: () {
              //           Navigator.push(
              //             context,
              //             MaterialPageRoute(builder: (context) => ShowDetailsPage(selectedDate: selectedDate)),
              //           );
              //         },
              //         icon: Icon(Icons.arrow_right_rounded, size: SizeConfig.adaptiveIconSize(16)),
              //         label: Text(
              //           "Show Details",
              //           style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(13)),
              //         ),
              //         style: ElevatedButton.styleFrom(
              //           foregroundColor: Colors.white,
              //           backgroundColor: Colors.deepOrange,
              //           shape: RoundedRectangleBorder(
              //             borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
              //           ),
              //           padding: EdgeInsets.symmetric(
              //             horizontal: SizeConfig.adaptiveWidth(16),
              //             vertical: SizeConfig.adaptiveHeight(8),
              //           ),
              //         ),
              //       ),
              //
              //
              //     ],
              //   ),
              // ),
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: SizeConfig.adaptiveHeight(8),
                  horizontal: SizeConfig.adaptiveWidth(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    // ---------- UPDATED TO FIT WITHOUT OVERFLOW ----------
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: ToggleButtons(
                          isSelected: [
                            selectedType == 'fleetSummary',
                            selectedType == 'dutySummary'
                          ],
                          onPressed: (index) {
                            _changeType(index == 0
                                ? 'fleetSummary'
                                : 'dutySummary');
                          },
                          borderRadius: BorderRadius.circular(
                            SizeConfig.adaptiveRadius(8),
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: SizeConfig.adaptiveWidth(16),
                              ),
                              child: Text(
                                "Fleet Summary",
                                style: TextStyle(
                                  fontSize: SizeConfig.adaptiveFontSize(14),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: SizeConfig.adaptiveWidth(16),
                              ),
                              child: Text(
                                "Duty Summary",
                                style: TextStyle(
                                  fontSize: SizeConfig.adaptiveFontSize(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(width: 8),

                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ShowDetailsPage(selectedDate: selectedDate),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.arrow_right_rounded,
                        size: SizeConfig.adaptiveIconSize(16),
                      ),
                      label: Text(
                        "Show Details",
                        style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(13),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: SizeConfig.adaptiveWidth(16),
                          vertical: SizeConfig.adaptiveHeight(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),


              SizedBox(height: SizeConfig.adaptiveHeight(12)),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(SizeConfig.padding(12)),
                  child: selectedType == 'fleetSummary'
                      ? (vm.fleetSummary != null
                      ? _buildFleetSummary(vm.fleetSummary!)
                      : Center(
                    child: Text(
                      "No Fleet Summary data available.",
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
                    ),
                  ))
                      : (vm.dutySummary != null
                      ? _buildDutySummary(vm.dutySummary!)
                      : Center(
                    child: Text(
                      "No Duty Summary data available.",
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
                    ),
                  )),
                ),
              ),
            ],
          );
        },
      ),
      // floatingActionButton: Padding(
      //   padding: EdgeInsets.only(
      //     bottom: SizeConfig.adaptiveHeight(10),
      //     right: SizeConfig.adaptiveWidth(10),
      //   ),
      //   child: FloatingActionButton.extended(
      //     onPressed: _onShowMorePressed,
      //     icon: Icon(Icons.expand_more),
      //     label: Text("Show More"),
      //     backgroundColor: Colors.deepOrange,
      //   ),
      // ),
    );
  }

  Widget _metricCard(String label, int value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6)),
      child: ListTile(
        leading: Icon(icon, color: color, size: SizeConfig.adaptiveIconSize(20)),
        title: Text(label, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14))),
        trailing: Text(
          value.toString(),
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: SizeConfig.adaptiveFontSize(16)),
        ),
      ),
    );
  }


  Widget _buildFleetSummary(FleetSummary summary) {
    // Define special reason IDs (based on backend values)
    const specialReasonIds = {6, 8}; // 6 = Police Custody, 8 = OK(Spare)

    // Split reasons
    final regularReasons = summary.heldUpReasons
        .where((r) => !specialReasonIds.contains(r.id))
        .toList();

    final specialReasons = summary.heldUpReasons
        .where((r) => specialReasonIds.contains(r.id))
        .toList();

    return ListView(
      padding: EdgeInsets.all(SizeConfig.padding(12)),
      children: [
        _metricCard('Total Fleet', summary.totalActiveFleet,
            Icons.directions_bus, Colors.blue),
        _metricCard('Total On-Duty Buses', summary.totalOnDuty,
            Icons.play_circle, Colors.green),
        _metricCard('Total Held-Up', summary.totalHeldUp,
            Icons.warning_amber, Colors.red),

        Divider(height: SizeConfig.adaptiveHeight(24)),

        // Held-Up Duties Section
        Text("Held-Up Duties",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: SizeConfig.adaptiveFontSize(14))),
        if (specialReasons.isNotEmpty) ...[
          Text("",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: SizeConfig.adaptiveFontSize(14))),
          Card(
            color: Colors.indigo.shade50,
            elevation: 2,
            margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6)),
            child: Column(
              children: specialReasons.map((r) {
                return ListTile(
                  title: Text(r.reason,
                      style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
                  trailing: Text(r.count.toString(),
                      style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
                );
              }).toList(),
            ),
          ),
        ],
        SizedBox(height: SizeConfig.adaptiveHeight(10)),
        Card(
          color: Colors.blueGrey.shade50,
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6)),
          child: Column(
            children: regularReasons.map((r) {
              return ListTile(
                title: Text(r.reason,
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
                trailing: Text(r.count.toString(),
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
              );
            }).toList(),
          ),
        ),

      ],
    );
  }






  Widget _buildDutySummary(DutySummary summary) {
    const group1Ids = {1, 2, 4}; // No Bus, No Driver, Others
    const group2Ids = {3};       // No Conductor

    final group1 = summary.heldUpDetails
        .where((r) => group1Ids.contains(r.id))
        .toList();

    final group2 = summary.heldUpDetails
        .where((r) => group2Ids.contains(r.id))
        .toList();

    bool showOnDutyByShift = false;
    bool showOutsheddedByShift = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return ListView(
          padding: EdgeInsets.all(SizeConfig.padding(12)),
          children: [
            // Total Scheduled - expandable
            GestureDetector(
              onTap: () {
                setState(() => showOnDutyByShift = !showOnDutyByShift);
              },
              child: _metricCard(
                'Total Scheduled',
                summary.totalOnDuty,
                Icons.assignment_turned_in,
                Colors.teal,
              ),
            ),
            if (showOnDutyByShift) ...[
              SizedBox(height: SizeConfig.adaptiveHeight(8)),
              Text("Total Scheduled by Shift",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.adaptiveFontSize(14))),
              ...summary.onDutyByShift.map((s) => _metricCard(
                  'Shift ${s.shift}', s.count, Icons.schedule, Colors.indigo)),
            ],

            Divider(height: SizeConfig.adaptiveHeight(24)),

            // Total Outshedding - expandable
            GestureDetector(
              onTap: () {
                setState(() => showOutsheddedByShift = !showOutsheddedByShift);
              },
              child: _metricCard(
                'Total Outshedding',
                summary.totalActualOutshed,
                Icons.playlist_add_check,
                Colors.green,
              ),
            ),
            if (showOutsheddedByShift) ...[
              SizedBox(height: SizeConfig.adaptiveHeight(8)),
              Text("Total Outshedded by Shift",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.adaptiveFontSize(14))),
              ...summary.actualOutshedByShift.map((s) => _metricCard(
                  'Shift ${s.shift}', s.count, Icons.check_circle, Colors.purple)),
            ],

            Divider(height: SizeConfig.adaptiveHeight(24)),

            // Always shown held-up summary
            _metricCard('Total Held-Up', summary.totalHeldUp,
                Icons.warning, Colors.red),

            if (group1.isNotEmpty) ...[
              SizedBox(height: SizeConfig.adaptiveHeight(12)),
              Text(" ",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.adaptiveFontSize(14))),
              ...group1.map((r) => Card(
                color: Colors.orange.shade50,
                child: ListTile(
                  title: Text('${r.reason}',
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
                  subtitle: Text('Shift: ${r.shift ?? "Not available"}',
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(12))),
                  trailing: Text(r.count.toString(),
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
                ),
              )),
            ],

            if (group2.isNotEmpty) ...[
              SizedBox(height: SizeConfig.adaptiveHeight(12)),
              Text("No Conductor",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.adaptiveFontSize(14))),
              ...group2.map((r) => Card(
                color: Colors.blue.shade50,
                child: ListTile(
                  title: Text('${r.reason}',
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
                  subtitle: Text('Shift: ${r.shift ?? "Unknown"}',
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(12))),
                  trailing: Text(r.count.toString(),
                      style:
                      TextStyle(fontSize: SizeConfig.adaptiveFontSize(13))),
                ),
              )),
            ],
          ],
        );
      },
    );
  }




}
