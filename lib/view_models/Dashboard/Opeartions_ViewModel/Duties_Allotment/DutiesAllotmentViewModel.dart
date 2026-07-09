import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../Utils/constants.dart';
import '../../../../Utils/globalsnackbar.dart';
import '../../../../models/Dashboard/Operations_Model/Duties_Allotment_Model/DutiesAllotmentModel.dart';
import '../../../../services/api_service.dart';

class DutiesAllotmentViewModel extends ChangeNotifier {
  bool isLoading = false;
  List<DutyModel> dutyList = [];
  List<VehicleModel> busList = [];
  List<DriverModel> driverList = [];
  List<ConductorModel> conductorList = [];
  List<EtmModel> etmList = [];
  List<MarshalModel> marshalList = [];



  // Future<void> fetchData(String type,{String? operationDate}) async {
  //   if (isLoading) return;
  //   isLoading = true;
  //   notifyListeners();
  //
  //   print("Fetching data for type: $type...");
  //
  //   //final String operationDate = DateTime.now().toIso8601String().split('T').first;
  //
  //   try {
  //     final response = await ApiService().getRequest(
  //       "allotment.php",
  //       queryParams: {
  //         "type": type,
  //         if (operationDate != null) "operation_date": operationDate,
  //       },
  //       includeTokenInQuery: true,
  //       onSuccess: (data) => data,
  //     );
  //     print("OPERATION DATE being passed: $operationDate");
  //
  //     print("Response for type $type: $response");
  //
  //     if (response is Map<String, dynamic> && response["status"] == "success") {
  //       if (type == "duty") {
  //         dutyList = response.entries
  //             .where((entry) => int.tryParse(entry.key) != null)
  //             .map((entry) => DutyModel.fromJson(entry.value))
  //             .toList();
  //       } else if (type == "bdc") {
  //         busList = (response['buses'] as List)
  //             .map((e) => VehicleModel.fromJson(e))
  //             .toList();
  //         driverList = (response['drivers'] as List)
  //             .map((e) => DriverModel.fromJson(e))
  //             .toList();
  //         conductorList = (response['conductors'] as List)
  //             .map((e) => ConductorModel.fromJson(e))
  //             .toList();
  //       } else if (type == "etm-marshal") {
  //         etmList = (response['etms'] as List)
  //             .map((e) => EtmModel.fromJson(e))
  //             .toList();
  //         marshalList = (response['marshals'] as List)
  //             .map((e) => MarshalModel.fromJson(e))
  //             .toList();
  //       }else {
  //         print("Unknown type: $type");
  //       }
  //     } else {
  //       _clearLists(type);
  //     }
  //   } catch (e) {
  //     print("Error fetching data for type $type: $e");
  //     _clearLists(type);
  //   }
  //
  //   isLoading = false;
  //   notifyListeners();
  // }

  final Map<String, bool> _typeLoadingMap = {};
  bool get isAnyLoading => _typeLoadingMap.containsValue(true);
  bool _isTypeLoading(String type) => _typeLoadingMap[type] ?? false;

  Future<void> fetchData(String type, {String? operationDate}) async {
    if (_isTypeLoading(type)) return;

    _typeLoadingMap[type] = true;
    notifyListeners();

    print("🔄 Fetching data for type: $type...");
    print("📅 Operation Date: $operationDate");

    try {
      final response = await ApiService().getRequest(
        "allotment.php",
        queryParams: {
          "type": type,
          if (operationDate != null) "operation_date": operationDate,
        },
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );

      print("✅ Response for type $type: $response");

      if (response is Map<String, dynamic> && response["status"] == "success") {
        switch (type) {
          case "duty":
            dutyList = response.entries
                .where((entry) => int.tryParse(entry.key) != null)
                .map((entry) => DutyModel.fromJson(entry.value))
                .toList();
            print("✅ Fetched duties: ${dutyList.length}");
            break;

          case "bdc":
            busList = (response['buses'] as List)
                .map((e) => VehicleModel.fromJson(e))
                .toList();
            driverList = (response['drivers'] as List)
                .map((e) => DriverModel.fromJson(e))
                .toList();
            conductorList = (response['conductors'] as List)
                .map((e) => ConductorModel.fromJson(e))
                .toList();
            print("✅ Fetched BDC - Buses: ${busList.length}, Drivers: ${driverList.length}, Conductors: ${conductorList.length}");
            break;

          case "etm-marshal":
            etmList = (response['etms'] as List)
                .map((e) => EtmModel.fromJson(e))
                .toList();
            marshalList = (response['marshals'] as List)
                .map((e) => MarshalModel.fromJson(e))
                .toList();
            print("✅ Fetched ETMs: ${etmList.length}, Marshals: ${marshalList.length}");
            break;

          default:
            print("⚠️ Unknown fetch type: $type");
            break;
        }
      } else {
        print("❌ Fetch failed for $type: ${response["message"] ?? "Unknown error"}");
        _clearLists(type);
      }
    } catch (e) {
      print("❌ Error fetching data for type $type: $e");
      _clearLists(type);
    }

    _typeLoadingMap[type] = false;
    notifyListeners();
  }

  // Clear lists based on type
  void _clearLists(String type) {
    switch (type) {
      case "duty":
        dutyList.clear();
        break;
      case "bdc":
        busList.clear();
        driverList.clear();
        conductorList.clear();
        break;
      case "etm-marshal":
        etmList.clear();
        marshalList.clear();
        break;
    }
  }



  // void _clearLists(String type) {
  //   if (type == "duty") {
  //     dutyList = [];
  //   } else if (type == "bdc") {
  //     busList = [];
  //     driverList = [];
  //     conductorList = [];
  //   }
  // }



///=============================DutiesAllotment details Api======================
  Future<void> submitDutiesAllotment({
    required String dutyId,dutyName,
    String? bus,
    String? driver,
    String? conductor,
    required BuildContext context,}) async {
    if (isLoading) return;


    print('$bus, $driver, $conductor');
    //  Validate inputs first
    if (bus == null || bus.isEmpty || driver == null || driver.isEmpty || conductor == null || conductor.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select bus, driver, and conductor.")),
      );
      return ; // 🔴 Prevent submission if anything is missing
    }

    isLoading = true;
    notifyListeners();

    final Map<String, dynamic> requestBody = {
      "duty_id": dutyId,
      'type' : 'allot_duty',
      "bus": bus,
      "driver": driver,
      "conductor": conductor,
    };
    print(dutyId);
    //print(dutyName);
    print(bus);
    print(driver);
    print(conductor);
    try {
      final apiService = ApiService();
      final response = await apiService.postRequest<Map<String, dynamic>>(
        "allot_duty.php",
        body: requestBody,
        onSuccess: (responseData) => responseData,
        includeTokenInBody: true, // Ensure token is included in the body
      );

      print("Request Body: $requestBody");
      print("Response: $response");

      if (response is Map<String, dynamic> && response["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Allotment successful: ${response['message']}")),
        );

        // Optional: slight delay so snackbar is visible
        await Future.delayed(const Duration(milliseconds: 500));
        // Then pop back to the previous screen
        Navigator.of(context).pop(true); // This takes user back to Allotment screen

      } else if(response is Map<String, dynamic> && response["status"] == "error") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to allot duty: ${response['message'] ?? 'Unknown error'}")),
        );
        Navigator.of(context).pop(false);
      }
    } catch (e) {
      print("Error submitting allotment: $e");

      try {
        // Extract JSON part of the error message safely
        final jsonStart = e.toString().indexOf('{');
        final jsonString = e.toString().substring(jsonStart);
        final errorMessage = jsonDecode(jsonString)['message'];

        // Show the error message directly
        Future.delayed(Duration(seconds: 3), () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        });
      } catch (error) {
        print("JSON parsing error: $error");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("An unexpected error occurred.")),
        );
      }

    }
    isLoading = false;
    notifyListeners();
  }


  ///==========================Dutiesallotment duty.php url API ENDPOINT=========================
  Future<void> submitHeldupDuties({
    required String dutyId,
    required String remarks,
    required String reason,
    required BuildContext context,

  }) async {
    if (isLoading) return;
    isLoading = true;
    notifyListeners();

    final Map<String, dynamic> requestBody = {
      'duty_id': dutyId,
      'type' : 'heldup',
      'held_up_remark': remarks,
      'remarks': reason,

    };

    print(dutyId);
    print(reason);
    print(remarks);

    try {
      final apiService = ApiService();
      final response = await apiService.postRequest<Map<String, dynamic>>(
        "allot_duty.php",
        body: requestBody,
        onSuccess: (responseData) => responseData,
        includeTokenInBody: true, // Ensure token is included in the body
      );

      print("Request Body: $requestBody");
      print("Response: $response");

      if (response is Map<String, dynamic> && response["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Duty HeldUp successful: ${response['message']}")),
        );
        // Optional: slight delay so snackbar is visible
        await Future.delayed(const Duration(milliseconds: 500));
        // Then pop back to the previous screen
        Navigator.of(context).pop(true); // This takes user back to Allotment screen

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to HeldUp duty: ${response['message'] ?? 'Unknown error'}")),
        );
        Navigator.of(context).pop(false);
      }
    } catch (e) {
      print("Error submitting Heldup: $e");

      try {
        // Extract JSON part of the error message safely
        final jsonStart = e.toString().indexOf('{');
        final jsonString = e.toString().substring(jsonStart);
        final errorMessage = jsonDecode(jsonString)['message'];

        // Show the error message directly
        Future.delayed(Duration(seconds: 3), () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        });
      } catch (error) {
        print("JSON parsing error: $error");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("An unexpected error occurred.")),
        );
      }

    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> submitResetDuties({
    required String dutyId,
    required BuildContext context,
  }) async {
    if (isLoading) return;
    isLoading = true;
    notifyListeners();

    final Map<String, dynamic> requestBody = {
      'duty_id': dutyId,
      'type': 'reset',
    };

    print("Reset Request Body: $requestBody");

    try {
      final apiService = ApiService();
      final response = await apiService.postRequest<Map<String, dynamic>>(
        "allot_duty.php",
        body: requestBody,
        onSuccess: (responseData) => responseData,
        includeTokenInBody: true,
      );

      print("Response: $response");

      if (response is Map<String, dynamic> && response["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Duty reset successful: ${response['message']}")),
        );

        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.of(context).pop(true);

        // ✅ Refresh the data
        await fetchData("duty", operationDate: DateTime.now().toIso8601String().split('T')[0]);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to reset duty: ${response['message'] ?? 'Unknown error'}")),
        );
        Navigator.of(context).pop(false);
      }
    } catch (e) {
      print("Error resetting duty: $e");

      try {
        final jsonStart = e.toString().indexOf('{');
        final jsonString = e.toString().substring(jsonStart);
        final errorMessage = jsonDecode(jsonString)['message'];

        Future.delayed(Duration(seconds: 3), () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        });
      } catch (error) {
        print("JSON parsing error: $error");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("An unexpected error occurred.")),
        );
      }
    }

    isLoading = false;
    notifyListeners();
  }


  Future<bool> submitWaybill({
    required BuildContext context,
    required String dutyId,
    required String etmSerial,
  }) async {
    try {
      final queryParams = {
        'id': dutyId,
        'etm': etmSerial,
      };

      final response = await ApiService().fetchFromExternal<Map<String, dynamic>>(
        baseUrl: AppConstants.waybillBaseUrl,
        endpoint: 'duty.php',
        queryParams: queryParams,
        usePost: true,
        onSuccess: (data) => data,
      );

      final List<dynamic> dataList = response['data'] ?? [];
      if (dataList.isNotEmpty) {
        final item = dataList.first;
        final String waybillNo = item['waybill_no'] ?? '';
        final String message = item['message'] ?? '';
        final String status = item['status'] ?? '';

        showCustomSnackBar(
          context,
          "Waybill: $waybillNo\nStatus: $status\nMsg: $message",
          isError: message.toLowerCase().contains("already exist"),
        );

        notifyListeners(); // <-- Notify UI of any changes
        return !message.toLowerCase().contains("already exist");
      } else {
        showCustomSnackBar(context, "No data received.", isError: true);
      }
    } catch (e) {
      print("Waybill Error: $e");
      showCustomSnackBar(context, "Failed to upload waybill.", isError: true);
    }

    notifyListeners(); // <-- Ensure listeners are notified even on failure
    return false;
  }

}
