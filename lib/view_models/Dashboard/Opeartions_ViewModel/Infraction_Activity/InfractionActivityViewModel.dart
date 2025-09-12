// import 'package:flutter/material.dart';
// import '../../../../models/Dashboard/Operations_Model/InfractionModel/InfractionActivityModel.dart';
// import '../../../../services/api_service.dart';
//
// class InfractionActivityViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//   List<Vehicle> _vehicles = [];
//   bool _isLoading = false;
//
//   List<Vehicle> get vehicles => _vehicles;
//   bool get isLoading => _isLoading;
//
//   // // Fetch vehicle data
//   // Future<void> fetchInfractionData() async {
//   //   _isLoading = true;
//   //   notifyListeners();
//   //
//   //   try {
//   //     final response = await _apiService.getRequest(
//   //       'list.php', // Explicitly including type=vehicle
//   //       queryParams: {"type": "vehicle"},
//   //       includeTokenInQuery: true,
//   //       onSuccess: (data) => data,
//   //     );
//   //
//   //     print(response);
//   //
//   //     if (response is Map<String, dynamic> && response["status"] == "success") {
//   //       _vehicles = response.entries
//   //           .where((entry) => int.tryParse(entry.key) != null)
//   //           .map((entry) => Vehicle.fromJson(entry.value))
//   //           .toList();
//   //     }
//   //   } catch (e) {
//   //     print("Error fetching vehicle data: $e");
//   //   }
//   //
//   //   _isLoading = false;
//   //   notifyListeners();
//   // }
//
// // Fetch vehicle data with optional date filter
//   Future<void> fetchInfractionData({String? date}) async {
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       // Add date to queryParams if provided
//       final queryParams = {
//         "type": "vehicle",
//         if (date != null) "date": date, // Add date filter dynamically
//       };
//
//       final response = await _apiService.getRequest(
//         'list.php',
//         queryParams: queryParams,
//         includeTokenInQuery: true,
//         onSuccess: (data) => data,
//       );
//
//       print(response);
//
//       if (response is Map<String, dynamic> && response["status"] == "success") {
//         _vehicles = response.entries
//             .where((entry) => int.tryParse(entry.key) != null) // Filter numeric keys (0, 1, 2...)
//             .map((entry) => Vehicle.fromJson(entry.value))
//             .toList();
//       } else {
//         _vehicles = [];
//       }
//     } catch (e) {
//       print("Error fetching vehicle data: $e");
//       _vehicles = [];
//     }
//
//     _isLoading = false;
//     notifyListeners();
//   }
//
// }

import 'package:flutter/material.dart';
import '../../../../models/Dashboard/Operations_Model/InfractionModel/InfractionActivityModel.dart';
import '../../../../services/api_service.dart';

class InfractionActivityViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Vehicle> _vehicles = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Vehicle> get vehicles => _vehicles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Fetch vehicle data with optional date filter
  Future<void> fetchInfractionData({String? date}) async {
    _isLoading = true;
    _errorMessage = null; // Reset error message
    notifyListeners();

    try {
      final queryParams = {
        "type": "infraction_vehicle",
        if (date != null) "operation_date": date,
      };

      final response = await _apiService.getRequest(
        'list.php',
        queryParams: queryParams,
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );

      print(response);
      if (response is Map<String, dynamic> && response["status"] == "success") {
        _vehicles = response.entries
            .where((entry) => int.tryParse(entry.key) != null) // Ensure numeric keys
            .map((entry) => Vehicle.fromJson(entry.value))
            .toList();
      } else {
        _vehicles = [];
        _errorMessage = response["message"] ?? "Failed to fetch data";
      }
    } catch (e) {
      _vehicles = [];
      _errorMessage = "Error fetching vehicle data: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<List<dynamic>?> onViewClicked(String vehicle) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getRequest(
        "getInfraction.php",
        queryParams: {
          "type": "get_infraction_view",
          "vehicle": vehicle,

        },
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );
      print(vehicle);

      print("✅ Raw API Response: $response");

      if (response == null || response["status"] != "success") {
        _errorMessage = response?["message"] ?? "Unknown API error.";
        notifyListeners();
        return null;
      }

      if (response.containsKey("infraction_open_details") && response["infraction_open_details"] is List<dynamic>) {
        final List<dynamic> infractionDetails = response["infraction_open_details"];
        if (infractionDetails.isNotEmpty) {
          return infractionDetails;
        }
      }
      return null;
    } catch (e) {
      print('🚨 Error fetching infraction points: $e');
      _errorMessage = 'Failed to fetch data. Please try again.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear vehicles list (for refreshing or resetting)
  void clearVehicles() {
    _vehicles = [];
    notifyListeners();
  }
}

