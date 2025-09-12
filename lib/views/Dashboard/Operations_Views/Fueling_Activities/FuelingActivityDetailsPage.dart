import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../Utils/size_config.dart';
import '../../../../services/api_service.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Fueling_Activity/FuelingActivityViewModel.dart';

class FuelingActivityDetailPage extends StatefulWidget {
  final Map<String, dynamic> vehicleDetails;

  FuelingActivityDetailPage({Key? key, required this.vehicleDetails}) : super(key: key);

  @override
  _FuelingActivityDetailPageState createState() => _FuelingActivityDetailPageState();
}

class _FuelingActivityDetailPageState extends State<FuelingActivityDetailPage> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final viewModel = Provider.of<FuelingActivityViewModel>(context, listen: false);

      // 💡 Clear fields first
      viewModel.clearFormFields();

      // ✅ Then set default date
      if (viewModel.transactionDateController.text.isEmpty) {
        viewModel.transactionDateController.text =
        DateTime.now().toLocal().toString().split(' ')[0];
      }

      // 🚀 Continue fetching data
      viewModel.setVehicleDetails(widget.vehicleDetails);

      final String? vehicleId = widget.vehicleDetails["vehicle_id"]?.toString();

      try {
        print("Fetching dropdown data...");

        await viewModel.fetchVehicleData("fueling_vendor");
        await Future.delayed(Duration(milliseconds: 300));

        await viewModel.fetchVehicleData("driver");
        await Future.delayed(Duration(milliseconds: 300));

        if (vehicleId != null && vehicleId.isNotEmpty) {
          await viewModel.fetchAssignedDriver(vehicleId);
        }

        print("Assigned Driver: ${viewModel.selectedDriver?.driverName}");

        await viewModel.fetchVehicleData("fueling_booth");
        await Future.delayed(Duration(milliseconds: 300));

        setState(() {}); // Triggers UI rebuild with loaded data
      } catch (e) {
        print("Error fetching dropdowns: $e");
      }
    });
  }









  @override
  void dispose() {
    // transactionDateController.dispose();
    super.dispose();
  }



  Future<void> _selectDateTime(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        // Combine Date & Time
        DateTime combinedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        // Format as "yyyy-MM-dd HH:mm:ss"
        String formattedDateTime = DateFormat("yyyy-MM-dd HH:mm:ss").format(combinedDateTime);

        setState(() {
          controller.text = formattedDateTime;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    final viewModel = Provider.of<FuelingActivityViewModel>(context);

    // viewModel.transactionDateController.text = DateTime.now().toLocal().toString().split(' ')[0];

    // viewModel.setVehicleDetails(widget.vehicleDetails);
    //
    // final String? vehicleId = widget.vehicleDetails["vehicle_id"]?.toString();
    //
    // viewModel.transactionDateController.text = DateTime.now().toLocal().toString().split(' ')[0];



    return Scaffold(
      appBar: AppBar(
        title: Text("Fueling Activity Details", style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(20.0))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {

                final viewModel = Provider.of<FuelingActivityViewModel>(context, listen: false);

                final String? vehicleId = viewModel.vehicleDetails["vehicle_id"]?.toString();
                viewModel.transactionDateController.text = DateTime.now().toLocal().toString().split(' ')[0];

                await viewModel.fetchVehicleData("vehicle");
                await viewModel.fetchVehicleData("fueling_vendor");
                await viewModel.fetchVehicleData("driver");

                if (vehicleId != null && vehicleId.isNotEmpty) {
                  await viewModel.fetchAssignedDriver(vehicleId); // Set selectedDriver
                }
                await viewModel.fetchVehicleData("fueling_booth");
                // await viewModel.fetchVehicleData("vehicle");
                // await viewModel.fetchVehicleData("fueling_vendor");
                // await viewModel.fetchVehicleData("driver");
                // if (vehicleId != null && vehicleId.isNotEmpty) {
                //   await viewModel.fetchAssignedDriver(vehicleId); // Set selectedDriver
                // }
                // await viewModel.fetchVehicleData("fueling_booth");
              },
              child: ListView(
                padding: SizeConfig.adaptivePadding(12.0),
                children: [
                  _buildTitle("Transaction Date"),
                  _buildCard(
                    GestureDetector(
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (pickedDate != null) {
                          viewModel.transactionDateController.text = "${pickedDate.toLocal()}".split(' ')[0];
                        }
                      },
                      child: AbsorbPointer(
                        child: TextField(
                          controller: viewModel.transactionDateController,
                          decoration: InputDecoration(
                            labelText: "Select Transaction Date",
                            border: InputBorder.none,
                            prefixIcon: Icon(Icons.calendar_today, color: Color(0xFF00559D)),
                          ),
                        ),
                      ),
                    ),
                  ),

                  _buildTitle("Vehicle Number"),
                  _buildDetailCard("Enter Vehicle Number", viewModel.vehicleDetails["registration"] ?? "N/A"),
                  _buildTitle("Fuel Type"),
                  _buildDetailCard("Enter Fuel Type", viewModel.vehicleDetails["fuel_type"] ?? "N/A"),

                  _buildTitle("Driver"),
                  viewModel.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : _buildDropdownWithSearch(
                    context,
                    key: "driver",
                    title: "Select Driver",
                    items: viewModel.driverList
                        .map((e) => "${e.driverName ?? 'Unknown Driver'} (${e.driverDepotCode ?? 'N/A'})")
                        .toList(),
                    selectedValue: viewModel.selectedDriver != null
                        ? "${viewModel.selectedDriver!.driverName ?? 'Unknown Driver'} (${viewModel.selectedDriver!.driverDepotCode ?? 'N/A'})"
                        : null,
                    onChanged: (value) {
                      try {
                        final selected = viewModel.driverList.firstWhere(
                              (d) => "${d.driverName ?? 'Unknown Driver'} (${d.driverDepotCode ?? 'N/A'})" == value,
                        );
                        viewModel.selectedDriver = selected;
                        viewModel.notifyListeners();
                      } catch (e) {
                        print("Driver not found for selected value: $value");
                      }
                    },
                    isLoading: viewModel.isLoading,
                  ),

                  _buildTitle("Fuel Vendor"),
                  _buildDropdownWithSearch(
                    context,
                    key: "fueling_vendor",
                    title: "Select Vendor",
                    items: viewModel.fuelingVendors.map((e) => e.vendorName ?? "Unknown").toList(),
                    selectedValue: viewModel.selectedVendor?.vendorName,
                    onChanged: (value) {
                      viewModel.selectedVendor = viewModel.fuelingVendors.firstWhere(
                            (v) => v.vendorName == value,
                      );
                    },
                    isLoading: viewModel.isLoading,
                  ),

                  _buildTitle("Dispenser"),
                  viewModel.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : _buildDropdownWithSearch(
                    context,
                    key: "fueling_booth",
                    title: "Select Booth",
                    items: viewModel.fuelingBooths.map((e) => e.boothCode ?? "Unknown").toList(),
                    selectedValue: viewModel.selectedBooths?.boothCode,
                    onChanged: (value) {
                      viewModel.selectedBooths = viewModel.fuelingBooths.firstWhere(
                              (b) => b.boothCode == value,
                      );
                    },
                    isLoading: viewModel.isLoading,
                  ),

                  _buildTitle("Gun Type"),
                  _buildCard(
                    DropdownButtonFormField<String>(
                      value: viewModel.chargingType,
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          viewModel.chargingType = newValue;
                          viewModel.notifyListeners();
                        }
                      },
                      items: ["Normal Charging", "Fast Charging"].map((String type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        labelText: "Select Charging Type",
                        prefixIcon: Icon(Icons.electric_bolt, color: Color(0xFF00559D)),
                      ),
                    ),
                  ),



                  _buildTitle("Select Number of Guns Used"),
                  _buildCard(_buildRadioButtons()),

                  // _buildTitle("Charging Start SOC"),
                  // _buildCard(_buildInputField("Enter Start SOC", viewModel.startSOCController, keyboardType: TextInputType.number,validator: (value) {
                  //   final soc = double.tryParse(value ?? '');
                  //   if (soc == null || soc < 0 || soc > 100) {
                  //     return 'Start SOC must be between 0 and 100';
                  //   }
                  //   return null;
                  // })),
                  // _buildTitle("Charging Stop SOC"),
                  // _buildCard(_buildInputField("Enter Stop SOC", viewModel.stopSOCController, keyboardType: TextInputType.number,validator: (value) {
                  //   final soc = double.tryParse(value ?? '');
                  //   if (soc == null || soc < 0 || soc > 100) {
                  //     return 'Stop SOC must be between 0 and 100';
                  //   }
                  //   return null;
                  // },)),
                  // _buildTitle("Charging Start Time"),
                  // _buildCard(_buildDateTimePicker("Charging Start Time", viewModel.startTimeController,validator: (value) {
                  //   try {
                  //     final date = DateFormat("yyyy-MM-dd HH:mm:ss").parseStrict(value ?? '');
                  //     if (date.isAfter(DateTime.now())) {
                  //       return 'Start time can\'t be in the future';
                  //     }
                  //   } catch (e) {
                  //     return 'Invalid date format';
                  //   }
                  //   return null;
                  // },)),
                  // _buildTitle("Charging Stop Time"),
                  // _buildCard(_buildDateTimePicker("Charging Stop Time", viewModel.stopTimeController,validator: (value) {
                  //   try {
                  //     final date = DateFormat("yyyy-MM-dd HH:mm:ss").parseStrict(value ?? '');
                  //     if (date.isAfter(DateTime.now())) {
                  //       return 'Start time can\'t be in the future';
                  //     }
                  //   } catch (e) {
                  //     return 'Invalid date format';
                  //   }
                  //   return null;
                  // },)),
                  _buildTitle("Charging Start SOC"),
                  _buildCard(_buildInputField("Enter Start SOC", viewModel.startSOCController, keyboardType: TextInputType.number,errorText: viewModel.startSOCError,)),
                  _buildTitle("Charging Stop SOC"),
                  _buildCard(_buildInputField("Enter Stop SOC", viewModel.stopSOCController, keyboardType: TextInputType.number,errorText: viewModel.stopSOCError,)),
                  _buildTitle("Charging Start Time"),
                  _buildCard(_buildDateTimePicker("Charging Start Time", viewModel.startTimeController)),
                  _buildTitle("Charging Stop Time"),
                  _buildCard(_buildDateTimePicker("Charging Stop Time", viewModel.stopTimeController)),
                  _buildTitle("Electricity Consumed (KWH)"),
                  _buildCard(_buildInputField("Enter Electricity Consumed", viewModel.electricityConsumedController, keyboardType: TextInputType.numberWithOptions(decimal: true),errorText: viewModel.quantityError,)),
                  _buildTitle("Odometer Reading"),
                  _buildCard(_buildInputField("Enter Odometer Reading", viewModel.odometerReadingController, keyboardType: TextInputType.numberWithOptions(decimal: true))),
                  buildImagePicker(label: "Upload Bill Image", fieldName: "upload_fueling_slip", imageFile: viewModel.upload_fueling_slip, context: context),
                  //buildImagePicker(label: "Upload Receipt Image", fieldName: "receiptFile", imageFile: viewModel.receiptFile, context: context),
                ],
              ),
            ),
          ),
        ],
      ),
      // bottomNavigationBar: BottomAppBar(
      //   color: Colors.white,
      //   child: Padding(
      //     padding: SizeConfig.adaptivePadding(4.0),
      //     child: ElevatedButton(
      //       onPressed: () async {
      //         if (_formKey.currentState?.validate() ?? false) {
      //         // await viewModel.submitFuelingActivity(context);
      //         Provider.of<FuelingActivityViewModel>(context, listen: false)
      //             .submitFuelingActivity(context);
      //         } else {
      //           // 🔴 Show validation errors
      //           ScaffoldMessenger.of(context).showSnackBar(
      //             SnackBar(content: Text("❌ Please correct the errors."), backgroundColor: Colors.red),
      //           );
      //         }
      //       },
      //       style: ElevatedButton.styleFrom(
      //         backgroundColor: Color(0xFF00559D),
      //         foregroundColor: Colors.white,
      //         padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(12.0)),
      //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0))),
      //       ),
      //       child: Text("Add Fuel Record", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0), fontWeight: FontWeight.bold)),
      //     ),
      //   ),
      // ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        child: Padding(
          padding: SizeConfig.adaptivePadding(4.0),
          child: ElevatedButton(
            onPressed: () async {
              // await viewModel.submitFuelingActivity(context);
              Provider.of<FuelingActivityViewModel>(context, listen: false)
                  .submitFuelingActivity(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF00559D),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(12.0)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0))),
            ),
            child: Text("Add Fuel Record", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0), fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );

  }



  // Widget _buildInputField(String hintText, TextEditingController controller, {TextInputType keyboardType = TextInputType.text, String? Function(String?)? validator}) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(5.0)),
  //     child: TextFormField(
  //       controller: controller,
  //       keyboardType: keyboardType,
  //       validator: validator,
  //       autovalidateMode: AutovalidateMode.onUserInteraction,
  //       decoration: InputDecoration(
  //         hintText: hintText,
  //          border: InputBorder.none,
  //         contentPadding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0), vertical: SizeConfig.adaptiveHeight(12.0)),
  //       ),
  //     ),
  //   );
  // }



  // Widget _buildDateTimePicker(String hintText, TextEditingController controller,{String? Function(String?)? validator}) {
  //   return GestureDetector(
  //     onTap: () => _selectDateTime(context, controller),
  //     child: AbsorbPointer(
  //       child: _buildInputField(hintText, controller),
  //     ),
  //   );
  // }

  Widget _buildInputField(String hintText, TextEditingController controller, {TextInputType keyboardType = TextInputType.text,String? errorText}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(5.0)),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,

        decoration: InputDecoration(
          hintText: hintText,
          errorText: errorText,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0), vertical: SizeConfig.adaptiveHeight(12.0)),
        ),
      ),
    );
  }

  // Widget _buildDateTimePicker(String label, TextEditingController controller,
  //     {String? Function(String?)? validator}) {
  //   return GestureDetector(
  //     onTap: () async {
  //       await _selectDateTime(context, controller);
  //       setState(() {});
  //     },
  //     child: AbsorbPointer(
  //       child: TextFormField(
  //         controller: controller,
  //         validator: validator,
  //         autovalidateMode: AutovalidateMode.onUserInteraction,
  //         decoration: InputDecoration(
  //           labelText: label,
  //           border: InputBorder.none,
  //           prefixIcon: Icon(Icons.access_time, color: Color(0xFF00559D)),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildDateTimePicker(String hintText, TextEditingController controller) {
    return GestureDetector(
      onTap: () => _selectDateTime(context, controller),
      child: AbsorbPointer(
        child: _buildInputField(hintText, controller),
      ),
    );
  }



  Widget _buildCard(Widget child) {
    return Card(
      margin: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(10.0)),
      child: Padding(
        padding: SizeConfig.adaptivePadding(10.0),
        child: child,
      ),
    );
  }




  Widget _buildRadioButtons() {
    return Consumer<FuelingActivityViewModel>(
      builder: (context, viewModel, child) {
        return Row(
          children: [
            Radio(
              value: 1,
              groupValue: viewModel.selectedGuns,
              onChanged: (value) {
                debugPrint("📌 User selected: $value Guns");
                viewModel.setSelectedGuns(value as int);
              },
            ),
            const Text("1 Gun"),
            const SizedBox(width: 20),
            Radio(
              value: 2,
              groupValue: viewModel.selectedGuns,
              onChanged: (value) {
                debugPrint("📌 User selected: $value Guns");
                viewModel.setSelectedGuns(value as int);
              },
            ),
            const Text("2 Guns"),
          ],
        );
      },
    );
  }



  Widget _buildDetailCard(String hint, String? value) {
    return value == null || value.isEmpty
        ? Card(
      margin: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(10.0)),
      child: ListTile(
        title: Text(hint, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14.0), color: Colors.grey)),
        subtitle: Text("N/A", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0))),
      ),
    )
        : Card(
      margin: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(10.0)),
      child: ListTile(
        title: Text(value, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0))), // Only show value
      ),
    );
  }



  Widget _buildTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(5.0)),
      child: Text(title, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), fontWeight: FontWeight.bold)),
    );
  }






  Widget _buildDropdownWithSearch(
      BuildContext context, {
        required String key,
        required String title,
        required List<String> items,
        required String? selectedValue,
        required Function(String) onChanged,
        required bool isLoading,
      }) {
    return Consumer<FuelingActivityViewModel>(
      builder: (context, viewModel, child) {
        bool isOpen = viewModel.activeDropdown == key;

        // Persist controller between rebuilds
        final TextEditingController searchController = TextEditingController();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                if (isOpen) {
                  viewModel.setActiveDropdown(""); // Close dropdown
                } else {
                  viewModel.setActiveDropdown(key); // Open dropdown
                }
              },
              child: Card(
                margin: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(10.0)),
                child: ListTile(
                  title: Text(selectedValue ?? title),
                  trailing: Icon(isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down),
                ),
              ),
            ),
            if (isOpen)
              Card(
                margin: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(10.0)),
                child: StatefulBuilder(
                  builder: (context, setInnerState) {
                    // Persistent filtered list
                    List<String> filteredItems = List.from(items);

                    void filterList(String query) {
                      setInnerState(() {
                        filteredItems = items
                            .where((item) =>
                            item.toLowerCase().contains(query.toLowerCase()))
                            .toList();
                      });
                    }

                    // Manually trigger initial filter if controller has value
                    if (searchController.text.isNotEmpty) {
                      filteredItems = items
                          .where((item) => item
                          .toLowerCase()
                          .contains(searchController.text.toLowerCase()))
                          .toList();
                    }

                    return Column(
                      children: [
                        Padding(
                          padding: SizeConfig.adaptivePadding(8.0),
                          child: TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: "Search $title",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (value) {
                              filterList(value);
                            },
                          ),
                        ),
                        SizedBox(
                          height: SizeConfig.adaptiveHeight(150.0),
                          child: isLoading
                              ? Center(child: CircularProgressIndicator())
                              : filteredItems.isNotEmpty
                              ? ListView.builder(
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                title: Text(filteredItems[index]),
                                onTap: () {
                                  onChanged(filteredItems[index]);
                                  viewModel.setActiveDropdown(""); // Collapse dropdown
                                },
                              );
                            },
                          )
                              : Center(child: Text("No data available")),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }




  Widget buildImagePicker({
    required BuildContext context,
    required String label,
    required String fieldName,
    required XFile? imageFile,
    bool isMandatory = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: const TextStyle(fontSize: 16.0, color: Colors.black),
              ),
              if (isMandatory)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(fontSize: 16.0, color: Colors.red),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              builder: (BuildContext bottomSheetContext) {
                return Wrap(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.camera_alt, color: Color(0xFF00559D)),
                      title: const Text('Capture from Camera'),
                      onTap: () {
                        Navigator.pop(bottomSheetContext);
                        Provider.of<FuelingActivityViewModel>(context, listen: false)
                            .selectImage(context, fieldName, true);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.photo, color: Color(0xFF00559D)),
                      title: const Text('Select from Gallery'),
                      onTap: () {
                        Navigator.pop(bottomSheetContext);
                        Provider.of<FuelingActivityViewModel>(context, listen: false)
                            .selectImage(context, fieldName, false);
                      },
                    ),
                  ],
                );
              },
            );
          },
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Container(
              height: 150.0,
              alignment: Alignment.center,
              child: (imageFile != null && File(imageFile.path).existsSync())
                  ? Image.file(File(imageFile.path), fit: BoxFit.cover)
                  : const Text("Tap to select image"),
            ),
          ),
        ),
        if (isMandatory && (imageFile == null || !File(imageFile.path).existsSync()))
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              "This field is mandatory",
              style: TextStyle(color: Colors.red, fontSize: 14.0),
            ),
          ),
      ],
    );
  }



}

