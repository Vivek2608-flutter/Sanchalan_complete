// import 'dart:async';
// import 'package:flutter/cupertino.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../models/Dashboard/Masters_Model/ConductorModel.dart';
// import '../../../services/api_service.dart';
//
// class NewConductorViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//   List<Conductor> _conductors = [];
//   List<Conductor> get conductors => _conductors;
//
//   List<Conductor> _pagedConductors = [];
//   List<Conductor> get pagedConductors => _pagedConductors;
//
//   int get totalConductors => _conductors.length;
//
//   int _currentPage = 1;
//   final int _itemsPerPage = 10;
//
//   String _filter = "All";
//   String get filter => _filter;
//
//   String _searchQuery = "";
//   String get searchQuery => _searchQuery;
//
//   String? _searchCriteria;
//   String? get searchCriteria => _searchCriteria;
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   bool _isSearching = false;
//   bool get isSearching => _isSearching;
//
//   bool _hasMoreConductors = true;
//   bool get hasMoreConductors => _hasMoreConductors;
//
//   String _errorMessage = "";
//   String get errorMessage => _errorMessage;
//
//   Timer? _debounceTimer;
//
//   /// Fetch conductors from API
//   Future<void> fetchConductors({bool isRefresh = false}) async {
//     if (_isLoading || (!_hasMoreConductors && !isRefresh)) return;
//
//     if (isRefresh) _resetState();
//
//     _isLoading = true;
//     _errorMessage = "";
//     notifyListeners();
//
//     try {
//       final Map<String, dynamic> response = await _apiService.fetchItems<Map<String, dynamic>>(
//         'conductor.php',
//             (json) => json as Map<String, dynamic>,
//         includeTokenInQuery: true,
//       );
//
//       if (response['conductors'] != null) {
//         final List<Conductor> allConductors = _parseConductors(response);
//
//         if (isRefresh) {
//           _conductors = _removeDuplicates(allConductors);
//         } else {
//           _conductors.addAll(allConductors);
//           _conductors = _removeDuplicates(_conductors);
//         }
//
//         _hasMoreConductors = allConductors.isNotEmpty;
//         _updatePagedData();
//       } else {
//         _errorMessage = 'Failed to fetch conductors: No data found';
//         _hasMoreConductors = false;
//       }
//     } catch (e) {
//       _errorMessage = 'Failed to fetch conductors: $e';
//       _hasMoreConductors = false;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   /// Parses conductors from API response
//   List<Conductor> _parseConductors(Map<String, dynamic> response) {
//     final List<Conductor> allConductors = [];
//
//     if (response['conductors'] is Map<String, dynamic>) {
//       final conductorsMap = response['conductors'] as Map<String, dynamic>;
//
//       ['Active', 'InActive', 'Terminate'].forEach((status) {
//         if (conductorsMap[status] != null) {
//           final List<dynamic> conductorsJson = conductorsMap[status];
//           final List<Conductor> conductors = conductorsJson.map((json) {
//             return Conductor.fromJson(json as Map<String, dynamic>);
//           }).toList();
//           allConductors.addAll(conductors);
//         }
//       });
//     } else if (response['conductors'] is List<dynamic>) {
//       final List<dynamic> conductorsJson = response['conductors'];
//       allConductors.addAll(conductorsJson.map((json) {
//         return Conductor.fromJson(json as Map<String, dynamic>);
//       }).toList());
//     }
//
//     return allConductors;
//   }
//
//   /// Fetch next page of conductors (for pagination)
//   void fetchNextPage() {
//     if (!_hasMoreConductors) return;
//
//     _currentPage++;
//     _updatePagedData();
//   }
//
//   /// Updates `_pagedConductors` based on pagination
//   void _updatePagedData() {
//     int startIndex = (_currentPage - 1) * _itemsPerPage;
//     int endIndex = startIndex + _itemsPerPage;
//
//     if (startIndex >= _conductors.length) {
//       _hasMoreConductors = false;
//       return;
//     }
//
//     _pagedConductors = _conductors.sublist(0, endIndex.clamp(0, _conductors.length));
//     notifyListeners();
//   }
//
//   /// Debounces the search input to reduce API calls
//   void debounceSearch(String query) {
//     if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
//     _debounceTimer = Timer(const Duration(milliseconds: 500), () {
//       setSearchQuery(query);
//       performFetch();
//     });
//   }
//
//   /// Sets the search query and triggers filtering
//   void setSearchQuery(String newQuery) {
//     if (_searchQuery != newQuery) {
//       _searchQuery = newQuery;
//       notifyListeners();
//     }
//   }
//
//   /// Performs fetch with search or filters
//   Future<void> performFetch() async {
//     clearCache();
//     await fetchConductors();
//   }
//
//   /// Clears conductor cache
//   void clearCache() {
//     _resetState();
//     notifyListeners();
//   }
//
//   /// Refresh conductors data
//   Future<void> performRefresh() async {
//     await fetchConductors(isRefresh: true);
//   }
//
//   /// Retrieves the authentication token
//   Future<String?> _getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('authToken');
//   }
//
//   /// Resets view model state
//   void _resetState() {
//     _conductors = [];
//     _pagedConductors = [];
//     _currentPage = 1;
//     _hasMoreConductors = true;
//     _errorMessage = "";
//   }
//
//   /// Removes duplicate conductors
//   List<Conductor> _removeDuplicates(List<Conductor> conductors) {
//     final seen = <String>{};
//     return conductors.where((conductor) {
//       final identifier = "${conductor.conductorName}-${conductor.conductorTokenNumber}-${conductor.conductorLicenseNo}";
//       if (seen.contains(identifier)) {
//         return false;
//       } else {
//         seen.add(identifier);
//         return true;
//       }
//     }).toList();
//   }
// }

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/Dashboard/Masters_Model/ConductorModel.dart';
import '../../../services/api_service.dart';

class NewConductorViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Conductor> _conductors = [];
  List<Conductor> get conductors => _conductors;

  List<Conductor> _pagedConductors = [];
  List<Conductor> get pagedConductors => _pagedConductors;

  int get totalConductors => _conductors.length;

  int _currentPage = 1;
  final int _itemsPerPage = 10;

  String _filter = "All";
  String get filter => _filter;

  String _searchQuery = "";
  String get searchQuery => _searchQuery;

  String? _searchCriteria;
  String? get searchCriteria => _searchCriteria;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  bool _hasMoreConductors = true;
  bool get hasMoreConductors => _hasMoreConductors;

  String _errorMessage = "";
  String get errorMessage => _errorMessage;

  Timer? _debounceTimer;

  /// Fetch conductors from API
  Future<void> fetchConductors({bool isRefresh = false, String searchQuery = '', String searchBy = ''}) async {
    if (_isLoading || (!_hasMoreConductors && !isRefresh)) return;

    if (isRefresh) _resetState();

    _isLoading = true;
    _errorMessage = "";
    notifyListeners();

    try {
      final Map<String, dynamic> response = await _apiService.fetchItems<Map<String, dynamic>>(
        'conductor.php',
            (json) => json as Map<String, dynamic>,
        includeTokenInQuery: true,
      );

      if (response['conductors'] != null) {
        final List<Conductor> allConductors = _parseConductors(response);

        if (isRefresh) {
          _conductors = _removeDuplicates(allConductors);
        } else {
          _conductors.addAll(allConductors);
          _conductors = _removeDuplicates(_conductors);
        }

        // ✅ If no new data is returned, stop pagination
        _hasMoreConductors = allConductors.isNotEmpty;
        _updatePagedData();
      } else {
        // ✅ No data found, stop loading spinner
        _errorMessage = 'No conductors found.';
        _hasMoreConductors = false;
      }
    } catch (e) {
      _errorMessage = 'Error fetching conductors: $e';
      _hasMoreConductors = false;
    } finally {
      // ✅ Ensure _isLoading is always set to false when done
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Parses conductors from API response
  List<Conductor> _parseConductors(Map<String, dynamic> response) {
    final List<Conductor> allConductors = [];

    if (response['conductors'] is Map<String, dynamic>) {
      final conductorsMap = response['conductors'] as Map<String, dynamic>;

      ['Active', 'InActive', 'Terminate'].forEach((status) {
        if (conductorsMap[status] != null) {
          final List<dynamic> conductorsJson = conductorsMap[status];
          final List<Conductor> conductors = conductorsJson.map((json) {
            return Conductor.fromJson(json as Map<String, dynamic>);
          }).toList();
          allConductors.addAll(conductors);
        }
      });
    } else if (response['conductors'] is List<dynamic>) {
      final List<dynamic> conductorsJson = response['conductors'];
      allConductors.addAll(conductorsJson.map((json) {
        return Conductor.fromJson(json as Map<String, dynamic>);
      }).toList());
    }

    return allConductors;
  }

  /// Fetch next page of conductors (for pagination)
  void fetchNextPage() {
    if (!_hasMoreConductors || _isLoading) return;

    _currentPage++;
    _updatePagedData();
  }

  /// Updates `_pagedConductors` based on pagination
  void _updatePagedData() {
    int startIndex = (_currentPage - 1) * _itemsPerPage;
    int endIndex = startIndex + _itemsPerPage;

    if (startIndex >= _conductors.length) {
      _hasMoreConductors = false;
      return;
    }

    _pagedConductors = _conductors.sublist(0, endIndex.clamp(0, _conductors.length));
    notifyListeners();
  }

  /// Debounces the search input to reduce API calls
  void debounceSearch(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      setSearchQuery(query);
      performFetch();
    });
  }

  /// Sets the search query and triggers filtering
  void setSearchQuery(String newQuery) {
    if (_searchQuery != newQuery) {
      _searchQuery = newQuery;
      notifyListeners();
    }
  }

  void setSearchCriteria(String criteria) {
    _searchCriteria = criteria;
    notifyListeners();
  }
  /// Performs fetch with search or filters
  Future<void> performFetch() async {
    clearCache();
    // await fetchConductors(searchQuery: _searchQuery, searchBy: _searchCriteria);
    fetchConductors(searchQuery: _searchQuery ?? '',
      searchBy: _searchCriteria ?? '',);
  }

  /// Clears conductor cache
  void clearCache() {
    _resetState();
    notifyListeners();
  }

  /// Refresh conductors data
  Future<void> performRefresh() async {
    await fetchConductors(isRefresh: true);
  }

  /// Retrieves the authentication token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  /// Resets view model state
  void _resetState() {
    _conductors = [];
    _pagedConductors = [];
    _currentPage = 1;
    _hasMoreConductors = true;
    _errorMessage = "";
  }

  /// Removes duplicate conductors
  List<Conductor> _removeDuplicates(List<Conductor> conductors) {
    final seen = <String>{};
    return conductors.where((conductor) {
      final identifier = "${conductor.conductorName}-${conductor.conductorTokenNumber}-${conductor.conductorLicenseNo}";
      if (seen.contains(identifier)) {
        return false;
      } else {
        seen.add(identifier);
        return true;
      }
    }).toList();
  }
}
