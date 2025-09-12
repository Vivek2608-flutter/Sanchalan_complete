// import 'package:flutter/material.dart';
// import '../../models/Dashboard/GateActivityModel.dart';
// import '../../services/api_service.dart';
//
// class GateActivityViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//   List<GateActivityModel> gateActivities = [];
//   bool isLoading = false;
//   String errorMessage = '';
//
//   // Method to fetch gate activities by bus number
//   Future<void> fetchGateActivities(String busNumber) async {
//     isLoading = true;
//     errorMessage = '';  // Reset error message on each request
//     notifyListeners();
//
//     try {
//       // Clear previous activities when starting a new search
//       gateActivities.clear();
//
//       // Fetch data from API
//       List<GateActivityModel> activities = await _apiService.fetchItems(
//         'gate-activities?busNumber=$busNumber',
//             (json) => GateActivityModel.fromJson(json),
//       );
//
//       // Update the gate activities list with the new data
//       gateActivities.addAll(activities);
//     } catch (e) {
//       errorMessage = 'Failed to load data. Please try again later.';
//       print('Error: $e');
//     }
//
//     // Update loading state and notify listeners
//     isLoading = false;
//     notifyListeners();
//   }
//
//   // Optional: Method to clear the activities list manually (e.g., for a reset button)
//   void clearActivities() {
//     gateActivities.clear();
//     notifyListeners();
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../models/Dashboard/Operations_Model/Gate_ActivityModel/GateActivityModel.dart';
import '../../../../services/api_service.dart';


class GateActivityViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  GateActivityModel? _vehicleData;
  bool _isLoading = false;

  GateActivityModel? get vehicleData => _vehicleData;
  bool get isLoading => _isLoading;

  // Fetch vehicle data
  // Future<void> fetchVehicleData({String? date}) async {
  //   _isLoading = true;
  //   notifyListeners();
  //
  //   try {
  //     final response = await _apiService.fetchItems(
  //       'vehicle_old.php',
  //           (data) => GateActivityModel.fromJson(data),
  //       includeTokenInQuery: true,
  //     );
  //     _vehicleData = GateActivityModel.fromJson(response);
  //   } catch (e) {
  //     print("Error fetching vehicle data: $e");
  //   }
  //
  //   _isLoading = false;
  //   notifyListeners();
  // }

  // Future<void> fetchVehicleData({String? date}) async {
  //   _isLoading = true;
  //   notifyListeners();
  //
  //   try {
  //     final queryParams = <String, String>{};
  //     if (date != null && date.isNotEmpty) {
  //       queryParams['operation_date'] = date; // Add date to query
  //     }
  //
  //     final response = await _apiService.fetchItems(
  //       'vehicle.php',
  //           (data) => GateActivityModel.fromJson(data),
  //       includeTokenInQuery: true,
  //       queryParams: queryParams, // Pass date param
  //     );
  //
  //     _vehicleData = GateActivityModel.fromJson(response);
  //   } catch (e) {
  //     print("Error fetching vehicle data: $e");
  //   }
  //
  //   _isLoading = false;
  //   notifyListeners();
  // }


  Future<void> fetchVehicleData({String? date}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final queryParams = <String, String>{};
      if (date != null && date.isNotEmpty) {
        queryParams['operation_date'] = date;
      }

      final response = await _apiService.fetchItems(
        'vehicle.php',
            (data) => data, // raw JSON
        includeTokenInQuery: true,
        queryParams: queryParams,
        // allowErrorResponse: true, // ← this part must be supported by your API service
      );

      if (response['status'] == 'success' && response['vehicles'] != null) {
        _vehicleData = GateActivityModel.fromJson(response);
      } else {
        _vehicleData = GateActivityModel(
          status: response['status'] ?? 'error',
          message: response['message'] ?? 'No Allotted or Out Sheded buses found for today.',
          vehicles: [],
        );
      }
    } catch (e) {
      try {
        // Try parsing response from exception (if it's JSON)
        final errorData = jsonDecode(e.toString().split(': ').last);
        _vehicleData = GateActivityModel(
          status: errorData['status'] ?? 'error',
          message: errorData['message'] ?? 'Something went wrong.',
          vehicles: [],
        );
      } catch (_) {
        _vehicleData = GateActivityModel(
          status: 'error',
          message: 'An unexpected error occurred',
          vehicles: [],
        );
      }
    }

    _isLoading = false;
    notifyListeners();
  }


}
