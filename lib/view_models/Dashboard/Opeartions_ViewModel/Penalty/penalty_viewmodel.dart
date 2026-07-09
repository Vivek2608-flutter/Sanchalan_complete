import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../models/Dashboard/Operations_Model/Penalty/penalty_model.dart';
import '../../../../services/api_service.dart';


class PenaltyViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;
  List<PenaltyPoint> penalties = [];
  bool isLoading = false;
  String error = '';
  String type = 'all';
  // String type = 'all';
  String searchQuery = '';
  // String selectedDate = DateTime.now().toIso8601String().split('T').first;

  // 🆕 Date range selection
  DateTimeRange selectedDateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );


  void updateType(String newType) {
    type = newType;
    fetchPenalties();
  }

  // void updateDate(String date) {
  //   selectedDate = date;
  //   fetchPenalties();
  // }

  void updateDateRange(DateTimeRange range) {
    selectedDateRange = range;
    fetchPenalties();
  }



  void updateSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void loadMore() {
    // Append additional pagination or logic if you want
    fetchPenalties(); // or load from page 2, 3, etc.
  }

  String? selectedStatusFilter;

  void updateStatusFilter(String? status) {
    selectedStatusFilter = status;
    notifyListeners();
  }


  // 🔹 ADD HERE ⬇️
  int get project {
    if (penalties.isEmpty) return 0;
    return penalties.first.project ?? 0;
  }

  bool get isProject1 => project == 1;
  bool get isProject2Plus => project >= 2;

// 🔹 Computed counts ⬇️
  int get totalPenalty {
    if (!isProject1) return 0;
    return penalties
        .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'penalty')
        .length;
  }

  int get totalClosed {
    if (!isProject2Plus) return 0;
    return penalties
        .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'closed')
        .length;
  }

  int get totalIgnore => penalties
      .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'ignore')
      .length;

  int get totalOpen => penalties
      .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'open')
      .length;

  // int get totalPenalty => penalties
  //     .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'penalty' && e.project != 2)
  //     .length;
  //
  // int get totalClosed => penalties
  //     .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'closed' && e.project != 1)
  //     .length;
  //
  // int get totalIgnore => penalties
  //     .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'ignore').length; // Ignore/show all projects
  // int get totalOpen => penalties
  //     .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'open').length;   // Open/show all projects


//======================Penalty endpoint api Lists fines and penalties for staff==========================
  Future<void> fetchPenalties() async {
    isLoading = true;
    error = '';
    notifyListeners();

    try {
      final response = await _apiService.getRequest(
        'getPenalty.php',
        queryParams: {
          'type': type,
          // 'operation_date': selectedDate,
          'from_date': selectedDateRange.start.toIso8601String().split('T').first,
          'to_date': selectedDateRange.end.toIso8601String().split('T').first,
        },
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );

      print('API response: $response');

      List<PenaltyPoint> tempPenalties = [];

      if (type == 'all') {
        final List<dynamic> infractionList = response['infraction_points'] ?? [];
        final List<dynamic> deductionList = response['deduction_points'] ?? [];
        final List<dynamic> autoList = response['auto_infraction'] ?? [];

        // 🧾 Print each type under 'all'
        print('📌 Infraction Points: ${infractionList.length}');
        print('📌 Deduction Points: ${deductionList.length}');
        print('📌 Auto Points: ${autoList.length}');

        tempPenalties = [
          ...infractionList.map((item) => PenaltyPoint.fromJson(item)..recordType = 'infraction'),
          ...deductionList.map((item) => PenaltyPoint.fromJson(item)..recordType = 'deduction'),
          // ...autoList.map((item) => PenaltyPoint.fromJson(item)..recordType = 'auto'),
        ];
      } else if(type == 'auto'){

        final List<dynamic> autoList = response['auto_infraction'] ?? [];

        print('📌 Auto Points (only): ${autoList.length}');

        tempPenalties = autoList
            .map((item) => PenaltyPoint.fromJson(item)..recordType = 'auto')
            .toList();

      }
      else {
        final List<dynamic> rawList = response['${type}_points'] ?? [];

        print(' $type Points: ${rawList.length}');

        tempPenalties = rawList.map((item) => PenaltyPoint.fromJson(item)..recordType = type).toList();
      }

      // Apply search filter
      if (searchQuery.isNotEmpty) {
        tempPenalties = tempPenalties
            .where((item) => item.vehicle.toLowerCase().contains(searchQuery.toLowerCase()))
            .toList();
      }

      penalties = tempPenalties;
    } catch (e) {
      // error = e.toString();
      error = e.toString().replaceFirst('Exception: ', '');
    }

    isLoading = false;
    notifyListeners();
  }

  //====================Penalty details api endpoint Closes a penalty with evidence (Multipart)=========================
  Future<void> submitPenalty({
    required int id,
    required int project,
    String action = 'Closed',
    String closingRemark = '',
    File? closingDoc,
    DateTime? closingDateTime,
    VoidCallback? onSuccess,
    Function(String)? onError,
  }) async {
    // ✅ Double API call prevent
    if (_isSubmitting) return;

    _isSubmitting = true;
    isLoading = true;
    error = '';
    notifyListeners();

    try {
      final token = await _apiService.getToken();

      if (token == null) {
        throw Exception('Token is missing.');
      }

      // ✅ Closing date validation
      if (closingDateTime != null) {
        final minAllowed =
        DateTime.now().subtract(const Duration(days: 3));

        if (closingDateTime.isBefore(minAllowed)) {
          throw Exception(
            'Closing date cannot be older than 72 hours (3 days).',
          );
        }
      }

      // ✅ Request Body
      final Map<String, dynamic> requestBody = {
        'id': id,
        'type': 'infraction',
        'project': project,
        'action': action,
        'closing_remark': closingRemark,
        'closing_date': DateFormat(
          'yyyy-MM-dd HH:mm:ss',
        ).format(
          closingDateTime ?? DateTime.now(),
        ),
      };

      debugPrint('REQUEST BODY => $requestBody');

      // ✅ Files
      final files = <MapEntry<String, File>>[];

      if (closingDoc != null) {
        files.add(
          MapEntry(
            'closing_doc',
            closingDoc,
          ),
        );
      }

      // ✅ API Call
      await _apiService.sendMultipartDataWithFiles(
        endpoint: 'addPenaltynew.php',
        token: token,
        requestBody: requestBody,
        files: files,

        onSuccess: (response) async {
          debugPrint(
            '✅ Penalty submitted: $response',
          );

          await fetchPenalties();

          onSuccess?.call();
        },

        onError: (message) {
          error = message;
          onError?.call(message);
          notifyListeners();
        },
      );
    } catch (e) {
      final message = e
          .toString()
          .replaceFirst('Exception: ', '');

      error = message;
      onError?.call(message);
    } finally {
      // ✅ Always execute
      isLoading = false;
      _isSubmitting = false;
      notifyListeners();
    }
  }
// Future<void> submitPenalty({
  //   required int id,
  //   required int project,
  //   String action = 'Closed',
  //   String closingRemark = '',
  //   File? closingDoc,
  //   DateTime? closingDateTime,
  //   VoidCallback? onSuccess,
  //   Function(String)? onError,
  // }) async {
  //   // Double click se multiple request rokne ke liye
  //   if (_isSubmitting) return;
  //   _isSubmitting = true;
  //   isLoading = true;
  //   error = '';
  //   notifyListeners();
  //
  //   try {
  //     final token = await _apiService.getToken();
  //     if (token == null) {
  //       throw Exception("Token is missing.");
  //     }
  //
  //     // Validation
  //     if (closingDateTime != null) {
  //       final minAllowed =
  //       DateTime.now().subtract(const Duration(days: 3));
  //
  //       if (closingDateTime.isBefore(minAllowed)) {
  //         const message =
  //             'Closing date cannot be older than 72 hours (3 days).';
  //
  //         error = message;
  //         _isSubmitting = false;
  //         isLoading = false;
  //         onError?.call(message);
  //         notifyListeners();
  //         return;
  //       }
  //     }
  //
  //     final Map<String, dynamic> requestBody = {
  //       'id': id,
  //       'type': 'infraction',
  //       'project': project,
  //       'action': action,
  //       'closing_remark': closingRemark,
  //       'closing_date': DateFormat(
  //         'yyyy-MM-dd HH:mm:ss',
  //       ).format(
  //         closingDateTime ?? DateTime.now(),
  //       ),
  //     };
  //
  //     print('REQUEST BODY => $requestBody');
  //
  //     final files = <MapEntry<String, File>>[];
  //
  //     if (closingDoc != null) {
  //       files.add(
  //         MapEntry(
  //           'closing_doc',
  //           closingDoc,
  //         ),
  //       );
  //     }
  //
  //     await _apiService.sendMultipartDataWithFiles(
  //       endpoint: 'addPenaltynew.php',
  //       token: token,
  //       requestBody: requestBody,
  //       files: files,
  //
  //       onSuccess: (response) async {
  //         print(
  //           "Penalty submitted: $response",
  //         );
  //
  //         // Latest data lekar aao
  //         await fetchPenalties();
  //         onSuccess?.call();
  //
  //         _isSubmitting = false;
  //         isLoading = false;
  //         notifyListeners();
  //       },
  //
  //       onError: (message) {
  //         error = message;
  //         _isSubmitting = false;
  //         isLoading = false;
  //         onError?.call(message);
  //         notifyListeners();
  //       },
  //     );
  //   } catch (e) {
  //     final message =
  //     e.toString().replaceFirst(
  //       'Exception: ',
  //       '',
  //     );
  //
  //     error = message;
  //     _isSubmitting = false;
  //     isLoading = false;
  //
  //     onError?.call(message);
  //     notifyListeners();
  //   }
  // }


}
