// import 'package:flutter/material.dart';
// import '../../models/Dashboard/RouteModel.dart';
// import '../../services/api_service.dart';
//
// class RouteViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//   List<RouteModel> routes = [];
//   bool isLoading = false;
//   String errorMessage = '';
//
//   // Method to fetch routes from the API
//   Future<void> fetchRoutes() async {
//     isLoading = true;
//     errorMessage = '';  // Reset error message on each request
//     notifyListeners();
//
//     try {
//       // Clear previous routes when starting a new fetch
//       routes.clear();
//
//       // Fetch data from the API
//       List<RouteModel> fetchedRoutes = await _apiService.fetchItems(
//         'routes',  // The endpoint for routes
//             (json) => RouteModel.fromJson(json),
//       );
//
//       // Update the routes list with the new data
//       if (fetchedRoutes.isNotEmpty) {
//         routes.addAll(fetchedRoutes);
//       } else {
//         errorMessage = 'No routes available.';
//       }
//     } catch (e) {
//       errorMessage = 'Failed to load data. Please try again later.';
//       print('Error: $e');
//     } finally {
//       isLoading = false; // Ensure loading state is updated
//       notifyListeners();
//     }
//   }
//
//   // Optional: Method to clear the routes list manually (e.g., for a reset button)
//   void clearRoutes() {
//     routes.clear();
//     notifyListeners();
//   }
// }

import 'package:flutter/material.dart';
import '../../../models/Dashboard/Operations_Model/RouteModel.dart';
import '../../../services/api_service.dart';

class RouteViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<RouteModel> _routes = [];
  List<RouteModel> get routes => _routes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // Method to fetch routes from the API with optional parameters for pagination or filters
  Future<void> fetchRoutes({Map<String, dynamic>? queryParams}) async {
    if (_isLoading) return;  // Prevent simultaneous requests

    _isLoading = true;
    _errorMessage = '';  // Reset error message on each request
    notifyListeners();

    try {
      // Clear previous routes when starting a new fetch
      _routes.clear();

      // Fetch data from the API
      final Map<String, dynamic> response = await _apiService.fetchItems(
        'routes',  // The endpoint for routes
            (json) => json as Map<String, dynamic>,  // Handle response as a Map
        queryParams: queryParams,  // Pass query parameters if any (e.g., for pagination)
      );

      // Assuming the 'routes' key in the response contains the list of RouteModel
      if (response['routes'] != null) {
        final List<dynamic> routesJson = response['routes'];  // Extract list of routes
        _routes = routesJson.map((json) => RouteModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        _errorMessage = 'No routes available.';
      }
    } catch (e) {
      _errorMessage = 'Failed to load data. Please try again later.';
      print('Error: $e');
    } finally {
      _isLoading = false;  // Ensure loading state is updated
      notifyListeners();
    }
  }

  // Optional: Method to clear the routes list manually (e.g., for a reset button)
  void clearRoutes() {
    _routes.clear();
    notifyListeners();
  }
}
