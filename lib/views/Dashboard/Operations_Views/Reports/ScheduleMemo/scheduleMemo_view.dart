import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../../Utils/size_config.dart';
import '../../../../../view_models/Dashboard/Opeartions_ViewModel/Reports/ScheduleMemo/scheduleMemo_viewModel.dart';
import 'ScheduleMemoPdfGenerator.dart';

class ScheduleMemoPage extends StatefulWidget {
  const ScheduleMemoPage({super.key});

  @override
  State<ScheduleMemoPage> createState() => _ScheduleMemoPageState();
}

class _ScheduleMemoPageState extends State<ScheduleMemoPage> {
  late ScheduleMemoViewModel vm;
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    vm = ScheduleMemoViewModel();
    vm.fetchScheduleMemos();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    SizeConfig.init(context);
  }

  void _onScroll() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !vm.isLoadingMore &&
          vm.hasMore) {
        vm.fetchScheduleMemos(loadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ScheduleMemoViewModel>.value(
      value: vm,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF00559D),

          leading: Consumer<ScheduleMemoViewModel>(
            builder: (context, vm, _) {
              return IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () {
                  if (vm.isSelectionMode) {
                    vm.deselectAll();
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              );
            },
          ),

          title: Consumer<ScheduleMemoViewModel>(
            builder: (context, vm, _) {
              return Text(
                vm.isSelectionMode
                    ? "${vm.selectedDutyIds.length} Selected"
                    : "Schedule Memos",
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(16),
                  color: Colors.white,
                ),
              );
            },
          ),

          actions: [

            /// SELECT ALL BUTTON (only in selection mode)
            Consumer<ScheduleMemoViewModel>(
              builder: (context, vm, _) {
                if (!vm.isSelectionMode) return const SizedBox();

                return vm.isFetchingAll
                    ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                )
                    : IconButton(
                  icon: Icon(
                    vm.isAllSelected
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    color: Colors.white,
                  ),
                  onPressed: () async {
                    if (vm.isAllSelected) {
                      vm.deselectAll();
                    } else {
                      await vm.selectAll();
                    }
                  },
                );
              },
            ),


            /// BULK PDF DOWNLOAD
            Consumer<ScheduleMemoViewModel>(
              builder: (context, vm, _) {
                if (!vm.isSelectionMode) return const SizedBox();

                return IconButton(
                  icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                  onPressed: () async {
                    await ScheduleMemoPdfGenerator.saveBulkPdf(
                      duties: vm.selectedDuties,
                      selectedDate: vm.selectedDate,
                    );
                    vm.deselectAll();
                  },
                );
              },
            ),

            /// NORMAL REFRESH (only when not selecting)
            Consumer<ScheduleMemoViewModel>(
              builder: (context, vm, _) {
                if (vm.isSelectionMode) return const SizedBox();

                return IconButton(
                  icon: Icon(Icons.refresh,
                      color: Colors.white,
                      size: SizeConfig.adaptiveIconSize(18)),
                  onPressed: vm.refresh,
                );
              },
            ),
          ],
        ),

        body: Consumer<ScheduleMemoViewModel>(
          builder: (context, vm, child) {
            if (vm.isLoading && vm.memos.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (vm.error.isNotEmpty) {
              return Center(child: Text("Error: ${vm.error}"));
            }

            if (vm.memos.isEmpty && !vm.isLoading) {
              return Center(
                child: Text(
                  "No duties found for ${vm.selectedDate}.",
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(14),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: vm.refresh,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: vm.memos.length + (vm.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= vm.memos.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  // final duty = vm.memos[index];
                  // return GestureDetector(
                  //   onTap: () => _showTripDetails(context, duty),
                  //   child: Card(
                  //     margin: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
                  //     elevation: 3,
                  //     shape: RoundedRectangleBorder(
                  //         borderRadius:
                  //         BorderRadius.circular(SizeConfig.adaptiveRadius(12))),
                  //     child: Padding(
                  //       padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
                  //       child: Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           Text(
                  //             "Duty: ${duty.dutyName}",
                  //             style: TextStyle(
                  //               fontSize: SizeConfig.adaptiveFontSize(14),
                  //               fontWeight: FontWeight.bold,
                  //             ),
                  //           ),
                  //           const SizedBox(height: 8),
                  //           _infoRow("Driver",
                  //               "${duty.driver.name} (${duty.driver.code})"),
                  //           _infoRow("Conductor",
                  //               "${duty.conductor.name} (${duty.conductor.tokenNo})"),
                  //           _infoRow("Bus",
                  //               "${duty.bus.busNo} (${duty.bus.type})"),
                  //           _infoRow("Depot", duty.depot),
                  //           _infoRow("Shift", duty.shift),
                  //           _infoRow("Report Time", _formatTime(duty.reportTime)),
                  //           _infoRow("Scheduled Departure",
                  //               _formatTime(duty.scheduledDeparture)),
                  //           // _infoRow("Actual Departure",
                  //           //     _formatTime(duty.actualDeparture)),
                  //           // _infoRow("Late/Early Departure",
                  //           //     duty.Departure_status),
                  //           // _infoRow("Late/Early Arrival", duty.Arrival_status),
                  //           _infoRow("Total Trips", "${duty.totalTrips}"),
                  //           _infoRow("Total Duration", duty.Totalduration),
                  //           _infoRow("Schedule KM", "${duty.ScheduleKM}"),
                  //           _infoRow("Odometer KM",
                  //               "${duty.odometerKm.toStringAsFixed(1)}"),
                  //           _infoRow("SOC Consumed",
                  //               "${duty.SOCconsumed.toStringAsFixed(1)}"),
                  //           // _infoRow("Total Battery Consumed(KWH)",
                  //           //     "${duty.totalBatteryConsumed.toStringAsFixed(1)}"),
                  //           // _infoRow("Battery(kwh)/KM", duty.batteryPerKm ?? ''),
                  //           // _infoRow("Battery(kwh)/SOC%", duty.batteryPerSoc ?? ''),
                  //           _infoRow("Charging SOC Consumed %", duty.ChargingSocConsumed ?? ''),
                  //           //_infoRow("Overspeed Count", "${duty.overspeedCount}"),
                  //           //_infoRow("Penalty Count", "${duty.penaltyCount}"),
                  //           //_infoRow("Missed KM", "${duty.missedKM}"),
                  //           //_infoRow("Missed(KM) Reason", duty.missedReason),
                  //           //_infoRow("Challan", duty.trafficChallan.toString()),
                  //
                  //           SizedBox(height: SizeConfig.adaptiveHeight(12)),
                  //           // Align(
                  //           //   alignment: Alignment.centerRight,
                  //           //   child: TextButton.icon(
                  //           //     style: TextButton.styleFrom(
                  //           //       backgroundColor: const Color(0xFF00559D),
                  //           //       foregroundColor: Colors.white,
                  //           //       padding: EdgeInsets.symmetric(
                  //           //         horizontal: SizeConfig.adaptiveWidth(12),
                  //           //         vertical: SizeConfig.adaptiveHeight(6),
                  //           //       ),
                  //           //       shape: RoundedRectangleBorder(
                  //           //         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8)),
                  //           //       ),
                  //           //     ),
                  //           //     onPressed: () {
                  //           //       DriverMemoPdfGenerator.printOrDownload(duty);
                  //           //     },
                  //           //     icon: Icon(
                  //           //       Icons.picture_as_pdf,
                  //           //       size: SizeConfig.adaptiveIconSize(14),
                  //           //     ),
                  //           //     label: Text(
                  //           //       "DriverMemo",
                  //           //       style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(12)),
                  //           //     ),
                  //           //   ),
                  //           // ),
                  //
                  //           Align(
                  //             alignment: Alignment.centerRight,
                  //             child: TextButton.icon(
                  //               style: TextButton.styleFrom(
                  //                 backgroundColor: const Color(0xFF00559D),
                  //                 foregroundColor: Colors.white,
                  //                 padding: EdgeInsets.symmetric(
                  //                   horizontal: SizeConfig.adaptiveWidth(12),
                  //                   vertical: SizeConfig.adaptiveHeight(6),
                  //                 ),
                  //                 shape: RoundedRectangleBorder(
                  //                   borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8)),
                  //                 ),
                  //               ),
                  //               onPressed: () async {
                  //                 await ScheduleMemoPdfGenerator.saveAndOpenPdf(duty: duty,selectedDate: vm.selectedDate,);
                  //               },
                  //
                  //               icon: Icon(
                  //                 Icons.picture_as_pdf,
                  //                 size: SizeConfig.adaptiveIconSize(14),
                  //               ),
                  //               label: Text(
                  //                 "Schedule Memo",
                  //                 style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(12)),
                  //               ),
                  //             ),
                  //           ),
                  //
                  //         ],
                  //
                  //       ),
                  //     ),
                  //   ),
                  // );
                  final duty = vm.memos[index];

                  final isSelected =
                  // vm.selectedDutyIds.contains(duty.dutyName);
                  vm.selectedDutyIds.contains(duty.dutyId);

                  return GestureDetector(
                    onLongPress: () {
                      // vm.toggleSelection(duty.dutyName);
                      vm.toggleSelection(duty.dutyId);
                    },
                    onTap: () {
                      if (vm.isSelectionMode) {
                        // vm.toggleSelection(duty.dutyName);
                        vm.toggleSelection(duty.dutyId);
                      } else {
                        _showTripDetails(context, duty);
                      }
                    },
                    child: Stack(
                      children: [

                        /// MAIN CARD
                        Card(
                          margin: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                              color: isSelected
                                  ? Colors.blue.withOpacity(0.08)
                                  : Colors.white,
                            ),
                            padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Duty: ${duty.dutyName}",
                                  style: TextStyle(
                                    fontSize: SizeConfig.adaptiveFontSize(14),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                _infoRow("Driver",
                                    "${duty.driver.name} (${duty.driver.code})"),
                                _infoRow("Conductor",
                                    "${duty.conductor.name} (${duty.conductor.tokenNo})"),
                                _infoRow("Bus",
                                    "${duty.bus.busNo} (${duty.bus.type})"),
                                _infoRow("Depot", duty.depot),
                                _infoRow("Shift", duty.shift),
                                _infoRow("Report Time", _formatTime(duty.reportTime)),
                                _infoRow("Scheduled Departure",
                                    _formatTime(duty.scheduledDeparture)),
                                _infoRow("Total Trips", "${duty.totalTrips}"),
                                _infoRow("Total Duration", duty.Totalduration),
                                _infoRow("Schedule KM", "${duty.ScheduleKM}"),
                                _infoRow("Odometer KM",
                                    "${duty.odometerKm.toStringAsFixed(1)}"),
                                _infoRow("SOC Consumed",
                                    "${duty.SOCconsumed.toStringAsFixed(1)}"),
                                _infoRow("Charging SOC Consumed %",
                                    duty.ChargingSocConsumed ?? ''),

                                SizedBox(height: SizeConfig.adaptiveHeight(12)),

                                /// SINGLE PDF BUTTON (hidden in selection mode)
                                if (!vm.isSelectionMode)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      style: TextButton.styleFrom(
                                        backgroundColor: const Color(0xFF00559D),
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: SizeConfig.adaptiveWidth(12),
                                          vertical: SizeConfig.adaptiveHeight(6),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              SizeConfig.adaptiveRadius(8)),
                                        ),
                                      ),
                                      onPressed: () async {
                                        await ScheduleMemoPdfGenerator.saveAndOpenPdf(
                                          duty: duty,
                                          selectedDate: vm.selectedDate,
                                        );
                                      },
                                      icon: Icon(
                                        Icons.picture_as_pdf,
                                        size: SizeConfig.adaptiveIconSize(14),
                                      ),
                                      label: Text(
                                        "Schedule Memo",
                                        style: TextStyle(
                                            fontSize:
                                            SizeConfig.adaptiveFontSize(12)),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        /// BLUE OVERLAY
                        if (isSelected)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.15),
                                borderRadius:
                                BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                              ),
                            ),
                          ),

                        /// TICK ICON (TOP RIGHT)
                        if (isSelected)
                          Positioned(
                            top: 16,
                            right: 20,
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: Colors.blue,
                              child: const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );

                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: SizeConfig.adaptiveHeight(2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 4,
              child: Text(
                "$label:",
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: SizeConfig.adaptiveFontSize(12)),
              )),
          Expanded(
              flex: 6,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(12),
                ),
              )),
        ],
      ),
    );
  }

  String _formatTime(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  void _showTripDetails(BuildContext context, dynamic duty) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.adaptiveWidth(16),
              vertical: SizeConfig.adaptiveHeight(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Trips for Duty ${duty.dutyName}",
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(14),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: ListView.separated(
                  itemCount: duty.trips.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final trip = duty.trips[index];
                    return ListTile(
                      title: Text(trip.tripName),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Scheduled: ${trip.departure} → ${trip.arrival}"),
                          //Text("Actual: ${trip.actDeparture} → ${trip.actArrival}"),
                          if (trip.routeCode.isNotEmpty)
                            Text("Route Code: ${trip.routeCode}"),
                          if (trip.routeType.isNotEmpty)
                            Text("Route Type: ${trip.routeType}"),
                          //Text("GPS KM: ${trip.gpsKm}"),
                          Text("Scheduled KM: ${trip.scheduledKm}"),
                          //Text("GPS Odo Meter: ${trip.gpsOdoMeter}"),
                          //Text("Missed KM: ${trip.missedKm}"),
                          Text("Approved KM: ${trip.approvedKm}"),
                          //Text("Missed Bus Stops: ${trip.missedBusStopCount}"),
                          Text("Stoppages: ${trip.coveredStoppages}/${trip.totalStoppages}"),
                          // if (trip.delayDeparture != null)
                          //   Text("Delay Departure: ${trip.delayDeparture}"),
                          // if (trip.delayArrival != null)
                          //   Text("Delay Arrival: ${trip.delayArrival}"),
                          if (trip.tripRemark != null)
                            Text("Trip Remark: ${trip.tripRemark}"),
                          Text("Halt: ${trip.halt} min"),
                          //Text("Overspeed Count: ${trip.overspeedCount}"),
                          // if (trip.overspeedAlerts.isNotEmpty)
                          //   Text("Overspeed Alerts: ${trip.overspeedAlerts.length}"),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
