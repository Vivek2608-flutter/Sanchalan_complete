import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../Utils/api_error_utils.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage List/StoppageListModel.dart';
import '../../../../services/api_service.dart';

class StoppageListViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<StoppageList> stoppages = [];
  List<StoppageList> _allStoppages = [];
  int _page = 1;
  bool isLoading = false;
  bool hasMore = true;
  String? errorMessage;
  int totalPages = 1;

  // =========================================================
  // FILTERED COUNTS
  // =========================================================
  int totalItems = 0;
  int activeItems = 0;
  int inactiveItems = 0;

  // =========================================================
  // OVERALL COUNTS (Always fixed — only set on initial load)
  // =========================================================
  int overallTotalItems = 0;
  int overallActiveItems = 0;
  int overallInactiveItems = 0;

  // =========================================================
  // FILTERS
  // =========================================================
  String? selectedStoppageStatus;
  String? selectedApprovalStatus;
  String? selectedSurveyStatus;
  String? selectedBqsType;
  String _searchQuery = '';

  // =========================================================
  // HELPER: check if any filter or search is active
  // =========================================================
  bool get _isFiltered =>
      selectedApprovalStatus != null ||
      selectedSurveyStatus != null ||
      selectedBqsType != null ||
      selectedStoppageStatus != null;

  // =========================================================
  // GETTERS
  // =========================================================
  int get totalStoppages {
    if (_searchQuery.isNotEmpty || _isFiltered) return totalItems;
    return overallTotalItems;
  }

  int get totalActiveStoppages {
    if (_searchQuery.isNotEmpty || _isFiltered) return activeItems;
    return overallActiveItems;
  }

  int get totalInactiveStoppages {
    if (_searchQuery.isNotEmpty || _isFiltered) return inactiveItems;
    return overallInactiveItems;
  }

  // =========================================================
  // FETCH STOPPAGES
  // =========================================================
  Future<void> fetchStoppages({bool refresh = false}) async {
    if (isLoading) return;
    if (refresh) {
      _page = 1;
      hasMore = true;
      stoppages.clear();
      errorMessage = null;
      notifyListeners();
    }
    if (!hasMore) return;
    isLoading = true;
    notifyListeners();

    try {
      await _apiService.getRequest<List<dynamic>>(
        'get_all_stoppages.php',
        queryParams: {
          'page': _page.toString(),
          'limit': '20',
          // SEARCH
          if (_searchQuery.isNotEmpty) 'name': _searchQuery,
          // FILTERS
          if (selectedApprovalStatus != null)
            'approval_status': selectedApprovalStatus,
          if (selectedSurveyStatus != null)
            'survey_status': selectedSurveyStatus,
          if (selectedBqsType != null) 'bqs_type': selectedBqsType,
          if (selectedStoppageStatus != null)
            'status': selectedStoppageStatus,
        },

        // TOKEN IN QUERY
        includeTokenInQuery: true,
        onSuccess: (resp) {
          final dataBlock = resp['data'];
          final list = dataBlock['data'] as List<dynamic>;
          final pagination = dataBlock['pagination'];
          final totalItemsBlock = dataBlock['total_items'];

          // FILTERED COUNTS
          // =====================================================
          totalItems = pagination['total_items'] ?? 0;
          if (totalItemsBlock != null && totalItemsBlock['status'] != null) {
            activeItems = totalItemsBlock['status']['active'] ?? 0;
            inactiveItems = totalItemsBlock['status']['inactive'] ?? 0;
          }

          // SAVE OVERALL COUNTS ONLY ON INITIAL UNFILTERED LOAD
          // =====================================================
          final bool isInitialLoad =
              _page == 1 &&
              selectedApprovalStatus == null &&
              selectedSurveyStatus == null &&
              selectedBqsType == null &&
              selectedStoppageStatus == null &&
              _searchQuery.isEmpty;
          if (isInitialLoad) {
            overallTotalItems = pagination['total_items'] ?? 0;
            overallActiveItems = totalItemsBlock?['status']?['active'] ?? 0;
            overallInactiveItems = totalItemsBlock?['status']?['inactive'] ?? 0;
          }

          // PARSE DATA
          // =====================================================
          final parsed =
              list.map((json) => StoppageList.fromJson(json)).toList();
          stoppages.addAll(parsed);
          if (_page == 1) {
            _allStoppages.clear();
          }
          _allStoppages.addAll(parsed);

          // Clear error on success
          errorMessage = null;

          // PAGINATION
          // =====================================================
          totalPages = pagination['total_pages'] ?? 1;
          hasMore = _page < totalPages;
          _page++;

          return parsed;
        },
      );
    } catch (e) {
      final message = e is DioException
          ? ApiErrorUtils.handleDioError(e)
          : e.toString().replaceFirst('Exception: ', '');
      errorMessage = message;
      debugPrint('Error fetching stoppages: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // REFRESH
  // =========================================================
  Future<void> refreshStoppages() async {
    await fetchStoppages(refresh: true);
  }

  // SEARCH
  // =========================================================
  void searchStoppages(String query) {
    _searchQuery = query.trim();
    fetchStoppages(refresh: true);
  }

  // CLEAR SEARCH ONLY (search text hata do, filters intact rahein)
  // =========================================================
  void clearSearch() {
    _searchQuery = '';
    fetchStoppages(refresh: true);
  }

  // APPLY FILTERS
  // =========================================================
  void applyFilters({
    String? approvalStatus,
    String? surveyStatus,
    String? bqsType,
    String? stoppageStatus,
  }) {
    selectedApprovalStatus = approvalStatus;
    selectedSurveyStatus = surveyStatus;
    selectedBqsType = bqsType;
    selectedStoppageStatus = stoppageStatus;
    fetchStoppages(refresh: true);
  }

  // CLEAR FILTERS
  // =========================================================
  void clearFilters() {
    selectedApprovalStatus = null;
    selectedSurveyStatus = null;
    selectedBqsType = null;
    selectedStoppageStatus = null;
    _searchQuery = '';
    fetchStoppages(refresh: true);
  }
}