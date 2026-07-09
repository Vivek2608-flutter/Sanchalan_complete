import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';

import '../../../../view_models/Dashboard/Opeartions_ViewModel/Vehicle_Availability/SpareViewModel.dart';

class AddSpareVehicle extends StatefulWidget {
  final List<Map<String, String>> spareList;

  const AddSpareVehicle({required this.spareList});

  @override
  _AddSpareVehicleState createState() => _AddSpareVehicleState();
}

class _AddSpareVehicleState extends State<AddSpareVehicle> {
  String selectedDate = DateTime.now().toIso8601String().split('T')[0];
  String? selectedShift;

  late List<Map<String, dynamic>> vehicleList;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeVehicleList(widget.spareList);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SpareViewModel>(context, listen: false).fetchSpareReasons();
    });
  }

  void _initializeVehicleList(List<Map<String, String>> spareList) {
    vehicleList = spareList
        .map((entry) => {
      "vehicleNo": entry["vehicle"],
      "shift": entry["shift"],
      "reason": null,
    })
        .toList();

    final shifts = vehicleList.map((v) => v['shift']).toSet().toList();
    if (shifts.contains("Morning")) {
      selectedShift = "Morning";
    } else if (shifts.isNotEmpty) {
      selectedShift = shifts.first;
    } else {
      selectedShift = null;
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(selectedDate) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked.toIso8601String().split('T')[0];
      });
      await _refreshData();
    }
  }

  Future<void> _refreshData() async {
    final vm = Provider.of<SpareViewModel>(context, listen: false);
    vm.operationDate = selectedDate;

    await Future.wait([
      vm.fetchVehicleData("spare"),
      vm.fetchSpareDetails(selectedDate),
    ]);

    final spareMap = vm.spareByShift;
    final submittedDetails = vm.spareDetails;

    final updatedList = <Map<String, dynamic>>[];

    spareMap.forEach((shift, data) {
      for (var vehicle in data.vehicles) {
        final alreadySubmitted = submittedDetails.any(
              (detail) =>
          detail['vehicle']?.toString().toUpperCase() == vehicle.toUpperCase() &&
              detail['shift'] == shift,
        );

        if (!alreadySubmitted) {
          updatedList.add({
            "vehicleNo": vehicle,
            "shift": shift,
            "reason": null,
          });
        }
      }
    });

    setState(() {
      vehicleList = updatedList;

      final shifts = updatedList.map((v) => v['shift']).toSet().toList();
      if (shifts.contains("Morning")) {
        selectedShift = "Morning";
      } else if (shifts.isNotEmpty) {
        selectedShift = shifts.first;
      } else {
        selectedShift = "All";
      }
    });
  }

  void _submit() async {
    final filteredList = vehicleList
        .where((v) => v["reason"] != null && v["reason"].toString().isNotEmpty)
        .toList();

    if (filteredList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one reason before submitting")),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final vm = Provider.of<SpareViewModel>(context, listen: false);
      await vm.submitSpareVehicles(
        action: "add",
        vehicles: filteredList,
        date: selectedDate,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Spare vehicle data submitted successfully")),
      );

      await Future.delayed(const Duration(milliseconds: 300));
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Submission failed: $e")),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<SpareViewModel>(context);
    final List<Map<String, dynamic>> spareReason = vm.spareReason;

    final filteredList = selectedShift == null || selectedShift == 'All'
        ? vehicleList
        : vehicleList.where((v) => v['shift'] == selectedShift).toList();


    final availableShifts = vehicleList.map((v) => v['shift']).toSet().toList();

    return Scaffold(
      appBar: CommonAppBar(
        title: "Add Spare Vehicle",
      ),
      // appBar: AppBar(
      //   backgroundColor: Color(0xFF00559D),
      //   leading: IconButton(
      //     icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: SizeConfig.adaptiveIconSize(20)),
      //     onPressed: () => Navigator.of(context).pop(),
      //   ),
      //   title: Text(
      //     "Add Spare Vehicle",
      //     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(20), color: Colors.white),
      //   ),
      // ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.adaptiveWidth(12),
          vertical: SizeConfig.adaptiveHeight(12),
        ),
        child: Column(
          children: [
            /// 🔹 Date + Shift Filter

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 🔹 Date Filter
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Select Date",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: SizeConfig.adaptiveFontSize(14),
                      ),
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(4)),
                    GestureDetector(
                      onTap: () => _pickDate(context),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: SizeConfig.adaptiveWidth(12),
                          vertical: SizeConfig.adaptiveHeight(8),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, size: SizeConfig.adaptiveIconSize(18)),
                            SizedBox(width: SizeConfig.adaptiveWidth(8)),
                            Text(
                              selectedDate,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: SizeConfig.adaptiveFontSize(16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // 🔹 Shift Dropdown
                if (availableShifts.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Select Shift",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: SizeConfig.adaptiveFontSize(14),
                        ),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(4)),
                      SizedBox(
                        width: 140, // adjust width if needed
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12)),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: selectedShift,
                              borderRadius: BorderRadius.circular(12),
                              items: ['All', ...availableShifts].map((shift) {
                                return DropdownMenuItem<String>(
                                  value: shift,
                                  child: Text(shift),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedShift = value;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(16)),

            /// 🔹 Table Header
            Container(
              padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(10)),
              color: Colors.blue.shade50,
              child: Row(
                children: [
                  Expanded(flex: 1, child: Text('S.No', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text('Vehicle Number', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text('Reason', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text('Shift', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            Divider(height: SizeConfig.adaptiveHeight(1), thickness: 1),

            /// 🔹 List
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshData,
                child: filteredList.isEmpty
                    ? const Center(child: Text("No vehicles available for selected shift"))
                    : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: filteredList.length,
                  separatorBuilder: (_, __) => Divider(height: SizeConfig.adaptiveHeight(1)),
                  itemBuilder: (context, index) {
                    final vehicle = filteredList[index];
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(10)),
                      child: Row(
                        children: [
                          Expanded(flex: 1, child: Text('${index + 1}')),
                          Expanded(flex: 3, child: Text(vehicle['vehicleNo'] ?? '')),
                          Expanded(
                            flex: 3,
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: vehicle["reason"],
                              hint: const Text('Select'),
                              underline: const SizedBox(),
                              items: spareReason.map((reasonMap) {
                                final reason = reasonMap['reason'] ?? '';
                                return DropdownMenuItem<String>(
                                  value: reason,
                                  child: Text('. $reason'),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  vehicleList.firstWhere((v) =>
                                  v['vehicleNo'] == vehicle['vehicleNo'] &&
                                      v['shift'] == vehicle['shift'])["reason"] = value;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(vehicle["shift"] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(16)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
          child: SizedBox(
            width: double.infinity,
            child: _isSubmitting
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF00559D),
                padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
              ),
              child: Text(
                "Submit",
                style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
