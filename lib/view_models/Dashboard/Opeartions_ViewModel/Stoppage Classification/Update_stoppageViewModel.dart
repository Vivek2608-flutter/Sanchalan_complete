import 'package:flutter/material.dart';

import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/update_stoppage_model.dart';
import '../../../../services/api_service.dart';
 // your API helper

class StoppageViewModel extends ChangeNotifier {
  List<Stoppage> _stoppageResults = [];
  List<Stoppage> get stoppageResults => _stoppageResults;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Fetch stoppages by search query
  Future<void> searchStoppages(String query) async {
    if (query.isEmpty) {
      _stoppageResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'stoppageNew.php',
        queryParams: {'search': query},
        onSuccess: (data) => data,
        includeTokenInQuery: false,
      );

      print("Raw API response: $response");

      if (response['status'] == 'success' && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;

        final List<Stoppage> results = [];
        data.forEach((key, value) {
          // Only process numeric keys if your API uses numeric keys
          if (int.tryParse(key) != null) {
            results.add(Stoppage.fromJson(Map<String, dynamic>.from(value)));
          }
        });

        _stoppageResults = results;
      } else {
        _stoppageResults = [];
        _error = response['message'] ?? 'No results found';
      }
    } catch (e) {
      print("Error fetching stoppages: $e");
      _stoppageResults = [];
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Fetch single stoppage by ID
  Future<Stoppage?> fetchStoppageById(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().getRequest<Map<String, dynamic>>(
        'getStoppageDetails.php',
        queryParams: {'id': id.toString()},
        onSuccess: (data) => data,
        includeTokenInQuery: false,
      );

      print("fetching details by id : $response");
      
      if (response['status'] == 'success' && response['data'] != null) {
        final stoppage = Stoppage.fromJson(Map<String, dynamic>.from(response['data']));
        _stoppageResults = [stoppage];
        notifyListeners();
        return stoppage;
      } else {
        _error = response['message'] ?? 'Stoppage not found';
        _stoppageResults = [];
        notifyListeners();
        return null;
      }
    } catch (e) {
      print("Error fetching stoppage by ID: $e");
      _error = e.toString();
      _stoppageResults = [];
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
