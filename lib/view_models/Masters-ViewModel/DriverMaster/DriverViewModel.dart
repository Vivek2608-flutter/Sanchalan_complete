// import 'package:flutter/material.dart';
// import '../../../models/Dashboard/Masters_Model/DriverModel.dart';
// import '../../../services/api_service.dart';
//
// class DriverViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//
//   List<Driver> _drivers = [];
//   List<Driver> get drivers => _drivers;
//
//   String _filter = "All";
//   String get filter => _filter;
//
//   String _searchQuery = "";
//   String get searchQuery => _searchQuery;
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   int _currentPage = 1; // Track current page
//   final int _itemsPerPage = 20; // Items per page
//   bool _hasMoreDrivers = true; // Track if more drivers are available
//
//   // Fetch drivers from API using GET (with pagination)
//   Future<void> fetchDrivers({bool isRefresh = false}) async {
//     if (_isLoading || !_hasMoreDrivers) return; // Prevent fetching if already loading or no more data
//     if (isRefresh) {
//       _drivers.clear(); // Clear existing drivers if refreshing
//       _currentPage = 1; // Reset to the first page
//       _hasMoreDrivers = true; // Reset the "has more" flag
//     }
//
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       // Build query parameters for GET request
//       // final Map<String, dynamic> queryParams = {
//       //   'filter': _filter,
//       //   'searchQuery': _searchQuery,
//       //   'page': _currentPage,
//       //   'pageSize': _itemsPerPage,
//       // };
//
//       // Fetch the drivers, including the token in the query parameters
//       final List<Driver> fetchedDrivers = await _apiService.fetchItems<Driver>(
//         'driver', // Endpoint
//             (json) => Driver.fromJson(json), // Parse JSON to Driver model
//         // queryParams: queryParams, // Include query parameters for GET
//         includeTokenInQuery: true, // Token will be included in the query parameters
//       );
//
//       print('API Response: $fetchedDrivers');
//
//       if (fetchedDrivers.isNotEmpty) {
//         // Remove any duplicates from the fetched data
//         final existingDriverCodes = _drivers.map((driver) => driver.driverDepotCode).toSet();
//         final uniqueDrivers = fetchedDrivers.where((driver) => !existingDriverCodes.contains(driver.driverDepotCode)).toList();
//
//         if (uniqueDrivers.isNotEmpty) {
//           _drivers.addAll(uniqueDrivers); // Add the unique new data to the existing list
//         }
//       }
//
//       // If no drivers are fetched or the length is less than the page size, set _hasMoreDrivers to false
//       if (fetchedDrivers.length < _itemsPerPage) {
//         _hasMoreDrivers = false; // No more data to load
//       } else {
//         _currentPage++; // Increment page for next load
//       }
//     } catch (e) {
//       print('Error fetching drivers: $e');
//     }
//
//     _isLoading = false;
//     notifyListeners();
//   }
//
//   void setFilter(String filter) {
//     _filter = filter;
//     notifyListeners();
//   }
//
//   void setSearchQuery(String query) {
//     _searchQuery = query;
//     notifyListeners();
//   }
//
//   List<Driver> get filteredDrivers {
//     List<Driver> result = _drivers;
//
//     if (_filter != "All") {
//       result = _filter == "Alloted"
//           ? result.where((driver) => driver.isVerified).toList()
//           : result.where((driver) => !driver.isVerified).toList();
//     }
//
//     if (_searchQuery.isNotEmpty) {
//       result = result
//           .where((driver) =>
//       driver.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
//           driver.licenseNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
//           driver.driverDepotCode.toLowerCase().contains(_searchQuery.toLowerCase()))
//           .toList();
//     }
//
//     return result;
//   }
//
//   Future<void> performRefresh() async {
//     await fetchDrivers(isRefresh: true); // Trigger refresh
//   }
//
//   bool get hasMoreDrivers => _hasMoreDrivers;
// }


// import 'package:flutter/material.dart';
// import '../../../models/Dashboard/Masters_Model/DriverModel.dart';
// import '../../../services/api_service.dart';
//
// class DriverViewModel extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
//
//   List<Driver> _drivers = [];
//   List<Driver> get drivers => _drivers;
//
//   String _filter = "All"; // Filter could be 'All', but we will no longer use active/inactive.
//   String get filter => _filter;
//
//   String _searchQuery = "";
//   String get searchQuery => _searchQuery;
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   bool _hasMoreDrivers = true;
//   String _errorMessage = "";
//   String get errorMessage => _errorMessage;
//
//   /// Fetch drivers from the API with refresh support.
//   Future<void> fetchDrivers({bool isRefresh = false}) async {
//     if (_isLoading || (!_hasMoreDrivers && !isRefresh)) return;
//
//     if (isRefresh) _resetState();
//
//     _isLoading = true;
//     _errorMessage = "";
//     notifyListeners();
//
//     try {
//       final Map<String, dynamic> response = await _apiService.fetchItems<Map<String, dynamic>>(
//         'driver',
//             (json) => json as Map<String, dynamic>,
//         includeTokenInQuery: true,
//       );
//
//       if (response['drivers'] != null) {
//         final List<Driver> allDrivers = [];
//
//         if (response['drivers']['Active'] != null) {
//           final List<dynamic> activeDriversJson = response['drivers']['Active'];
//           final List<Driver> activeDrivers = activeDriversJson.map((json) {
//             return Driver.fromJson(json as Map<String, dynamic>);
//           }).toList();
//           allDrivers.addAll(activeDrivers);
//         }
//
//         if (response['drivers']['InActive'] != null) {
//           final List<dynamic> inactiveDriversJson = response['drivers']['InActive'];
//           final List<Driver> inactiveDrivers = inactiveDriversJson.map((json) {
//             return Driver.fromJson(json as Map<String, dynamic>);
//           }).toList();
//           allDrivers.addAll(inactiveDrivers);
//         }
//
//         if (isRefresh) {
//           _drivers = allDrivers;
//         } else {
//           final existingDriverCodes = _drivers.map((d) => d.driverDepotCode).toSet();
//           final uniqueDrivers = allDrivers.where((d) => !existingDriverCodes.contains(d.driverDepotCode)).toList();
//           _drivers.addAll(uniqueDrivers);
//         }
//
//         _hasMoreDrivers = allDrivers.isNotEmpty;
//       } else {
//         _errorMessage = 'Failed to fetch drivers: No data found';
//         _hasMoreDrivers = false;
//       }
//     } catch (e) {
//       _errorMessage = 'Failed to fetch drivers: $e';
//       _hasMoreDrivers = false;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   void _resetState() {
//     _drivers = [];
//     _hasMoreDrivers = true;
//     _errorMessage = "";
//   }
//
//   void setFilter(String newFilter) {
//     if (_filter != newFilter) {
//       _filter = newFilter;
//       notifyListeners();
//     }
//   }
//
//   void setSearchQuery(String newQuery) {
//     if (_searchQuery != newQuery) {
//       _searchQuery = newQuery;
//       notifyListeners();
//     }
//   }
//
//   List<Driver> get filteredDrivers {
//     var filtered = _drivers;
//
//     // Apply search query
//     if (_searchQuery.isNotEmpty) {
//       final query = _searchQuery.toLowerCase();
//       filtered = filtered.where((driver) {
//         return driver.driverName.toLowerCase().contains(query) ||
//             driver.driverLicenseNo.toLowerCase().contains(query) ||
//             driver.driverDepotCode.toLowerCase().contains(query);
//       }).toList();
//     }
//
//     return filtered;
//   }
//
//   Future<void> performRefresh() async {
//     await fetchDrivers(isRefresh: true);
//   }
// }


import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Utils/dio_utils.dart';
import '../../../models/Dashboard/Masters_Model/DriverModel.dart';
import '../../../services/api_service.dart';

class DriverViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Driver> _drivers = [];
  List<Driver> get drivers => _drivers;

  List<Driver> _pagedDrivers = [];
  List<Driver> get pagedDrivers => _pagedDrivers;

  int get totalDrivers => _drivers.length;

  String _selectedFilter = "Total Drivers"; // Default to show all Drivers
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

  bool _hasMoreDrivers = true;
  bool get hasMoreDrivers => _hasMoreDrivers;

  bool hasFetchedData = false;

  String _errorMessage = "";
  String get errorMessage => _errorMessage;

  Timer? _debounceTimer;

  /// Fetch drivers from the first API
  // Future<void> fetchDrivers({bool isRefresh = false}) async {
  //   if (_isLoading || (!_hasMoreDrivers && !isRefresh)) return;
  //
  //    if (isRefresh) _resetState();
  //
  //   _isLoading = true;
  //   _errorMessage = "";
  //   notifyListeners();
  //
  //   try {
  //     final Map<String, dynamic> response = await _apiService.fetchItems<Map<String, dynamic>>(
  //       'driver.php', // Endpoint for the first API
  //           (json) => json as Map<String, dynamic>,
  //       includeTokenInQuery: true,
  //     );
  //     print("API Response: $response");
  //     if (response['drivers'] != null) {
  //       final List<Driver> allDrivers = [];
  //
  //       if (response['drivers'] is Map<String, dynamic>) {
  //         final driversMap = response['drivers'] as Map<String, dynamic>;
  //
  //         // Fetch active drivers
  //         if (driversMap['Active'] != null) {
  //           final List<dynamic> activeDriversJson = driversMap['Active'];
  //           final List<Driver> activeDrivers = activeDriversJson.map((json) {
  //             return Driver.fromJson(json as Map<String, dynamic>);
  //           }).toList();
  //           allDrivers.addAll(activeDrivers);
  //         }
  //
  //         // Fetch inactive drivers
  //         if (driversMap['InActive'] != null) {
  //           final List<dynamic> inactiveDriversJson = driversMap['InActive'];
  //           final List<Driver> inactiveDrivers = inactiveDriversJson.map((json) {
  //             return Driver.fromJson(json as Map<String, dynamic>);
  //           }).toList();
  //           allDrivers.addAll(inactiveDrivers);
  //         }
  //
  //
  //       } else if (response['drivers'] is List<dynamic>) {
  //         final List<dynamic> driversJson = response['drivers'];
  //         final List<Driver> flatDrivers = driversJson.map((json) {
  //           return Driver.fromJson(json as Map<String, dynamic>);
  //         }).toList();
  //         allDrivers.addAll(flatDrivers);
  //       }
  //       //print("Response: $response");
  //       if (isRefresh) {
  //         _drivers = _removeDuplicates(allDrivers);
  //       } else {
  //         _drivers.addAll(allDrivers); // Add all drivers without filtering duplicates
  //         _drivers = _removeDuplicates(_drivers); // Remove duplicates after adding all
  //       }
  //
  //       _hasMoreDrivers = allDrivers.isNotEmpty;
  //     } else {
  //       _errorMessage = 'Failed to fetch drivers: No data found';
  //       _hasMoreDrivers = false;
  //     }
  //   } catch (e) {
  //     _errorMessage = 'Failed to fetch drivers: $e';
  //     _hasMoreDrivers = false;
  //     performRefresh();
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }

  ///=========================== Driver api endpoint url Fetches and searches the Driver Master list=======================
  Future<void> fetchDrivers({bool isRefresh = false, String searchQuery = '', String searchBy = ''}) async {
    if (_isLoading || (!_hasMoreDrivers && !isRefresh)) return;

    if (isRefresh) _resetState();

    _isLoading = true;
    _errorMessage = "";
    notifyListeners();
    final dio = DioUtils().dio;

    try {
      // final Map<String, dynamic> response = await _apiService.fetchItems<Map<String, dynamic>>(
      final Map<String, dynamic> response = await _apiService.fetchSecureItems<Map<String, dynamic>>(
        'driver.php', // Endpoint for the first API
            (json) => json as Map<String, dynamic>,
        includeTokenInQuery: false,
      );
      print("API Response: $response");

      if (response['drivers'] != null) {
        final List<Driver> allDrivers = _parseDrivers(response);

          if (isRefresh) {
            _drivers = _removeDuplicates(allDrivers);
          } else {
            _drivers.addAll(allDrivers);
            _drivers = _removeDuplicates(_drivers);
          }

          // ✅ If no new data is returned, stop pagination
          _hasMoreDrivers = allDrivers.isNotEmpty;
          _updatePagedData();
        } else {
          // ✅ No data found, stop loading spinner
          _errorMessage = 'No Drivers found.';
          _hasMoreDrivers = false;
        }
      } catch (e) {
      _errorMessage = 'Error fetching Drivers: $e';
      _hasMoreDrivers = false;
    } finally {
      // ✅ Ensure _isLoading is always set to false when done
      _isLoading = false;
      notifyListeners();
    }

  }

  /// Parses Drivers from API response
  List<Driver> _parseDrivers(Map<String, dynamic> response) {
    final List<Driver> allDrivers = [];

    if (response['drivers'] is Map<String, dynamic>) {
      final driversMap = response['drivers'] as Map<String, dynamic>;

      ['Active', 'InActive'].forEach((status) {
        if (driversMap[status] != null) {
          final List<dynamic> driversJson = driversMap[status];
          final List<Driver> drivers = driversJson.map((json) {
            return Driver.fromJson(json as Map<String, dynamic>);
          }).toList();
          allDrivers.addAll(drivers);
        }
      });
    } else if (response['drivers'] is List<dynamic>) {
      final List<dynamic> driversJson = response['drivers'];
      allDrivers.addAll(driversJson.map((json) {
        return Driver.fromJson(json as Map<String, dynamic>);
      }).toList());
    }

    return allDrivers;
  }

  /// Fetch next page of Drivers (for pagination)
  void fetchNextPage() {
    if (!_hasMoreDrivers || _isLoading) return;

    _currentPage++;
    _updatePagedData(); // Now respects filters
  }

  void _updatePagedData() {
    List<Driver> filteredList = filteredDrivers; // Get filtered data

    if (_selectedFilter == "Total Drivers") {
      // Show all Drivers when "Total Drivers" is selected
      _pagedDrivers = List.from(filteredList);
      _hasMoreDrivers = false; // No pagination for total Drivers
    } else {
      // Apply pagination for other filters
      int startIndex = (_currentPage - 1) * _itemsPerPage;
      int endIndex = startIndex + _itemsPerPage;

      if (startIndex >= filteredList.length) {
        _hasMoreDrivers = false;
        return;
      }

      _pagedDrivers = filteredList.sublist(0, endIndex.clamp(0, filteredList.length));
      _hasMoreDrivers = endIndex < filteredList.length;
    }

    notifyListeners();
  }

  void debounceSearch(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty && _searchCriteria != null) {
        fetchDriversBySearchCriteria(_searchCriteria, query);
      } else {
        _updatePagedData();
      }
      notifyListeners();
    });
  }

  /// Perform both local and API-based search
  void searchDrivers(String query, String searchBy) async {
    setSearchQuery(query);
    setSearchCriteria(searchBy);

    // 1️⃣ Local filtering (for instant feedback)
    _drivers = pagedDrivers.where((driver) {
      final field = _getDriversField(driver, searchBy);
      return field.toLowerCase().contains(query.toLowerCase());
    }).toList();
    notifyListeners();

    // 2️⃣ API fetch (for accurate data)
    await fetchDriversBySearchCriteria(searchBy, query);
  }

  /// Get Driver field based on search criteria
  String _getDriversField(Driver driver, String searchByKey) {
    switch (searchByKey) {
      case 'driver_name': return driver.driverName ?? '';
      case 'driver_mobile': return driver.driverMobile ?? '';
      case 'driver_depot_code': return driver.driverDepotCode ?? '';
      case 'adhar_card': return driver.aadhaarCard ?? '';
      case 'driver_licence_no': return driver.driverLicenseNo ?? '';
      default: return '';
    }
  }

  /// Fetch drivers based on selected search criteria from the second API
  Future<void> fetchDriversBySearchCriteria(String? searchBy, String query) async {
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

      // final response = await _apiService.fetchItems<Map<String, dynamic>>(
      final response = await _apiService.fetchSecureItems<Map<String, dynamic>>(
        'driver.php',
            (json) => json as Map<String, dynamic>,
        queryParams: queryParams,
        includeTokenInQuery: false,
      );

      if (response['drivers'] != null) {
        final driversJson = response['drivers'] as List<dynamic>;
        final List<Driver> fetchedDrivers = driversJson
            .map((json) => Driver.fromJson(json as Map<String, dynamic>))
            .toList();

        // Add fetched drivers and remove duplicates
        _drivers.addAll(fetchedDrivers);
        _drivers = _removeDuplicates(_drivers);
        _updatePagedData();
      } else {
        _errorMessage = 'No drivers found for the given search criteria.';
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch drivers: $e';
      performRefresh();
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }



  /// Removes duplicate drivers if the specified fields are the same
  List<Driver> _removeDuplicates(List<Driver> drivers) {
    final seen = <Driver>{};
    return drivers.where((driver) {
      if (seen.any((d) =>
          d.driverName == driver.driverName &&
          d.driverId == driver.driverId &&
          d.driverLicenseNo == driver.driverLicenseNo &&
          d.driverDepotCode == driver.driverDepotCode &&
          d.driverCode == driver.driverCode &&
          d.driverAllotment == driver.driverAllotment &&
          d.aadhaarCard == driver.aadhaarCard &&
          d.driverMobile == driver.driverMobile &&
          d.driverStatus == driver.driverStatus &&
          d.dob == driver.dob &&
          d.fatherName == driver.fatherName &&
          d.employmentDate == driver.employmentDate &&
          d.validTill == driver.validTill &&
          d.isDriverVerified == driver.isDriverVerified &&
          d.isOtpVerified == driver.isOtpVerified &&
          d.driverVerification == driver.driverVerification)) {
        return false; // Duplicate found
      } else {
        seen.add(driver); // Add to the 'seen' set
        return true; // Not a duplicate
      }
    }).toList();
  }

  void _resetState() {
    _drivers = [];
    _pagedDrivers =[];
    _currentPage = 1;
    _hasMoreDrivers = true;
    _errorMessage = "";
  }

  void clearCache() {
    _resetState(); // Reset all cached data related to drivers
    notifyListeners();
  }

  void setFilter(String newFilter) {
    if (_filter != newFilter) {
      _filter = newFilter;
      _currentPage = 1;
      _hasMoreDrivers = true;
      _updatePagedData();
      notifyListeners();
    }
  }

  void clearFilters() {
    _searchQuery = "";
    notifyListeners();
  }

  void clearAllData() {
    pagedDrivers.clear();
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
  /// Set loading state
  void setLoading(bool isLoading) {
    _isLoading = isLoading;
    notifyListeners();
  }

  /// Filters the list of drivers based on the search query and search criteria.
  List<Driver> get filteredDrivers {
    var filtered = _drivers;

    // Apply search query if search criteria is selected
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();

      if (_searchCriteria == null || _searchCriteria!.isEmpty) {
        filtered = filtered.where((driver) {
          return driver.driverName.toLowerCase().contains(query) ||
              driver.driverLicenseNo.toLowerCase().contains(query) ||
              driver.driverDepotCode.toLowerCase().contains(query) ||
              driver.driverMobile.toLowerCase().contains(query) ||
              driver.aadhaarCard.toLowerCase().contains(query);
        }).toList();
      } else {
        filtered = filtered.where((driver) {
          switch (_searchCriteria) {
            case 'driver_name':
              return driver.driverName.toLowerCase().contains(query);
            case 'driver_depot_code':
              return driver.driverDepotCode.toLowerCase().contains(query);
            case 'driver_mobile':
              return driver.driverMobile.toLowerCase().contains(query);
            case 'adhar_card':
              return driver.aadhaarCard.toLowerCase().contains(query);
            case 'driver_licence_no':
              return driver.driverLicenseNo.toLowerCase().contains(query);
            default:
              return false;
          }
        }).toList();
      }
    }

    // Apply filter if selected (All, Verified, Unverified, etc.)
    if (_filter != 'All') {
      filtered = filtered.where((driver) {
        switch (_filter) {
          case 'Verified':
            return driver.driverVerification.toLowerCase() == 'verified';
          case 'Unverified':
            return driver.driverVerification.toLowerCase() == 'unverified';
          case 'Allotted':
            return driver.driverAllotment?.toLowerCase() == 'allotted';
          case 'Unallotted':
            return driver.driverAllotment?.toLowerCase() != 'allotted';
          default:
            return true;
        }
      }).toList();
    }

    return filtered;
  }

  /// Perform the fetch based on the search query and criteria.
  Future<void> performFetch() async {
    clearCache();
    //_drivers = [];  // Clear previous results if necessary

    // Fetch from the first API
    await fetchDrivers(isRefresh: true);

    // Fetch from the second API only if search criteria is selected
    if (_searchCriteria != null && _searchCriteria!.isNotEmpty && _searchQuery.isNotEmpty) {
      await fetchDriversBySearchCriteria(_searchCriteria, _searchQuery);
    }
  }

  Future<void> performRefresh() async {
    clearCache();
    await fetchDrivers(isRefresh: true);

    // Fetch from the second API only if search criteria is selected
    // if (_searchCriteria != null && _searchCriteria!.isNotEmpty && _searchQuery.isNotEmpty) {
    //   await fetchDriversBySearchCriteria(_searchCriteria, _searchQuery);
    // }
  }



  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

}

