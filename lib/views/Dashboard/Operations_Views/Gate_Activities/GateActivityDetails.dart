// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../view_models/Dashboard/Opeartions_ViewModel/GateActivity_Management_System/GateActivityDetailsViewModel.dart';
//
// class GateActivityDetailsPage extends StatefulWidget {
//   final String vehicleNumber;
//
//   GateActivityDetailsPage({required this.vehicleNumber});
//
//   @override
//   _GateActivityDetailsPageState createState() => _GateActivityDetailsPageState();
// }
//
// class _GateActivityDetailsPageState extends State<GateActivityDetailsPage> {
//   final TextEditingController _odometerController = TextEditingController();
//   final TextEditingController _socController = TextEditingController();
//   final TextEditingController _remarksController = TextEditingController();
//
//   late GateActivityDetailsViewModel _viewModel;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _viewModel = Provider.of<GateActivityDetailsViewModel>(context, listen: false);
//       _viewModel.fetchVehicleDetails(widget.vehicleNumber);
//     });
//   }
//
//   Future<void> _refreshData() async {
//     await _viewModel.fetchVehicleDetails(widget.vehicleNumber);
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Gate Activity Details", style: TextStyle(color: Colors.white)),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Consumer<GateActivityDetailsViewModel>(
//         builder: (context, viewModel, child) {
//           if (viewModel.isLoading) {
//             return Center(child: CircularProgressIndicator());
//           } else if (viewModel.vehicleDetails == null) {
//             return Center(child: Text("No details available"));
//           }
//
//           final details = viewModel.vehicleDetails!;
//           bool isOutType = details.type.toUpperCase() == "OUT";
//
//           return RefreshIndicator(
//             onRefresh: _refreshData,
//             child: SingleChildScrollView(
//               padding: EdgeInsets.all(12.0),
//               physics: AlwaysScrollableScrollPhysics(),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Title
//                   Text(
//                     "Duty Details",
//                     style: TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   SizedBox(height: 12),
//
//                   // Duty details as cards
//                   _buildDetailCard("Trip Id", details.dutyId),
//                   _buildDetailCard("Bus Number", details.bus),
//                   _buildDetailCard("Start Point", details.startPoint),
//                   _buildDetailCard("Out Shedding Time", details.outSheddingTime),
//                   _buildDetailCard("In Shedding Time", details.inSheddingTime),
//                   _buildDetailCard("Shift", details.shift),
//                   _buildDetailCard("Driver", details.driver),
//                   _buildDetailCard("Conductor", details.conductor.isNotEmpty ? details.conductor : "N/A"),
//                   _buildDetailCard("Schedule Code", details.scheduleCode),
//                   _buildDetailCard("Type", details.type),
//
//                   SizedBox(height: 16),
//
//                   // Activity Status Title
//                   Text(
//                     "Activity Status",
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//
//                   // Gate In / Gate Out Buttons
//                   Card(
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Padding(
//                       padding: EdgeInsets.all(10),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 // Handle Gate In action
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: isOutType ? Color(0xFF00559D) : Colors.white,
//                                 foregroundColor: isOutType ? Colors.white : Color(0xFF00559D),
//                                 padding: EdgeInsets.symmetric(vertical: 14),
//                                 side: BorderSide(color: Color(0xFF00559D)),
//                                 shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               ),
//
//                               child: Text("Gate In"),
//                             ),
//                           ),
//                           SizedBox(width: 12),
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 // Handle Gate Out action
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: isOutType ? Colors.white : Color(0xFF00559D),
//                                 foregroundColor: isOutType ? Color(0xFF00559D) : Colors.white,
//                                 padding: EdgeInsets.symmetric(vertical: 14),
//                                 side: BorderSide(color: Color(0xFF00559D)),
//                                 shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//
//                               ),
//                               ),
//                               child: Text("Gate Out"),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//
//                   SizedBox(height: 16),
//
//                   // Bus Odometer Title & Field
//                   _buildTitleWithStar("Bus Odometer"),
//                   _buildInputCard(_odometerController, "Enter bus odometer reading"),
//
//                   // Bus SOC % Title & Field
//                   _buildTitleWithStar("Bus SOC %"),
//                   _buildInputCard(_socController, "Enter bus SOC percentage"),
//
//                   // Remarks Title & Field (without mandatory *)
//                   _buildTitle("Remarks"),
//                   _buildInputCard(_remarksController, "Enter remarks (optional)"),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//
//       // Bottom Submit Button
//       bottomNavigationBar: BottomAppBar(
//         color: Colors.white,
//         child: Padding(
//           padding: EdgeInsets.all(4.0),
//           child: ElevatedButton(
//             onPressed: () {
//               // Handle submit
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Color(0xFF00559D),
//               foregroundColor: Colors.white,
//               padding: EdgeInsets.symmetric(vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: Text(
//               "Submit",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Card for displaying details
//   Widget _buildDetailCard(String label, String value) {
//     return Card(
//       elevation: 3,
//       margin: EdgeInsets.symmetric(vertical: 6),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blueGrey,
//               ),
//             ),
//             Text(
//               value,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Title with * indicator for mandatory fields
//   Widget _buildTitleWithStar(String title) {
//     return Padding(
//       padding: EdgeInsets.only(top: 10, bottom: 4),
//       child: RichText(
//         text: TextSpan(
//           text: title,
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: Colors.black87,
//           ),
//           children: [
//             TextSpan(
//               text: " *",
//               style: TextStyle(
//                 color: Colors.red,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Title without mandatory indicator
//   Widget _buildTitle(String title) {
//     return Padding(
//       padding: EdgeInsets.only(top: 10, bottom: 4),
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: 16,
//           fontWeight: FontWeight.bold,
//           color: Colors.black87,
//         ),
//       ),
//     );
//   }
//
//   // Card for input fields with hint text
//   Widget _buildInputCard(TextEditingController controller, String hintText) {
//     return Card(
//       elevation: 3,
//       margin: EdgeInsets.symmetric(vertical: 6),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(12.0),
//         child: TextField(
//           controller: controller,
//           keyboardType: TextInputType.text,
//           decoration: InputDecoration(
//             border: InputBorder.none,
//             filled: true,
//             fillColor: Colors.grey.shade100,
//             hintText: hintText,
//             contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Gate_ActivityModel/GateActivityDetailsModel.dart';
import '../../../../services/api_service.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/GateActivity_Management_System/GateActivityDetailsViewModel.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/GateActivity_Management_System/GateActivityViewModel.dart';

class GateActivityDetailsPage extends StatefulWidget {
  final String vehicleNumber;
  final String operationDate;

  GateActivityDetailsPage({required this.vehicleNumber, required this.operationDate});

  @override
  _GateActivityDetailsPageState createState() => _GateActivityDetailsPageState();
}

class _GateActivityDetailsPageState extends State<GateActivityDetailsPage> {
  final TextEditingController _odometerController = TextEditingController();
  final TextEditingController _socController = TextEditingController();
  final TextEditingController _batteryTemperatureController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  String? _odometerError;
  String? _socError;
  String? _batteryTemperatureError;

  late GateActivityDetailsViewModel _viewModel;
  String? selectedReasonId;
  String? _lateOutError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel = Provider.of<GateActivityDetailsViewModel>(context, listen: false);
      _viewModel.fetchVehicleDetails(widget.vehicleNumber,widget.operationDate);

    });
    _odometerController.addListener(_validateOdometer);
    _socController.addListener(_validateSOC);
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<NetworkService>(context, listen: false).initialize(context);
    // });
  }

  void _validateOdometer() {
    print("Validating odometer input: ${_odometerController.text}");
    final details = _viewModel.vehicleDetails;
    if (details == null) {
      print("No vehicle details yet");
      return;
    }

    double? lastKmReading;
    if (details.type.toUpperCase() == "OUT") {
      final raw = details.actInSheddingKm;
      print("actInSheddingKm: $raw");
      lastKmReading = double.tryParse(raw ?? '');
    } else {
      final raw = details.actOutSheddingKm;
      print("actOutSheddingKm: $raw");
      lastKmReading = double.tryParse(raw ?? '');
    }

    print("Last KM Reading: $lastKmReading");

    if (lastKmReading == null) {
      print("Last KM Reading is null, skipping related validations");
    }

    final double enteredOdometer = double.tryParse(_odometerController.text) ?? 0.0;
    print("Entered Odometer: $enteredOdometer");

    String? error;

    if (_odometerController.text.isEmpty) {
      error = "Please enter the bus odometer reading";
    } else if (lastKmReading != null && enteredOdometer < lastKmReading) {
      error = "Odometer reading cannot be less than last KM reading ($lastKmReading)";
    } else if (lastKmReading != null && (enteredOdometer - lastKmReading) > 200.0) {
      error = "Odometer reading should not increase more than 200 KM from last reading ($lastKmReading)";
    }

    if (error != _odometerError) {
      print("Odometer error changed to: $error");
      setState(() {
        _odometerError = error;
      });
      print("Odometer validation error set: $error");
    } else {
      print("No error in odometer validation");
    }
  }

  // void _validateSOC() {
  //
  //   print("Validating SOC input: ${_socController.text}");
  //   final details = _viewModel.vehicleDetails;
  //   if (details == null) {
  //     print("No vehicle details yet");
  //     return;
  //   }
  //
  //   double? lastSOC;
  //   if (details.type.toUpperCase() == "OUT") {
  //     final raw = details.actInSheddingSoc;
  //     print("actInSheddingSoc: $raw");
  //     lastSOC = double.tryParse(raw ?? '');
  //   } else {
  //     final raw = details.actOutSheddingSoc;
  //     print("actOutSheddingSoc: $raw");
  //     lastSOC = double.tryParse(raw ?? '');
  //   }
  //
  //   print("Last SOC Reading: $lastSOC");
  //
  //   if (lastSOC == null) {
  //     print("Last SOC Reading is null, skipping related validations");
  //   }
  //
  //
  //
  //
  //   final String socText = _socController.text.trim();
  //   double? enteredSOC = double.tryParse(socText);
  //
  //   print("Parsed SOC: $enteredSOC");
  //
  //   String? error;
  //
  //   if (socText.isEmpty) {
  //     error = "Please enter the SOC % value";
  //   } else if (enteredSOC == null) {
  //     error = "Invalid SOC %, please enter a number";
  //   } else if (enteredSOC < 0) {
  //     error = "SOC % should not be negative";
  //   } else if (enteredSOC > 100) {
  //     error = "SOC % should not exceed 100";
  //   }
  //
  //   if (error != _socError) {
  //     print("SOC error changed to: $error");
  //     setState(() {
  //       _socError = error;
  //     });
  //     print("SOC validation error set: $error");
  //   } else {
  //     print("No error in SOC validation");
  //   }
  // }

  void _validateSOC() {
    print("Validating SOC input: ${_socController.text}");
    final details = _viewModel.vehicleDetails;
    if (details == null) {
      print("No vehicle details yet");
      return;
    }

    double? lastSOC;
    if (details.type.toUpperCase() == "OUT") {
      final raw = details.actInSheddingSoc;
      print("actInSheddingSoc: $raw");
      lastSOC = double.tryParse(raw ?? '');
    } else {
      final raw = details.actOutSheddingSoc;
      print("actOutSheddingSoc: $raw");
      lastSOC = double.tryParse(raw ?? '');
    }

    print("Last SOC Reading: $lastSOC");

    final String socText = _socController.text.trim();
    double? enteredSOC = double.tryParse(socText);

    print("Parsed SOC: $enteredSOC");

    String? error;

    if (socText.isEmpty) {
      error = "Please enter the SOC % value";
    } else if (enteredSOC == null) {
      error = "Invalid SOC %, please enter a number";
    } else if (enteredSOC < 0) {
      error = "SOC % should not be negative";
    } else if (enteredSOC > 100) {
      error = "SOC % should not exceed 100";
    } else if (lastSOC != null && enteredSOC > lastSOC) {
      error = "SOC reading cannot be greater than last SOC reading ($lastSOC)";
    }

    if (error != _socError) {
      print("SOC error changed to: $error");
      setState(() {
        _socError = error;
      });
    } else {
      print("No error in SOC validation");
    }
  }





  @override
  void dispose() {
    _odometerController.removeListener(_validateOdometer);
    _socController.removeListener(_validateSOC);
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await _viewModel.fetchVehicleDetails(widget.vehicleNumber, widget.operationDate);
  }


  Future<void> _submitData() async {
    _validateOdometer();
    _validateSOC();
    setState(() {
      _odometerError = _odometerController.text.isEmpty ? "Please enter the bus odometer reading" : null;
      _socError = _socController.text.isEmpty ? "Please enter the bus SOC percentage" : null;
      _batteryTemperatureError = _batteryTemperatureController.text.isEmpty ? "Please enter Battery Temperature °C" : null;
      _lateOutError = null; // clear error initially

    });

    if (_odometerError != null || _socError != null || _batteryTemperatureError!= null) {
      return; // Stop submission if validation fails
    }

    final details = _viewModel.vehicleDetails;
    if (details == null) return;

    final bool isLateOut = _isLateOut(details);

    // Validate Late Out Reason if applicable
    if (isLateOut && (selectedReasonId == null || selectedReasonId!.isEmpty)) {
      setState(() {
        _lateOutError = "Please select a reason for late Out Shedding";
      });
      return;
    }
    // Fetch last KM reading as double (support decimal)
    final double? lastKmReading = double.tryParse(
      details.type.toUpperCase() == "OUT"
          ? details.actInSheddingKm ?? ''
          : details.actOutSheddingKm ?? '',
    );

    // Fetch entered odometer as double
    final String odometerText = _odometerController.text.trim();
    final double? enteredOdometer = double.tryParse(odometerText);

    // Validation 1: Check if parsing failed
    if (enteredOdometer == null) {
      setState(() {
        _odometerError = "Invalid odometer value";
      });
      return;
    }

    // Validation 2: Should not be less than last KM reading
    if (lastKmReading != null && enteredOdometer < lastKmReading) {
      setState(() {
        _odometerError = "Odometer reading cannot be less than last KM reading ($lastKmReading)";
      });
      return;
    }

    // Validation 3: Difference should not exceed 200 KM
    if (lastKmReading != null && (enteredOdometer - lastKmReading) > 200) {
      setState(() {
        _odometerError = "Odometer reading should not increase more than 200 KM from last reading ($lastKmReading)";
      });
      return;
    }



    final double? lastSOC = double.tryParse(
      details.type.toUpperCase() == "OUT"
          ? details.actInSheddingSoc ?? ''
          : details.actOutSheddingSoc ?? '',
    );

    final String SOCText = _socController.text.trim();
    final double? enteredSOC = double.tryParse(SOCText);

    if (enteredSOC == null || enteredSOC < 0 || enteredSOC > 100) {
      setState(() {
        if (enteredSOC == null) {
          _socError = "Please enter a valid SOC % value";
        } else if (enteredSOC < 0) {
          _socError = "SOC % should not be negative";
        }
        else {
          _socError = "SOC % should not exceed 100";
        }
      });
      return;
    }

    if (lastSOC != null && enteredSOC > lastSOC) {
      setState(() {
        _socError = "SOC reading cannot be greater than last SOC reading ($lastSOC)";
      });
      return;
    }





    final Map<String, dynamic> requestBody = {
      "dutyId": details.dutyId,
      "soc": enteredSOC,
      "odometer": enteredOdometer,
      "temp": int.tryParse(_batteryTemperatureController.text) ?? 0,
      "type": details.type,
      "late_out_reason_id": isLateOut ? selectedReasonId : null,
    };
    try {
      final apiService = ApiService();
      final response = await apiService.postRequest<Map<String, dynamic>>(
        "gate_activity.php",
        body: requestBody,
        onSuccess: (responseData) => responseData, // Directly return response
        includeTokenInBody: true, // Token will be included automatically
      );

      print(requestBody);
      print(response);

      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Submitted successfully!")),
        );
        await Future.delayed(Duration(seconds: 3));
        // Navigator.pop(context);
        Navigator.of(context).pop(true);
        Provider.of<GateActivityViewModel>(context,listen: false).fetchVehicleData();
      } else {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(content: Text("Submission failed. Please try again.")),
      //   );
      // }
        final message = response['message'] ?? "Submission failed. Please try again.";
        String userFriendlyMessage;

        if (message.contains("token")) {
          userFriendlyMessage = "Session expired. Please log in again.";
        } else if (message.contains("SOC detail")) {
          userFriendlyMessage = "Please enter the SOC%";
        } else if (message.contains("odometer")) {
          userFriendlyMessage = "Please check the vehicle odometer value.";
        } else if (message.contains("battery temperature")) {
          userFriendlyMessage = "Battery temperature is required.";
        } else if (message.contains("Duty Id is missing")) {
          userFriendlyMessage = "Something went wrong. Please try again later.";
        } else if (message.contains("Activity Type")) {
          userFriendlyMessage = "Invalid type value. Must be 'IN' or 'OUT'.";
        } else {
          userFriendlyMessage = message;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ $userFriendlyMessage")),
        );
      }
    }catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("An error occurred. Please check properly and try again and also check internet connection.")),
          );
        }


  }


  // Card for displaying details

  bool _isLateOut(GateActivityDetailsModel details) {
    if (details.type.toUpperCase() != "OUT") return false;

    try {
      final now = DateTime.now();

      final parts = details.outSheddingTime.split(":");
      final scheduledHour = int.parse(parts[0]);
      final scheduledMinute = int.parse(parts[1]);

      final scheduledTime = DateTime(
        now.year,
        now.month,
        now.day,
        scheduledHour,
        scheduledMinute,
      );

      final diff = now.difference(scheduledTime).inMinutes;

      return diff > 15;
    } catch (_) {
      return false;
    }
  }

  // Then your build() method


  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Gate Activity Details", style: TextStyle(color: Colors.white,fontSize: SizeConfig.adaptiveFontSize(20))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<GateActivityDetailsViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (viewModel.vehicleDetails == null) {
            return Center(child: Text("No details available"));
          }

          final details = viewModel.vehicleDetails!;
          bool isOutType = details.type.toUpperCase() == "OUT";

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              padding: SizeConfig.adaptivePadding(12.0),
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Duty Details",
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(20.0),
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(12.0)),
                  // _buildDetailCard("Trip Id", details.dutyId),
                  _buildGroupedDetailCard("Trip Id", details.dutyId,"Bus Number", details.bus ),
                  _buildGroupedDetailCard("Shift", details.shift, "Start Point", details.startPoint),
                  // _buildDetailCard("Start Point", details.startPoint),
                  _buildGroupedDetailCard("Driver", details.driver, "Conductor", details.conductor.isNotEmpty ? details.conductor : "N/A"),
                  // _buildDetailCard("Conductor", details.conductor.isNotEmpty ? details.conductor : "N/A"),
                  _buildGroupedDetailCard("Out Shedding Time", details.outSheddingTime, "In Shedding Time", details.inSheddingTime),
                  _buildGroupedDetailCard("Trip Mode", details.type, "Schedule Code", details.scheduleCode),
                  // _buildGroupedDetailCard("Trip Mode", details.type, "Last KM Reading", details.type == "OUT" && details.inKm != null
                  //     ? details.inKm
                  //     : details.outKm),

                  _buildGroupedDetailCard( "Last KM Reading", details.type.toUpperCase() == "OUT"
                      ? (details.actInSheddingKm ?? "N/A")
                      : (details.actOutSheddingKm ?? "N/A"),"Last Battery Temperature °C", details.type.toUpperCase() == "OUT"
                      ? (details.InTemp ?? "N/A")
                      : (details.OutTemp ?? "N/A"),),

                  _buildGroupedDetailCard( "Last SOC%", details.type.toUpperCase() == "OUT"
                      ? (details.actInSheddingSoc ?? "N/A")
                      : (details.actOutSheddingSoc ?? "N/A"),"Operation Date",widget.operationDate),

                  SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPersonCard(context, "Driver", details.DriverPhoto),
                      _buildPersonCard(context, "Conductor", details.ConductorPhoto),
                    ],
                  ),


                  SizedBox(height: SizeConfig.adaptiveHeight(16.0)),

                  // Activity Status Title
                  Text(
                    "Activity Status",
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(20.0),
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(8.0)),

                  // Gate In / Gate Out Buttons
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
                    ),
                    child: Padding(
                      padding: SizeConfig.adaptivePadding(10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                // Handle Gate In action
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isOutType ? Colors.white : Color(0xFF00559D),
                                foregroundColor: isOutType ? Color(0xFF00559D) : Colors.white,
                                // backgroundColor: isOutType ? Color(0xFF00559D) : Colors.white,
                                // foregroundColor: isOutType ? Colors.white : Color(0xFF00559D),
                                padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(14.0)),
                                side: BorderSide(color: Color(0xFF00559D)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                                ),
                              ),
                              child: Text("Gate In"),
                            ),
                          ),
                          SizedBox(width: SizeConfig.adaptiveWidth(12.0)),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                // Handle Gate Out action
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isOutType ? Color(0xFF00559D) : Colors.white,
                                foregroundColor: isOutType ? Colors.white : Color(0xFF00559D),

                                // backgroundColor: isOutType ? Colors.white : Color(0xFF00559D),
                                // foregroundColor: isOutType ? Color(0xFF00559D) : Colors.white,
                                padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(14.0)),
                                side: BorderSide(color: Color(0xFF00559D)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                                ),
                              ),
                              child: Text("Gate Out"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),


                  SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
                  _buildTitleWithStar("Bus Odometer"),
                  _buildInputCard(_odometerController, "Enter bus odometer reading", errorText: _odometerError,isNumeric: true),
                  _buildTitleWithStar("Bus SOC %"),
                  _buildInputCard(_socController, "Enter bus SOC percentage", errorText: _socError, isNumeric: true),

                  _buildTitleWithStar("Battery Temperature °C"),
                  _buildInputCard(_batteryTemperatureController, "Enter Battery Temperature °C", errorText: _batteryTemperatureError, isNumeric: true),

                  _buildTitle("Remarks"),
                  _buildInputCard(_remarksController, "Enter remarks (optional)"),

                  if (_isLateOut(details)) ...[
                    _buildTitleWithStar("Late OutShed Reason"),
                    DropdownButtonFormField<String>(
                      value: selectedReasonId,
                      decoration: InputDecoration(
                        hintText: "Select reason",
                        errorText: _lateOutError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      items: (details.lateOutReasons ?? []).map((reason) {
                        return DropdownMenuItem<String>(
                          value: reason.reason,
                          child: Text(reason.reason),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedReasonId = value;
                          _lateOutError = null;
                        });
                      },
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
                  ],


                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        child: Padding(
          padding: SizeConfig.adaptivePadding(4.0),
          child: ElevatedButton(
            onPressed: _submitData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF00559D),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(12.0)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0))),
            ),
            child: Text("Submit", style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0), fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
  // Widget _buildDetailCard(String label, String value) {
  //   return Card(
  //     elevation: 3,
  //     margin: EdgeInsets.symmetric(vertical: 6),
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     child: Padding(
  //       padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(
  //             label,
  //             style: TextStyle(
  //               fontSize: 16,
  //               fontWeight: FontWeight.bold,
  //               color: Colors.blueGrey,
  //             ),
  //           ),
  //           Text(
  //             value,
  //             style: TextStyle(
  //               fontSize: 16,
  //               fontWeight: FontWeight.w600,
  //               color: Colors.black87,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  // Title with * indicator for mandatory fields

  Widget _buildDetailCard(String label, String value) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(12.0), horizontal: SizeConfig.adaptiveWidth(16.0)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(16.0),
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(16.0),
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupedDetailCard(String label1, String value1, String label2, String value2) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(12.0), horizontal: SizeConfig.adaptiveWidth(16.0)),
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label1,
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(16.0),
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(4.0)),
                  Text(
                    value1,
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(16.0),
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label2,
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(16.0),
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(4.0)),
                  Text(
                    value2,
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(16.0),
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildTitleWithStar(String title) {
    return Padding(
      padding: EdgeInsets.only(top: SizeConfig.adaptiveHeight(10.0), bottom: SizeConfig.adaptiveHeight(4.0)),
      child: RichText(
        text: TextSpan(
          text: title,
          style: TextStyle(
            fontSize: SizeConfig.adaptiveFontSize(16.0),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          children: [
            TextSpan(
              text: " *",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(top: SizeConfig.adaptiveHeight(10.0), bottom: SizeConfig.adaptiveHeight(4.0)),
      child: Text(
        title,
        style: TextStyle(
          fontSize: SizeConfig.adaptiveFontSize(16.0),
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
  // Card for input fields with hint text
  // Widget _buildInputCard(TextEditingController controller, String hintText, {bool isRequired = false}) {
  //   return Card(
  //     elevation: 3,
  //     margin: EdgeInsets.symmetric(vertical: 6),
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     child: Padding(
  //       padding: EdgeInsets.all(12.0),
  //       child: TextField(
  //         controller: controller,
  //         keyboardType: TextInputType.text,
  //         decoration: InputDecoration(
  //           border: InputBorder.none,
  //           filled: true,
  //           fillColor: Colors.grey.shade100,
  //           hintText: hintText,
  //           contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
  //         ),
  //       ),
  //     ),
  //   );
  //
  // }
  // Title without mandatory indicator

  // Widget _buildInputCard(TextEditingController controller, String hintText, {String? errorText, bool isNumeric = false}) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Card(
  //         elevation: 3,
  //         margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
  //         ),
  //         child: Padding(
  //           padding: SizeConfig.adaptivePadding(12.0),
  //           child: TextField(
  //             controller: controller,
  //             keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
  //             inputFormatters: isNumeric ? [FilteringTextInputFormatter.digitsOnly] : [],
  //             decoration: InputDecoration(
  //               border: InputBorder.none,
  //               filled: true,
  //               fillColor: Colors.grey.shade100,
  //               hintText: hintText,
  //               contentPadding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(10.0), horizontal: SizeConfig.adaptiveWidth(12.0)),
  //             ),
  //           ),
  //         ),
  //       ),
  //       if (errorText != null)
  //         Padding(
  //           padding: EdgeInsets.only(left: SizeConfig.adaptiveWidth(12.0), top: SizeConfig.adaptiveHeight(4.0)),
  //           child: Text(
  //             errorText,
  //             style: TextStyle(color: Colors.red, fontSize: SizeConfig.adaptiveFontSize(14.0)),
  //           ),
  //         ),
  //     ],
  //   );
  // }

  Widget _buildInputCard(TextEditingController controller, String hintText,
      {String? errorText, bool isNumeric = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 3,
          margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
          ),
          child: Padding(
            padding: SizeConfig.adaptivePadding(12.0),
            child: TextField(
              controller: controller,
              keyboardType: isNumeric
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : TextInputType.text,
              inputFormatters: isNumeric
                  ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))]
                  : [],
              decoration: InputDecoration(
                border: InputBorder.none,
                filled: true,
                fillColor: Colors.grey.shade100,
                hintText: hintText,
                contentPadding: EdgeInsets.symmetric(
                  vertical: SizeConfig.adaptiveHeight(10.0),
                  horizontal: SizeConfig.adaptiveWidth(12.0),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: EdgeInsets.only(
              left: SizeConfig.adaptiveWidth(12.0),
              top: SizeConfig.adaptiveHeight(4.0),
            ),
            child: Text(
              errorText,
              style: TextStyle(
                color: Colors.red,
                fontSize: SizeConfig.adaptiveFontSize(14.0),
              ),
            ),
          ),
      ],
    );
  }




  // Widget _buildPersonCard(BuildContext context, String role, String? imageUrl) {
  //   final defaultAsset = 'assets/images/avatar_pic.png';
  //
  //   return GestureDetector(
  //     onTap: () {
  //       _showFullImageDialog(context, imageUrl ?? '', role);
  //     },
  //     child: Column(
  //       children: [
  //         Container(
  //           width: SizeConfig.adaptiveWidth(90),
  //           height: SizeConfig.adaptiveHeight(90),
  //           decoration: BoxDecoration(
  //             shape: BoxShape.circle,
  //             border: Border.all(color: Colors.grey.shade400, width: 2),
  //           ),
  //           child: ClipOval(
  //             child: (imageUrl != null && imageUrl.isNotEmpty)
  //                 ? CachedNetworkImage(
  //               imageUrl: imageUrl,
  //               fit: BoxFit.cover,
  //               placeholder: (context, url) =>
  //                   Center(child: CircularProgressIndicator(strokeWidth: 2)),
  //               errorWidget: (context, url, error) =>
  //                   Image.asset(defaultAsset, fit: BoxFit.cover),
  //             )
  //                 : Image.asset(defaultAsset, fit: BoxFit.cover),
  //           ),
  //         ),
  //         SizedBox(height: 6),
  //         Text(
  //           role,
  //           style: TextStyle(
  //             fontWeight: FontWeight.bold,
  //             fontSize: SizeConfig.adaptiveFontSize(14),
  //             color: Colors.black87,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildPersonCard(BuildContext context, String role, String? imageUrl) {
    final defaultAsset = 'assets/images/avatar_pic.png';

    return GestureDetector(
      onTap: () {
        if (imageUrl != null && imageUrl.isNotEmpty) {
          _showFullImageDialog(context, imageUrl, role);
        }
      },
      child: Column(
        children: [
          Container(
            width: SizeConfig.adaptiveWidth(90),
            height: SizeConfig.adaptiveHeight(90),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade400, width: 2),
            ),
            child: ClipOval(
              child: (imageUrl != null && imageUrl.isNotEmpty)
                  ? CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                errorWidget: (context, url, error) =>
                    _buildImageNotAvailable(defaultAsset),
              )
                  : _buildImageNotAvailable(defaultAsset),
            ),
          ),
          SizedBox(height: 6),
          Text(
            role,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: SizeConfig.adaptiveFontSize(14),
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageNotAvailable(String assetPath) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(assetPath, fit: BoxFit.cover),
        Container(
          color: Colors.black.withOpacity(0.4),
          alignment: Alignment.center,
          child: Text(
            'Image\nNot Available',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  void _showFullImageDialog(BuildContext context, String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: imageUrl ?? '',
                  fit: BoxFit.contain,
                  placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 80, color: Colors.white70),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }




}
