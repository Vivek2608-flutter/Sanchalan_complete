// import 'package:flutter/material.dart';
// import '../../models/Dashboard/ChallanModel.dart';
// import '../../services/api_service.dart';
//
//
// class ChallanViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//   List<ChallanModel> challans = [];
//   bool isLoading = false;
//   String errorMessage = '';
//
//   // Fetch challans by bus number
//   Future<void> fetchChallans(String busNumber) async {
//     isLoading = true;
//     errorMessage = '';  // Reset error message
//     notifyListeners();
//
//     try {
//       challans.clear();
//       List<ChallanModel> fetchedChallans = await _apiService.fetchItems(
//         'challans?busNumber=$busNumber',
//             (json) => ChallanModel.fromJson(json),
//       );
//       challans.addAll(fetchedChallans);
//     } catch (e) {
//       errorMessage = 'Failed to load data. Please try again later.';
//       print('Error: $e');
//     }
//
//     isLoading = false;
//     notifyListeners();
//   }
//
//   // Optional: Method to clear the challans list
//   void clearChallans() {
//     challans.clear();
//     notifyListeners();
//   }
// }


import 'package:flutter/material.dart';
import '../../../models/Dashboard/Operations_Model/ChallanModel.dart';
import '../../../services/api_service.dart';

class ChallanViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<ChallanModel> _challans = [];
  List<ChallanModel> get challans => _challans;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // Fetch challans by bus number
  Future<void> fetchChallans(String busNumber) async {
    if (_isLoading) return; // Prevent multiple simultaneous requests

    _isLoading = true;
    _errorMessage = '';  // Reset error message
    notifyListeners();

    try {
      _challans.clear(); // Clear existing challans before fetching
      final Map<String, dynamic> response = await _apiService.fetchItems<Map<String, dynamic>>(
        'challans?busNumber=$busNumber',
            (json) => json as Map<String, dynamic>, // Cast response to Map
      );

      // Check if the response contains the 'challans' field
      if (response['challans'] != null) {
        final List<dynamic> challansJson = response['challans'];
        _challans = challansJson.map((json) {
          return ChallanModel.fromJson(json as Map<String, dynamic>);
        }).toList();
      } else {
        _errorMessage = 'No challans found for this bus number.';
      }
    } catch (e) {
      _errorMessage = 'Failed to load data. Please try again later.';
      print('Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Optional: Method to clear the challans list
  void clearChallans() {
    _challans.clear();
    notifyListeners();
  }
}
