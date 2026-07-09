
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

  //================================GateActivity Api Endpoint url========================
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
        includeTokenInQuery: false,
        queryParams: queryParams,
        // allowErrorResponse: true, // ← this part must be supported by your API service
      );

      print("response from api: $response");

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

      // ✅ Trust global error handler
      _vehicleData = GateActivityModel(
        status: 'error',
        message: e.toString().replaceFirst('Exception: ', ''),
        vehicles: [],
      );
    }

    _isLoading = false;
    notifyListeners();
  }


}
