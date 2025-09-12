// import 'package:flutter/material.dart';
// import '../../../../models/Dashboard/Operations_Model/InfractionModel/InfractionDetailsModel.dart';
// import '../../../../services/api_service.dart';
//
// class InfractionDetailsViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//   bool _isLoading = false;
//   InfractionDetailsModel? _infractionDetails;
//   String? _errorMessage;
//
//   bool get isLoading => _isLoading;
//   InfractionDetailsModel? get infractionDetails => _infractionDetails;
//   String? get errorMessage => _errorMessage;
//
//   Future<void> fetchInfractionDetails(String vehicle, String operationDate) async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();
//
//     try {
//       final response = await _apiService.getRequest(
//         "list.php",
//         queryParams: {
//           "type": "infraction",
//           "vehicle": vehicle,
//           "operation_date": operationDate,
//         },
//         includeTokenInQuery: true,
//         onSuccess: (data) => data,
//       );
//
//       print("✅ Raw API Response: $response");
//
//       if (response == null) {
//         _errorMessage = "No response from server.";
//         _infractionDetails = null;
//         return;
//       }
//
//       if (response["status"] == "success") {
//         if (!response.containsKey("incident_points")) {
//           print("❌ Error: 'incident_points' key is missing in API response!");
//           _errorMessage = "Invalid API response. 'incident_points' key missing.";
//           _infractionDetails = null;
//           return;
//         }
//
//         // **Fix: Ensure 'incident_points' is a Map<String, dynamic>**
//         var incidentPointsData = response["incident_points"];
//         if (incidentPointsData is! Map<String, dynamic>) {
//           print("❌ Error: Expected Map<String, dynamic> but got ${incidentPointsData.runtimeType}");
//           _errorMessage = "'incident_points' data format is incorrect.";
//           _infractionDetails = InfractionDetailsModel.fromJson({
//             ...response,
//             "incident_points": {}, // Fallback to an empty map
//           });
//         } else {
//           _infractionDetails = InfractionDetailsModel.fromJson(response);
//           print("✅ Infraction details parsed successfully.");
//         }
//       } else {
//         print("❌ API Error: ${response["message"]}");
//         _errorMessage = response["message"] ?? "Unknown API error.";
//         _infractionDetails = null;
//       }
//     } catch (e) {
//       print("❌ Exception: $e");
//       _errorMessage = "An error occurred while fetching infraction details.";
//       _infractionDetails = null;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import '../../../../models/Dashboard/Operations_Model/InfractionModel/InfractionDetailsModel.dart';
// import '../../../../services/api_service.dart';
//
// class InfractionDetailsViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//   bool _isLoading = false;
//   InfractionDetailsModel? _infractionDetails;
//   String? _errorMessage;
//   List<String> _dutyList = [];
//
//
//
//   bool get isLoading => _isLoading;
//   InfractionDetailsModel? get infractionDetails => _infractionDetails;
//   String? get errorMessage => _errorMessage;
//   List<String> get dutyList => _dutyList;
//
//   Future<void> fetchInfractionDetails(String vehicle, String operationDate) async {
//     _isLoading = true;
//     _errorMessage = null;
//     _dutyList.clear(); // Reset previous duty names
//     notifyListeners();
//
//
//
//     try {
//       final response = await _apiService.getRequest(
//         "list.php",
//         queryParams: {
//           "type": "infraction",
//           "vehicle": vehicle,
//           "operation_date": operationDate,
//         },
//         includeTokenInQuery: true,
//         onSuccess: (data) => data,
//       );
//
//       //print(object)
//       print("✅ Raw API Response: $response");
//
//       if (response == null) {
//         _errorMessage = "No response from server.";
//         _infractionDetails = null;
//         notifyListeners();
//         return;
//       }
//
//       if (response["status"] != "success") {
//         print("❌ API Error: ${response["message"]}");
//         _errorMessage = response["message"] ?? "Unknown API error.";
//         _infractionDetails = null;
//         notifyListeners();
//         return;
//       }
//
//       // ✅ **Ensure 'incident_points' is a Map<String, dynamic>**
//       if (response.containsKey("incident_points") && response["incident_points"] is Map<String, dynamic>) {
//         _infractionDetails = InfractionDetailsModel.fromJson(response);
//         print("✅ Infraction details parsed successfully.");
//       } else {
//         print("❌ Error: 'incident_points' is missing or not in correct format.");
//         _errorMessage = "'incident_points' is not valid.";
//         _infractionDetails = null;
//       }
//
//       if (response.containsKey("duty_detail")) {
//         var dutyDetail = response["duty_detail"];
//
//         print("📌 Debug: duty_detail = $dutyDetail (Type: ${dutyDetail.runtimeType})");
//
//         if (dutyDetail is Map<String, dynamic>) {
//           // ✅ Correctly parse the duty object
//           _dutyList = [dutyDetail["duty_name"] ?? "No duty assigned"];
//           print("✅ Duty Name Extracted: ${_dutyList.first}");
//         } else if (dutyDetail is List && dutyDetail.isEmpty) {
//           // 🚨 API returned an empty list instead of an object
//           print("⚠️ Warning: 'duty_detail' is an empty list. Setting default value.");
//           _dutyList = ["No duty assigned"];
//         } else {
//           // 🚨 Unexpected format
//           print("❌ Error: 'duty_detail' is in an unexpected format: ${dutyDetail.runtimeType}");
//           _dutyList = ["Invalid duty data"];
//         }
//       } else {
//         print("❌ Error: 'duty_detail' key is missing in API response.");
//         _dutyList = ["No duty assigned"];
//       }
//
//
//
//     } catch (e) {
//       print("❌ Exception: $e");
//       _errorMessage = "An error occurred while fetching infraction details.";
//       _infractionDetails = null;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import '../../../../models/Dashboard/Operations_Model/InfractionModel/InfractionDetailsModel.dart';
import '../../../../services/api_service.dart';

class InfractionDetailsViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  InfractionDetailsModel? _infractionDetails;
  String? _errorMessage;
  // List<String> _dutyList = [];
  // List<String> get dutyList => _dutyList;
  List<DutyDetail> _dutyList = [];
  List<DutyDetail> get dutyList => _dutyList;

  Map<String, List<dynamic>> _incidentPoints = {}; // ✅ Store incidents category-wise

  bool get isLoading => _isLoading;
  InfractionDetailsModel? get infractionDetails => _infractionDetails;
  String? get errorMessage => _errorMessage;

  Map<String, List<dynamic>> get incidentPoints => _incidentPoints;

  Future<void> fetchInfractionDetails(String vehicle, String operationDate) async {
    _isLoading = true;
    _errorMessage = null;
    _dutyList.clear();
    _incidentPoints.clear(); // ✅ Clear previous data
    notifyListeners();

    try {
      final response = await _apiService.getRequest(
        "list.php",
        queryParams: {
          "type": "infraction",
          "vehicle": vehicle,
          "operation_date": operationDate,
        },
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );

      print("✅ Raw API Response: $response");

      if (response == null || response["status"] != "success") {
        _errorMessage = response?["message"] ?? "Unknown API error.";
        _infractionDetails = null;
        notifyListeners();
        return;
      }

      // ✅ Parse infraction details
      _infractionDetails = InfractionDetailsModel.fromJson(response);

      // ✅ Extract incident points category-wise
      if (response.containsKey("incident_points") && response["incident_points"] is Map<String, dynamic>) {
        _incidentPoints = Map<String, List<dynamic>>.from(response["incident_points"]);
        print("✅ Incident Points Extracted: $_incidentPoints");
      } else {
        print("❌ Error: 'incident_points' is missing or invalid.");
        _incidentPoints = {};
      }



      // ✅ Extract duty names
      // if (response.containsKey("duty_detail")) {
      //   var dutyDetail = response["duty_detail"];
      //   if (dutyDetail is Map<String, dynamic>) {
      //     // _dutyList = [dutyDetail["duty_name"] ?? "No duty assigned"];
      //     _dutyList = [
      //       DutyDetail.fromJson(dutyDetail)
      //     ];
      //     //_dutyList = [dutyDetail["driver"] ?? "No driver assigned"];
      //   } else {
      //     // _dutyList = ["No duty assigned"];
      //     _dutyList = [];
      //   }
      // } else {
      //   // _dutyList = ["No duty assigned"];
      //   _dutyList = [];
      // }

      // ✅ Extract duty details list
      if (response.containsKey("duty_detail")) {
        var dutyDetail = response["duty_detail"];
        if (dutyDetail is List) {
          _dutyList = dutyDetail
              .map((duty) => DutyDetail.fromJson(duty as Map<String, dynamic>))
              .toList();
        } else {
          _dutyList = [];
        }
      } else {
        _dutyList = [];
      }

      print('dutydetails printing: $_dutyList');
    } catch (e) {
      print("❌ Exception: $e");
      _errorMessage = "An error occurred while fetching infraction details.";
      _infractionDetails = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Future<void> onCheckboxClicked(String vehicle, String point) async {
  //   _isLoading = true;
  //   _errorMessage = null;
  //   notifyListeners();
  //
  //   try {
  //     final response = await _apiService.getRequest(
  //       "getInfraction.php",
  //       queryParams: {
  //         "type": "check_infraction_point",
  //         "vehicle": vehicle,
  //         "point": point,
  //       },
  //       includeTokenInQuery: true,
  //       onSuccess: (data) => data,
  //     );
  //
  //     print("✅ Raw API Response: ${response.body}");
  //
  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> data = jsonDecode(response.body);
  //
  //       if (data['status'] == 'success') {
  //         final List<dynamic> infractionDetails = data['infraction_open_details'] ?? [];
  //
  //         if (infractionDetails.isNotEmpty) {
  //           openBottomSheetWithData(infractionDetails);
  //           return; // Exit early after success
  //         }
  //       }
  //       print('⚠️ No matching infraction points found.');
  //       openDefaultBottomSheet();
  //     } else {
  //       print('❌ API Error: ${response.statusCode} - ${response.reasonPhrase}');
  //       openDefaultBottomSheet();
  //     }
  //   } catch (e) {
  //     print('🚨 Error fetching infraction points: $e');
  //     _errorMessage = 'Failed to fetch data. Please try again.';
  //     openDefaultBottomSheet();
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }

  Future<List<dynamic>?> onCheckboxClicked(String vehicle, int sno) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getRequest(
        "getInfraction.php",
        queryParams: {
          "type": "check_infraction_point",
          "vehicle": vehicle,
          "sno": sno.toString(),
        },
        includeTokenInQuery: true,
        onSuccess: (data) => data,
      );
      print(vehicle);
      print(sno);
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

}
