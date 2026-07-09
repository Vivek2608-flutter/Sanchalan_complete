import 'package:flutter/material.dart';
import '../../../../models/Dashboard/Operations_Model/Fueling_Summary/fuelingsummary_model.dart';
import '../../../../services/api_service.dart';

class FuelingSummaryViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();

  FuelingSummaryResponse? fuelingSummary;

  bool isLoading = false;
  String? error;

  /// Fetch the fueling summary for a given date
  Future<void> fetchFuelingSummary(String operationDate) async {
    if (operationDate.isEmpty) return;

    isLoading = true;
    error = null;
    notifyListeners();

    final queryParams = {
      'type': 'fuelingSummary',
      'operation_date': operationDate,
    };

    print("Fetching fuelingSummary with params: $queryParams");

    try {
      final response = await _api.getRequest(
        'fuelSummary.php',
        queryParams: queryParams,
        includeTokenInQuery: false,
        onSuccess: (res) => res,
      );

      print("Response for fuelingSummary: $response");

      if (response is! Map<String, dynamic> || response["status"] != "success") {
        fuelingSummary = null;
        return;
      }

      fuelingSummary = FuelingSummaryResponse.fromJson(response);
    } catch (e, stackTrace) {
      print("Error fetching fuelingSummary: $e\n$stackTrace");
      error = e.toString().replaceFirst('Exception: ', '');
      fuelingSummary = null;
    }

    isLoading = false;
    notifyListeners();
  }

  /// Clear current data
  void clearData() {
    fuelingSummary = null;
    error = null;
    notifyListeners();
  }
}
