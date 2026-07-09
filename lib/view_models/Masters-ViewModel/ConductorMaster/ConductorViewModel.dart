import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/Dashboard/Masters_Model/ConductorModel.dart'; // Assume a similar model for Conductor
import '../../../services/api_service.dart';

class ConductorViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Conductor> _conductors = [];
  List<Conductor> get conductors => _conductors;

  List<Conductor> _pagedConductors = [];
  List<Conductor> get pagedConductors => _pagedConductors;

  int get totalConductors => _conductors.length;

  String _selectedFilter = "Total Conductors"; // Default to show all conductors
  String get selectedFilter => _selectedFilter;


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

  bool _isFiltering = false;
  bool get isFiltering => _isFiltering;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  bool _hasMoreConductors = true;
  bool get hasMoreConductors => _hasMoreConductors;

  bool hasFetchedData = false;

  String _errorMessage = "";
  String get errorMessage => _errorMessage;

  Timer? _debounceTimer;

  /// Fetch conductors from the first API
  // Future<void> fetchConductors({bool isRefresh = false}) async {
  //   if (_isLoading || (!_hasMoreConductors && !isRefresh)) return;
  //
  //   if (isRefresh) _resetState();
  //
  //   _isLoading = true;
  //   _errorMessage = "";
  //   notifyListeners();
  //
  //   try {
  //     final Map<String, dynamic> response = await _apiService.fetchItems<Map<String, dynamic>>(
  //       'conductor.php', // Endpoint for the first API
  //           (json) => json as Map<String, dynamic>,
  //       includeTokenInQuery: true,
  //     );
  //
  //     if (response['conductors'] != null) {
  //        final List<Conductor> allConductors = [];
  //
  //       // final List<Conductor> allConductors = _parseConductors(response);
  //
  //
  //       if (response['conductors'] is Map<String, dynamic>) {
  //         final conductorsMap = response['conductors'] as Map<String, dynamic>;
  //
  //         // Fetch active conductors
  //         if (conductorsMap['Active'] != null) {
  //           final List<dynamic> activeConductorsJson = conductorsMap['Active'];
  //           final List<Conductor> activeConductors = activeConductorsJson.map((json) {
  //             return Conductor.fromJson(json as Map<String, dynamic>);
  //           }).toList();
  //           allConductors.addAll(activeConductors);
  //         }
  //
  //         // Fetch inactive conductors
  //         if (conductorsMap['InActive'] != null) {
  //           final List<dynamic> inactiveConductorsJson = conductorsMap['InActive'];
  //           final List<Conductor> inactiveConductors = inactiveConductorsJson.map((json) {
  //             return Conductor.fromJson(json as Map<String, dynamic>);
  //           }).toList();
  //           allConductors.addAll(inactiveConductors);
  //         }
  //         if (conductorsMap['Terminate'] != null) {
  //           final List<dynamic> terminateConductorsJson = conductorsMap['Terminate'];
  //           final List<Conductor> terminateConductors = terminateConductorsJson.map((json) {
  //             return Conductor.fromJson(json as Map<String, dynamic>);
  //           }).toList();
  //           allConductors.addAll(terminateConductors);
  //         }
  //
  //       } else if (response['conductors'] is List<dynamic>) {
  //         final List<dynamic> conductorsJson = response['conductors'];
  //         final List<Conductor> flatConductors = conductorsJson.map((json) {
  //           return Conductor.fromJson(json as Map<String, dynamic>);
  //         }).toList();
  //         allConductors.addAll(flatConductors);
  //       }
  //
  //       if (isRefresh) {
  //         _conductors = _removeDuplicates(allConductors);
  //       } else {
  //         _conductors.addAll(allConductors); // Add all conductors without filtering duplicates
  //         _conductors = _removeDuplicates(_conductors); // Remove duplicates after adding all
  //       }
  //
  //       _hasMoreConductors = allConductors.isNotEmpty;
  //     } else {
  //       _errorMessage = 'Failed to fetch conductors: No data found';
  //       _hasMoreConductors = false;
  //     }
  //   } catch (e) {
  //     _errorMessage = 'Failed to fetch conductors: $e';
  //     _hasMoreConductors = false;
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }


  ///=====================Conductors api end point url Fetches the Conductor Master list=======================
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
        includeTokenInQuery: false,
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
    _updatePagedData(); // Now respects filters
  }

  /// Updates `_pagedConductors` based on pagination
  // void _updatePagedData() {
  //   int startIndex = (_currentPage - 1) * _itemsPerPage;
  //   int endIndex = startIndex + _itemsPerPage;
  //
  //   List<Conductor> filteredList = filteredConductors; // Use filtered data
  //
  //   if (startIndex >= filteredList.length) {
  //     _hasMoreConductors = false;
  //     return;
  //   }
  //
  //   _pagedConductors = filteredList.sublist(0, endIndex.clamp(0, filteredList.length));
  //   notifyListeners();
  // }

  void _updatePagedData() {
    List<Conductor> filteredList = filteredConductors; // Get filtered data

    if (_selectedFilter == "Total Conductors") {
      // Show all conductors when "Total Conductors" is selected
      _pagedConductors = List.from(filteredList);
      _hasMoreConductors = false; // No pagination for total conductors
    } else {
      // Apply pagination for other filters
      int startIndex = (_currentPage - 1) * _itemsPerPage;
      int endIndex = startIndex + _itemsPerPage;

      if (startIndex >= filteredList.length) {
        _hasMoreConductors = false;
        return;
      }

      _pagedConductors = filteredList.sublist(0, endIndex.clamp(0, filteredList.length));
      _hasMoreConductors = endIndex < filteredList.length;
    }

    notifyListeners();
  }


  /// Debounces the search input to reduce API calls
  // void debounceSearch(String query) {
  //   if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
  //   _debounceTimer = Timer(const Duration(milliseconds: 500), () {
  //     // setSearchQuery(query);
  //     // performFetch();
  //     if (_searchQuery != query) {
  //       _searchQuery = query;
  //       _updatePagedData();
  //       notifyListeners();
  //     }
  //     //performFetch();
  //     });
  // }

  /// Debounces the search input to reduce API calls
  // void debounceSearch(String query, String? searchBy) {
  //   if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
  //   _debounceTimer = Timer(const Duration(milliseconds: 500), () {
  //     if (query.isEmpty) {
  //       // Clear both search results and show local data only
  //       _searchQuery = '';
  //       _searchCriteria = null;
  //       _updatePagedData(); // Reset to local paginated data
  //       notifyListeners();
  //     } else if (searchBy != null && searchBy.isNotEmpty && query.isNotEmpty) {
  //       searchConductors(query, searchBy); // Dual search
  //     } else {
  //       setSearchQuery(query); // Local search only
  //     }
  //   });
  // }

  void debounceSearch(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty && _searchCriteria != null) {
        fetchConductorsBySearchCriteria(_searchCriteria, query);
      } else {
        _updatePagedData();
      }
      notifyListeners();
    });
  }

  // void setSearchQuery(String query) {
  //   _searchQuery = query;
  //   notifyListeners();
  // }
  //
  // void setSearchCriteria(String? criteria) {
  //   _searchCriteria = criteria;
  //   notifyListeners();
  // }



  /// Perform both local and API-based search
  void searchConductors(String query, String searchBy) async {
    setSearchQuery(query);
    setSearchCriteria(searchBy);

    // 1️⃣ Local filtering (for instant feedback)
    _conductors = pagedConductors.where((conductor) {
      final field = _getConductorField(conductor, searchBy);
      return field.toLowerCase().contains(query.toLowerCase());
    }).toList();
    notifyListeners();

    // 2️⃣ API fetch (for accurate data)
    await fetchConductorsBySearchCriteria(searchBy, query);
  }

  /// Get conductor field based on search criteria
  String _getConductorField(Conductor conductor, String searchByKey) {
    switch (searchByKey) {
      case 'name': return conductor.conductorName ?? '';
      case 'mobile': return conductor.conductorMobile ?? '';
      case 'adhar_card': return conductor.aadhaarCard ?? '';
      case 'conductor_licence_no': return conductor.conductorLicenseNo ?? '';
      case 'token_no': return conductor.conductorTokenNumber ?? '';
      default: return '';
    }
  }


  /// Fetch conductors based on selected search criteria from the second API
  Future<void> fetchConductorsBySearchCriteria(String? searchBy, String query) async {
    if (query.isEmpty || searchBy == null || searchBy.isEmpty) {
      _errorMessage = 'Search criteria and query must not be empty.';
      notifyListeners();
      return;
    }

    _isSearching = true;
    _errorMessage = "";
    notifyListeners();

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      _errorMessage = 'No token available. Please log in again.';
      _isSearching = false;
      notifyListeners();
      return;
    }

    try {
      final queryParams = {
        'token': token,
        searchBy: query, // Pass search criteria dynamically.
      };

      final response = await _apiService.fetchItems<Map<String, dynamic>>(
        'conductor.php',
            (json) => json as Map<String, dynamic>,
        queryParams: queryParams,
        includeTokenInQuery: false,
      );

      if (response['conductors'] != null) {
        final conductorsJson = response['conductors'] as List<dynamic>;
        final List<Conductor> fetchedConductors = conductorsJson
            .map((json) => Conductor.fromJson(json as Map<String, dynamic>))
            .toList();

        // Add fetched conductors and remove duplicates
        _conductors.addAll(fetchedConductors);
        _conductors = _removeDuplicates(_conductors);
        _updatePagedData();
      } else {
        _errorMessage = 'No conductors found for the given search criteria.';
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch conductors: $e';
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Removes duplicate conductors if the specified fields are the same
  List<Conductor> _removeDuplicates(List<Conductor> conductors) {
    final seen = <Conductor>{};
    return conductors.where((conductor) {
      if (seen.any((c) =>
      c.conductorName == conductor.conductorName &&
          c.conductorTokenNumber == conductor.conductorTokenNumber &&
          c.conductorLicenseNo == conductor.conductorLicenseNo &&
          c.conductorMobile == conductor.conductorMobile &&
          c.aadhaarCard == conductor.aadhaarCard)) {
        return false; // Duplicate found
      } else {
        seen.add(conductor); // Add to the 'seen' set
        return true; // Not a duplicate
      }
    }).toList();
  }

  void _resetState() {
    _conductors = [];
    _pagedConductors = [];
    _currentPage = 1;
    _hasMoreConductors = true;
    _errorMessage = "";
  }


  void clearCache() {
    _resetState();
    notifyListeners();
  }

  void setFilter(String newFilter) {
    if (_filter != newFilter) {
      _filter = newFilter;
      _currentPage = 1; // Reset pagination
      _hasMoreConductors = true;
      _updatePagedData(); // Apply filter and update paginated data

    }
  }

  void clearFilters() {
    _searchQuery = "";
    notifyListeners();
  }

  void clearAllData() {
    pagedConductors.clear();
    _searchQuery = "";
    _errorMessage = "";
    _isLoading = false;
    hasFetchedData = false;
    notifyListeners();
  }

  void setSearchQuery(String newQuery) {
    if (_searchQuery != newQuery) {
      _searchQuery = newQuery;
      _updatePagedData();
      notifyListeners();
    }
  }

  void setSearchCriteria(String? newCriteria) {
    if (_searchCriteria != newCriteria) {
      _searchCriteria = newCriteria;
      _updatePagedData();
      notifyListeners();
    }
  }
  // void updateFilter(String newFilter) {
  //   _filter = newFilter;
  //   applyFilter();
  // }




  /// Filters the list of conductors based on the search query and search criteria.
  List<Conductor> get filteredConductors {
    var filtered = _conductors;
    // var filtered = pagedConductors;

    // Apply search query if search criteria is selected
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();

      if (_searchCriteria == null || _searchCriteria!.isEmpty) {
        filtered = filtered.where((conductor) {
          return conductor.conductorName.toLowerCase().contains(query) ||
              conductor.conductorTokenNumber.toLowerCase().contains(query) ||
              conductor.conductorMobile.toLowerCase().contains(query) ||
              conductor.aadhaarCard.toLowerCase().contains(query);
        }).toList();
      } else {
        filtered = filtered.where((conductor) {
          switch (_searchCriteria) {
            case 'name':
              return conductor.conductorName.toLowerCase().contains(query);
            case 'token_no':
              return conductor.conductorTokenNumber.toLowerCase().contains(
                  query);
            case 'mobile_no':
              return conductor.conductorMobile.toLowerCase().contains(query);
            case 'adhar_card':
              return conductor.aadhaarCard.toLowerCase().contains(query);
            case 'conductor_licence_no':
              return conductor.conductorLicenseNo.toLowerCase().contains(query);
            default:
              return false;
          }
        }).toList();
      }
    }


     //Apply filter if selected (All, Active, Inactive, etc.)
     if (_filter != 'All') {
       filtered = filtered.where((conductor) {
         switch (_filter) {
           case 'Verified':
             return conductor.conductorVerification?.toLowerCase() == 'verified';
           case 'Unverified':
             return conductor.conductorVerification?.toLowerCase() != 'verified' && conductor.conductorVerification != null;
           case 'Allotted':
             return conductor.conductorAllotment?.toLowerCase() == 'allotted';
           case 'Unallotted':
             return conductor.conductorAllotment?.toLowerCase() != 'allotted' || conductor.conductorAllotment == null;
           case 'Terminated':
             return conductor.conductorStatus?.toLowerCase() == 'terminate';
           default:
             return true;
         }
       }).toList();
     }

     return filtered;
}

  // void applyFilter() {
  //   List<Conductor> filtered = _allConductors.where((conductor) {
  //     switch (_filter) {
  //       case 'Verified':
  //         return conductor.conductorVerification?.toLowerCase() == 'verified';
  //       case 'Unverified':
  //         return conductor.conductorVerification?.toLowerCase() != 'verified' && conductor.conductorVerification != null;
  //       case 'Allotted':
  //         return conductor.conductorAllotment?.toLowerCase() == 'allotted';
  //       case 'Unallotted':
  //         return conductor.conductorAllotment?.toLowerCase() != 'allotted' || conductor.conductorAllotment == null;
  //       case 'Terminated':
  //         return conductor.conductorStatus?.toLowerCase() == 'terminate';
  //       default:
  //         return true;
  //     }
  //   }).toList();
  //   notifyListeners(); // Notify UI to refresh
  // }

  /// Perform the fetch based on the search query and criteria.
  Future<void> performFetch() async {
    clearCache();
    // _resetState();
    // _conductors = [];  // Clear previous results if necessary

    // Fetch from the first API
     await fetchConductors(isRefresh: true);
    // await fetchConductors(isRefresh: true);

    // Fetch from the second API only if search criteria is selected
    if (_searchCriteria != null && _searchCriteria!.isNotEmpty && _searchQuery.isNotEmpty) {
      await fetchConductorsBySearchCriteria(_searchCriteria, _searchQuery);
    }
  }

  Future<void> performRefresh() async {
    clearCache();
    await fetchConductors(isRefresh: true);
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }
}
