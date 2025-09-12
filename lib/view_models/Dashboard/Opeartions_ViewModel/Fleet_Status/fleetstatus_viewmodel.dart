import 'package:flutter/material.dart';

import '../../../../models/Dashboard/Operations_Model/Fleet_Status/fleetstatus_model.dart';
import '../../../../services/api_service.dart';


class FleetStatusViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();

  FleetSummary? fleetSummary;
  DutySummary? dutySummary;

  List<VehicleDetails> showDetails = [];

  bool isLoading = false;
  String? error;


  Future<void> fetchData(String type, String operationDate) async {
    if (operationDate.isEmpty) return;

    isLoading = true;
    error = null;
    notifyListeners();

    final queryParams = {
      'type': type,
      'operation_date': operationDate,
    };

    print("Fetching $type with params: $queryParams");

    try {
      final response = await _api.getRequest(
        'fleetStatus.php',
        queryParams: queryParams,
        includeTokenInQuery: true,
        onSuccess: (res) => res,
      );

      print("Response for $type: $response");

      if (response is! Map<String, dynamic> || response["status"] != "success") {
        _clearDataByType(type);
        return;
      }

      // ✅ FIXED HERE
      final data = response;

      switch (type) {
        case 'fleetSummary':
          fleetSummary = FleetSummary.fromJson(data);
          dutySummary = null;
          break;
        case 'dutySummary':
          dutySummary = DutySummary.fromJson(data);
          fleetSummary = null;
          break;
        default:
          _clearDataByType(type);
          return;
      }
    } catch (e, stackTrace) {
      print("Error fetching $type: $e\n$stackTrace");
      error = e.toString();
      _clearDataByType(type);
    }

    isLoading = false;
    notifyListeners();
  }

  /// 🚀 Separate method to fetch showdetails
  Future<void> fetchShowDetails(String operationDate) async {
    if (operationDate.isEmpty) return;

    isLoading = true;
    error = null;
    notifyListeners();

    final queryParams = {
      'type': 'showdetails',
      'operation_date': operationDate,
    };

    print("Fetching showdetails with params: $queryParams");

    try {
      final response = await _api.getRequest(
        'fleetStatus.php',
        queryParams: queryParams,
        includeTokenInQuery: true,
        onSuccess: (res) => res,
      );

      print("Response for showdetails: $response");

      if (response is! Map<String, dynamic> || response["status"] != "success") {
        showDetails = [];
        return;
      }

      showDetails = [];
      response.forEach((key, value) {
        if (key != "status" && key != "message") {
          showDetails.add(VehicleDetails.fromJson(value));
        }
      });
    } catch (e, stackTrace) {
      print("Error fetching showdetails: $e\n$stackTrace");
      error = e.toString();
      showDetails = [];
    }

    isLoading = false;
    notifyListeners();
  }


  void _clearDataByType(String type) {
    switch (type) {
      case 'fleetSummary':
        fleetSummary = null;
        break;
      case 'dutySummary':
        dutySummary = null;
        break;

      case 'showdetails':
        showDetails = [];
        break;
    }
  }
}

