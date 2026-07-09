
import 'dart:convert';

import 'package:dio/dio.dart' as http;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../Utils/api_error_utils.dart';
import '../../../../models/Dashboard/Operations_Model/Vehicle_Availability_Model/SpareModel.dart';
import '../../../../services/api_service.dart';

class SpareViewModel extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;

  VehicleData? spareData;
  VehicleData? outsheddedData;
  VehicleData? fleetData;

  String? operationDate;
  List<Map<String, dynamic>> spareDetails = [];
  List<Map<String, dynamic>> spareReason = [];

  Future<void> initialize({required String date}) async {
    operationDate = date;
    await fetchAllVehicleData();
  }

  Future<void> fetchAllVehicleData() async {
    if (isLoading || operationDate == null) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        fetchVehicleData("spare"),
        fetchVehicleData("outshedded"),
        fetchVehicleData("fleetcount"),
      ]);
    } catch (e) {
      // errorMessage = 'Failed to fetch data: $e';
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchVehicleData(String type) async {
    if (operationDate == null) return;

    final queryParams = {
      "type": type,
      "operation_date": operationDate!,
    };

    print("Fetching $type data with params: $queryParams");

    try {
      final response = await ApiService().getRequest(
        "spare_vehicle.php",
        queryParams: queryParams,
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );

      print("Response for $type: $response");

      if (response is! Map<String, dynamic> || response["status"] != "success") {
        _clearVehicleDataByType(type);
        return;
      }

      final vehicleData = VehicleData.fromApiResponse(response, type);

      switch (type) {
        case "spare":
          spareData = vehicleData;
          break;
        case "outshedded":
          outsheddedData = vehicleData;
          break;
        case "fleetcount":
          fleetData = vehicleData;
          break;
      }
    } catch (e, stackTrace) {
      print("Error fetching $type: $e\n$stackTrace");

      _clearVehicleDataByType(type);
      // Set user-friendly error message
      final message = e is DioException
          ? ApiErrorUtils.handleDioError(e)
          : e.toString().replaceFirst('Exception: ', '');
      errorMessage = "Failed to fetch $type data: $message";

    }

    notifyListeners();
  }



  Future<void> fetchSpareDetails(String date) async {
    isLoading = false;
    //isLoading = true;
    notifyListeners();

    final queryParams = {
      "type": "sparedetails",
      "operation_date": date,
    };

    try {
      final response = await ApiService().getRequest(
        "spare_vehicle.php", // assuming same PHP file
        queryParams: queryParams,
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );

      print("Response for sparedetails: $response");
      print(" spareDetails count....: ${spareDetails.length}");
      print(" spareDetails data.....: $spareDetails");
      
      if (response is Map<String, dynamic> && response['status'] == 'success') {
        if (response['message'] is List) {
          spareDetails = List<Map<String, dynamic>>.from(response['message']);
          errorMessage = null;
        } else if (response['message'] is String) {
          // Handles the case: "No spare details available for today"
          spareDetails = [];
          errorMessage = response['message']; // show message in UI
        }
      } else {
        spareDetails = [];
        errorMessage = 'Failed to fetch spare details.';
      }
    } catch (e, stackTrace) {
      print("Error fetching spare details: $e\n$stackTrace");
      spareDetails = [];
      // errorMessage = 'An error occurred: $e';
      final message = e is DioException
          ? ApiErrorUtils.handleDioError(e)
          : e.toString().replaceFirst('Exception: ', '');
      errorMessage = "Failed to fetch spare details: $message";

    }

    isLoading = false;
    notifyListeners();
  }



  Future<void> fetchSpareReasons() async {
    isLoading = true;
    notifyListeners();

    final queryParams = {
      "type": "reason",
    };

    try {
      final response = await ApiService().getRequest(
        "spare_vehicle.php",
        queryParams: queryParams,
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );

      print("Response for SpareReasons: $response");

      if (response is Map<String, dynamic> && response['status'] == 'success') {
        if (response['message'] is List) {
          // ✅ Assign to spareReason, not spareDetails
          spareReason = List<Map<String, dynamic>>.from(response['message']);
          errorMessage = null;
        } else if (response['message'] is String) {
          // Handles the case: "No active reasons found"
          spareReason = [];
          errorMessage = response['message'];
        }
      } else {
        spareReason = [];
        errorMessage = 'Failed to fetch spare Reasons.';
      }
    } catch (e, stackTrace) {
      print("Error fetching spare Reasons: $e\n$stackTrace");
      spareReason = [];
      // errorMessage = 'An error occurred: $e';
      final message = e is DioException
          ? ApiErrorUtils.handleDioError(e)
          : e.toString().replaceFirst('Exception: ', '');
      errorMessage = "Failed to fetch spare reasons: $message";
    }

    isLoading = false;
    notifyListeners();
  }



  void _clearVehicleDataByType(String type) {
    switch (type) {
      case "spare":
        spareData = null;
        break;
      case "outshedded":
        outsheddedData = null;
        break;
      case "fleetcount":
        fleetData = null;
        break;
    }
  }

  // Getters for safely accessing parsed values
  Map<String, ShiftData> get spareByShift => spareData?.spareByShift ?? {};
  Map<String, ShiftData> get outsheddedByShift => outsheddedData?.outsheddedByShift ?? {};
  Map<String, ShiftData> get insheddedByShift => outsheddedData?.insheddedByShift ?? {};
  int get totalFleetCount => fleetData?.fleetCount ?? 0;
  int get totalSpareCount => spareData?.totalCount ?? 0;







  Future<void> submitSpareVehicles({
    required String action, // 'add', 'edit', 'delete'
    required List<Map<String, dynamic>> vehicles,
    List<int>? ids,
    required String date,
    Function(dynamic data)? onSuccess,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      Map<String, dynamic> requestBody = {
        "type": action,
      };

      if (action == 'delete') {
        // Use provided ids for deletion
        if (ids == null || ids.isEmpty) {
          throw Exception("No IDs provided for deletion.");
        }
        requestBody["ids"] = ids;
      } else {
        List<Map<String, dynamic>> validVehicles;

        if (action == 'edit') {
          // ✅ Normalize keys from UI
          final normalizedVehicles = vehicles.map((v) =>
          {
            "id": v["id"],
            "vehicle": v["vehicle"] ?? v["vehicleNo"],
            "shift": v["shift"],
            "status": v["status"] ?? v["reason"],
            "date": date,
          }).toList();

          print("Normalized vehicles for edit: $normalizedVehicles");

          validVehicles = normalizedVehicles
              .where((v) =>
          v["id"] != null &&
              v["vehicle"] != null &&
              v["status"] != null &&
              v["shift"] != null)
              .toList();
        }

        else {
          // 'add'
          validVehicles = vehicles
              .where((v) =>
          v["vehicleNo"] != null &&
              v["reason"] != null &&
              v["shift"] != null)
              .map((v) => {
            "vehicle": v["vehicleNo"],
            "shift": v["shift"],
            "status": v["reason"],
            "date": date,
          })
              .toList();
        }

        if (validVehicles.isEmpty) {
          throw Exception("No valid entries to $action.");
        }

        requestBody["vehicles"] = validVehicles;
      }

      final rawResponse = await ApiService().postRequest(
        "spare_vehicle.php",
        body: requestBody,
        includeTokenInBody: true,
        onSuccess: (data) => data,
      );

      late Map<String, dynamic> responseData;

      if (rawResponse is http.Response) {
        print('Status Code: ${rawResponse.statusCode}');
        print('Raw Body: ${rawResponse.data}');
        responseData = jsonDecode(rawResponse.data);
      } else if (rawResponse is Map<String, dynamic>) {
        responseData = rawResponse;
      } else {
        throw Exception("Unexpected response format.");
      }

      print('Response Data: $responseData');

      if (responseData["status"] != "success") {
        throw Exception(responseData["message"] ?? "Failed to $action data.");
      }

      if (onSuccess != null) {
        onSuccess(responseData);
      }

      if (operationDate != null) {
        await fetchSpareDetails(operationDate!);
      }
    } catch (e, stackTrace) {
      print("Error during $action: $e\n$stackTrace");
      // throw Exception("Failed to $action: $e");
      final message = e is DioException
          ? ApiErrorUtils.handleDioError(e)
          : e.toString().replaceFirst('Exception: ', '');
      errorMessage = "Failed to $action vehicles: $message";

      notifyListeners();

      // Optionally rethrow if you want upstream handling
      throw Exception(errorMessage);
    }

    isLoading = false;
    notifyListeners();
  }



}
