import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../models/Dashboard/Operations_Model/Penalty/penalty_model.dart';
import '../../../../services/api_service.dart';


class PenaltyViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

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

// Computed counts
//   int get totalPenalty => penalties.where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'penalty').length;
//   int get totalClosed => penalties.where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'closed').length;
//   int get totalIgnore => penalties.where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'ignore').length;
//   int get totalOpen => penalties.where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'open').length;

  int get totalPenalty => penalties
      .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'penalty' && e.project != 2)
      .length;

  int get totalClosed => penalties
      .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'closed' && e.project != 1)
      .length;

  int get totalIgnore => penalties
      .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'ignore').length; // Ignore/show all projects
  int get totalOpen => penalties
      .where((e) => (e.penaltyStatus?.toLowerCase() ?? '') == 'open').length;   // Open/show all projects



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
        includeTokenInQuery: true,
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

        print('📌 $type Points: ${rawList.length}');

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
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> submitPenalty({
    required int id,
    required int project, // 1 or 2
    String action = 'Closed',
    String closingRemark = '',
    File? closingDoc, // Optional file
    String? closingDate,
    VoidCallback? onSuccess,
    Function(String)? onError,
  }) async {
    isLoading = true;
    error = '';
    notifyListeners();

    try {
      final token = await _apiService.getToken();
      if (token == null) throw Exception("Token is missing.");

      // 🔧 Build base body
      final Map<String, dynamic> requestBody = {
        'id': id,
        'type': 'infraction',
        'project': project,
        'action': action,
      };

      // 🎯 Always add closing fields (if empty, still send)
      requestBody.addAll({
        'closing_remark': closingRemark,
        'closing_date': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      });

      // 🔗 Build file list (even if empty)
      final files = <MapEntry<String, File>>[];
      if (closingDoc != null) {
        files.add(MapEntry('closing_doc', closingDoc));
      }

      // 📡 Send as multipart for both projects
      await _apiService.sendMultipartDataWithFiles(
        endpoint: 'addPenalty.php',
        token: token,
        requestBody: requestBody,
        files: files,
        onSuccess: (response) {
          debugPrint("✅ Penalty submitted: $response");
          onSuccess?.call();
          fetchPenalties();
        },
        onError: (e) {
          error = e.toString();
          onError?.call(error);
          notifyListeners();
        },
      );
    } catch (e) {
      error = e.toString();
      onError?.call(error);
    }

    isLoading = false;
    notifyListeners();
  }




}
