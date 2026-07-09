import 'package:flutter/cupertino.dart';
import '../../../../../models/Dashboard/Operations_Model/Reports/ScheduleMemo/scheduleMemo_model.dart';
import '../../../../../services/api_service.dart';

class ScheduleMemoViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Duty> memos = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  int page = 0;
  final int limit = 10;

  int totalCount = 0;
  String error = '';
  String selectedDate = DateTime.now().toIso8601String().split('T').first;

  void updateDate(String date) {
    selectedDate = date;
    page = 0;
    hasMore = true;
    totalCount = 0;
    memos.clear();
    allMemos.clear();
    selectedDutyIds.clear();
    fetchScheduleMemos();
    notifyListeners();
  }

  /// ===== SELECTION SUPPORT =====

  // List<Duty> allMemos = [];
  // bool isFetchingAll = false;
  //
  //
  // Set<String> selectedDutyIds = {};
  //
  // void toggleSelection(String dutyId) {
  //   if (selectedDutyIds.contains(dutyId)) {
  //     selectedDutyIds.remove(dutyId);
  //   } else {
  //     selectedDutyIds.add(dutyId);
  //   }
  //   notifyListeners();
  // }
  //
  // void selectAll() {
  //   selectedDutyIds = memos.map((d) => d.dutyName).toSet();
  //   notifyListeners();
  // }
  //
  // void deselectAll() {
  //   selectedDutyIds.clear();
  //   notifyListeners();
  // }
  //
  // bool get isSelectionMode => selectedDutyIds.isNotEmpty;
  //
  // bool get isAllSelected =>
  //     memos.isNotEmpty && selectedDutyIds.length == memos.length;
  //
  // List<Duty> get selectedDuties =>
  //     memos.where((d) => selectedDutyIds.contains(d.dutyName)).toList();

  /// ===== SELECTION SUPPORT =====

  /// ===== SELECTION SUPPORT =====

  List<Duty> allMemos = [];
  bool isFetchingAll = false;

  /// 🔥 USE UNIQUE INT ID (NOT dutyName)
  Set<String> selectedDutyIds = {};

  void toggleSelection(String dutyId) {
    if (selectedDutyIds.contains(dutyId)) {
      selectedDutyIds.remove(dutyId);
    } else {
      selectedDutyIds.add(dutyId);
    }
    notifyListeners();
  }

  /// ✅ Proper Select All (fetch all records if needed)
  Future<void> selectAll() async {
    /// If totalCount not available yet,
    /// just select currently loaded items
    if (totalCount == 0) {
      selectedDutyIds =
          memos.map((d) => d.dutyId).toSet();
      notifyListeners();
      return;
    }

    /// If full list not fetched yet, fetch all
    if (allMemos.length != totalCount) {
      await fetchAllMemos();
    }

    selectedDutyIds =
        allMemos.map((d) => d.dutyId).toSet();

    notifyListeners();
  }


  void deselectAll() {
    selectedDutyIds.clear();
    notifyListeners();
  }

  bool get isSelectionMode => selectedDutyIds.isNotEmpty;

  /// ✅ Compare with TOTAL records
  // bool get isAllSelected =>
  //     totalCount > 0 &&
  //         selectedDutyIds.length == totalCount;

  bool get isAllSelected {
    final total = allMemos.isNotEmpty
        ? allMemos.length
        : memos.length;

    return total > 0 &&
        selectedDutyIds.length == total;
  }


  /// ✅ Bulk PDF uses full list
  List<Duty> get selectedDuties =>
      allMemos.isNotEmpty
          ? allMemos
          .where((d) => selectedDutyIds.contains(d.dutyId))
          .toList()
          : memos
          .where((d) => selectedDutyIds.contains(d.dutyId))
          .toList();

  /// ===== Fetch All For Selection =====
  Future<void> fetchAllMemos() async {
    if (isFetchingAll) return;

    try {
      isFetchingAll = true;
      notifyListeners();

      final response = await _apiService.getRequest(
        'scheduleMemo.php',
        queryParams: {
          'operation_date': selectedDate,
          'type': 'schedulememo_pdf',
          'all': 'true',
        },
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );

      if (response['status'] == 'success') {
        final dutiesJson = response['duties'] as List<dynamic>?;

        if (dutiesJson != null) {
          allMemos = dutiesJson
              .map((duty) => Duty.fromJson(duty))
              .toList();
        }
      }
    } catch (e) {
      error = e.toString();
    }

    isFetchingAll = false;
    notifyListeners();
  }

  ///selection support end

  Future<void> fetchScheduleMemos({bool loadMore = false}) async {
    if (loadMore && (!hasMore || isLoadingMore)) return;

    if (!loadMore) {
      isLoading = true;
      error = '';
      memos.clear();
      page = 0;
    } else {
      isLoadingMore = true;
    }

    notifyListeners();

    try {
      final response = await _apiService.getRequest(
        'scheduleMemo.php',
        queryParams: {
          'operation_date': selectedDate,
          'type': 'schedulememo',
          'limit': '$limit',
          'page': '${page + 1}', // API expects 1-based page
        },
        includeTokenInQuery: false,
        onSuccess: (data) => data,

      );

      print('📦 Schedule Memo API response: $response');

      if (response['status'] == 'success') {
        final dutiesJson = response['duties'] as List<dynamic>?;

        if (dutiesJson != null) {
          final tempList = dutiesJson.map((duty) {
            try {
              return Duty.fromJson(duty);
            } catch (e) {
              print('❌ Error parsing duty: $e');
              return null;
            }
          }).whereType<Duty>().toList();

          if (loadMore) {
            memos.addAll(tempList);
          } else {
            memos = tempList;

          }

          final pagination = response['pagination'];
          if (pagination != null) {
            totalCount = pagination['total_records'] ?? 0;
            final totalPages = pagination['total_pages'] ?? 1;
            final currentPage = pagination['page'] ?? 1;

            hasMore = currentPage < totalPages;
            page = currentPage;
          } else {
            hasMore = false;
          }
        } else {
          // error = "No duties found in response.";
          memos = [];
          error = "No duties found.";
        }
      } else {
        memos = [];
        error = response['message'] ?? 'Failed to fetch Schedule memos.';
      }

    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    isLoading = false;
    isLoadingMore = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    page = 0;
    hasMore = true;
    totalCount = 0;
    memos.clear();
    allMemos.clear();
    selectedDutyIds.clear();
    await fetchScheduleMemos();
  }
}
