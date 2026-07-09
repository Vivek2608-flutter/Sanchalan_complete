import 'package:flutter/material.dart';

import '../../../../models/Dashboard/Operations_Model/Gate_ActivityModel/GateActivityDetailsModel.dart';
import '../../../../services/api_service.dart';


class GateActivityDetailsViewModel extends ChangeNotifier {
  bool isLoading = false;
  GateActivityDetailsModel? vehicleDetails;


  //=============================GateActivity Details vehicle.php endpoint url api========================
  Future<void> fetchVehicleDetails(String vehicleNumber, String operationDate) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService().getRequest(
        "vehicle.php",
        queryParams: {
          "vehicle_code": vehicleNumber,
          "operation_date": operationDate,
        },
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );

      print(response);

      vehicleDetails = GateActivityDetailsModel.fromJson(response);
    } catch (e) {
      vehicleDetails = null;
    }

    isLoading = false;
    notifyListeners();
  }

}
