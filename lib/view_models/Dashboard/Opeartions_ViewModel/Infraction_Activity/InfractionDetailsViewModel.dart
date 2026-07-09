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
        includeTokenInQuery: false,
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
      // _errorMessage = "An error occurred while fetching infraction details.";
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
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
///=================== get infraction details api endpoint=========================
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
        includeTokenInQuery: false,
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
      // _errorMessage = 'Failed to fetch data. Please try again.';
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}
