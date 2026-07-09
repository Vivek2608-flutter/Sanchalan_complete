import 'package:flutter/cupertino.dart';
import '../../../../../models/Dashboard/Operations_Model/Reports/DriverMemo/driverMemo_model.dart';
import '../../../../../services/api_service.dart';

class DriverMemoViewModel extends ChangeNotifier {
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
    fetchDriverMemos();
    notifyListeners();
  }

  Future<void> fetchDriverMemos({bool loadMore = false}) async {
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
        'driverMemo.php',
        queryParams: {
          'operation_date': selectedDate,
          'type': 'drivermemo',
          'limit': '$limit',
          'page': '${page + 1}', // API expects 1-based page
        },
        includeTokenInQuery: false,
        onSuccess: (data) => data,

      );

      print('📦 Driver Memo API response: $response');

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
        // error = response['message'] ?? 'Failed to fetch driver memos.';
        memos = [];
        error = response['message'] ?? 'Failed to fetch driver memos.';
      }

    } catch (e) {
      // error = '🚨 Error fetching driver memos: ${e.toString()}';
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
    await fetchDriverMemos();
  }
}
