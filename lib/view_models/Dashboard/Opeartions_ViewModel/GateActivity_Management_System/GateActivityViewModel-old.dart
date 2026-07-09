// import 'package:flutter/material.dart';
// import '../../../models/Dashboard/Operations_Model/GateActivityModel.dart';
// import '../../../services/api_service_new.dart';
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
//       List<GateActivityModel> activities = await _apiService.fetchGateActivities(busNumber);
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
