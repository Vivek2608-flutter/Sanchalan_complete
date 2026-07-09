// import 'dart:convert';
// import 'dart:typed_data';
// import 'dart:io';
// import 'package:crypto/crypto.dart';
// import 'package:encrypt/encrypt.dart' as encrypt;
// import 'package:flutter/material.dart';
// import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
// import '../../../../services/api_service.dart';
//
// class SaveLocationViewModel extends ChangeNotifier {
//   final ApiService apiService;
//   final String encryptionKey;
//   final String endpoint;
//
//   bool isLoading = false;
//   String? errorMessage;
//   bool isSuccess = false;
//
//   SaveLocationViewModel({
//     required this.apiService,
//     required this.encryptionKey,
//     required this.endpoint,
//   });
//
//   Future<void> saveLocation({
//     required LocationModel location,
//     required bool isDatabaseLocation,
//     required String shapeType,
//     double? radius,
//     List<Map<String, double>>? polygonPoints,
//     required String name,
//     required String alias,
//     required String stoppageCode,
//     required String district,
//     required String districtCode,
//     required String stoppageId,
//     required String suffix,
//     LocationModel? parentStoppage,
//     required String towards,
//     required String stoppageDescription,
//     required String infraType,
//     required String wheelchairAccess,
//     required String category,
//     required List<String> selectedLandmarks,
//     required List<File> images,
//     required String type,
//     required String branch,
//     required String company,
//     required String addedBy,
//     String? status,
//     String? approvalStatus,
//     String? surveyStatus,
//     String? agency,
//     int? qa,
//   }) async {
//     isLoading = true;
//     errorMessage = null;
//     isSuccess = false;
//     notifyListeners();
//
//     try {
//       // Prepare payload
//       final Map<String, dynamic> payload = {
//         'name': name,
//         'alias': alias,
//         'stoppage_code': stoppageCode,
//         'district': district,
//         'district_code': districtCode,
//         'stoppage_id': stoppageId,
//         'suffix': suffix,
//         'parent_id': parentStoppage?.id,
//         'latitude': location.latitude,
//         'longitude': location.longitude,
//         'towards_directions': towards,
//         'description': stoppageDescription,
//         'infra_type': infraType,
//         'wheelchair_accessible': wheelchairAccess,
//         'type': type,
//         'branch': branch,
//         'company': company,
//         'added_by': addedBy,
//         'status': status ?? 'Active',
//         'approval_status': approvalStatus ?? 'Pending',
//         'survey_status': surveyStatus ?? 'Pending',
//         'agency': agency ?? 'DTC',
//         'qa': qa ?? 0,
//         'shape_type': shapeType,
//         'radius': radius,
//         'polygon_points': polygonPoints,
//         'landmarks': selectedLandmarks,
//       };
//
//       // Encrypt payload
//       final encryptedData = _encryptData(jsonEncode(payload));
//       final token = await apiService.getToken();
//       if (token == null) throw Exception('No auth token found');
//
//       // Prepare files
//       final List<MapEntry<String, File>> fileEntries = [];
//       for (int i = 0; i < images.length; i++) {
//         fileEntries.add(MapEntry('image_$i', images[i]));
//       }
//
//       // Send request
//       await apiService.sendMultipartDataWithFiles(
//         endpoint: endpoint,
//         token: token,
//         requestBody: {'encrypted_data': encryptedData},
//         files: fileEntries,
//         onSuccess: (data) {
//           isSuccess = true;
//         },
//         onError: (err) {
//           errorMessage = err.toString();
//         },
//       );
//     } catch (e) {
//       errorMessage = e.toString();
//     }
//
//     isLoading = false;
//     notifyListeners();
//   }
//
//   String _encryptData(String plainText) {
//     final keyBytes = utf8.encode(encryptionKey);
//     final iv = encrypt.IV.fromLength(16);
//     final key = encrypt.Key(Uint8List.fromList(sha256.convert(keyBytes).bytes));
//     final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
//     final encrypted = encrypter.encrypt(plainText, iv: iv);
//     return base64Encode(encrypted.bytes);
//   }
// }
///code
// import 'dart:convert';
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:crypto/crypto.dart';
// import 'package:encrypt/encrypt.dart' as encrypt;
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
//
// class SaveLocationViewModel extends ChangeNotifier {
//   final String apiUrl;
//   final String encryptionKey;
//   final String bearerToken; // pass the user token here
//
//   SaveLocationViewModel({
//     required this.apiUrl,
//     required this.encryptionKey,
//     required this.bearerToken,
//   });
//
//   bool isLoading = false;
//   bool isSuccess = false;
//   String? errorMessage;
//
//   Future<void> saveLocation({
//     required LocationModel location,
//     required bool isDatabaseLocation,
//     required String shapeType,
//     double? radius,
//     List<Map<String, double>>? polygonPoints,
//     required String name,
//     required String alias,
//     required String stoppageCode,
//     required String district,
//     required String districtCode,
//     required String stoppageId,
//     required String suffix,
//     LocationModel? parentStoppage,
//     required String towards,
//     required String stoppageDescription,
//     required String infraType,
//     required String wheelchairAccess,
//     required String category,
//     required List<String> selectedLandmarks,
//     required List<File> images,
//     required String type,
//     required String branch,
//     required String company,
//     required String addedBy,
//     String? status,
//     String? approvalStatus,
//     String? surveyStatus,
//     String? agency,
//     int? qa,
//   }) async {
//     isLoading = true;
//     isSuccess = false;
//     errorMessage = null;
//     notifyListeners();
//
//     try {
//       // Prepare payload matching PHP fields
//       final Map<String, dynamic> payload = {
//         'name': name,
//         'type': type,
//         'direction': towards,
//         'radius': radius ?? 0,
//         'branch': branch,
//         'company': company,
//         'added_by': addedBy,
//         'stoppage_code': stoppageCode,
//         'suffix': suffix,
//         'parent_id': parentStoppage?.id,
//         'latitude': location.latitude,
//         'longitude': location.longitude,
//         'district_region': district,
//         'district_code': districtCode,
//         'towards_directions': towards,
//         'nearby_landmarks': selectedLandmarks,
//         'bqs_type': infraType,
//         'wheelchair_accessible': wheelchairAccess,
//         'alias': alias,
//         'shape_type': shapeType,
//         'shape_coordinates': polygonPoints,
//         'images': await _encodeImages(images),
//         'status': status ?? 'Active',
//         'approval_status': approvalStatus ?? 'Pending',
//         'survey_status': surveyStatus ?? 'Pending',
//         'agency': agency ?? 'DTC',
//         'qa': qa ?? 0,
//         'added_dt': DateTime.now().toIso8601String(),
//       };
//
//       // Encrypt payload
//       final encryptedData = _encryptData(jsonEncode(payload));
//
//       // Send POST request
//       final response = await http.post(
//         Uri.parse(apiUrl),
//         headers: {
//           'Content-Type': 'application/x-www-form-urlencoded',
//           'Authorization': 'Bearer $bearerToken',
//         },
//         body: {'encrypted_data': encryptedData},
//       );
//
//       if (response.statusCode == 200) {
//         final res = jsonDecode(response.body);
//         if (res['status'] == 'success') {
//           isSuccess = true;
//         } else {
//           errorMessage = res['message'] ?? 'Unknown API error';
//         }
//       } else {
//         errorMessage = 'HTTP ${response.statusCode}';
//       }
//     } catch (e) {
//       errorMessage = e.toString();
//     }
//
//     isLoading = false;
//     notifyListeners();
//   }
//
//   // Encode images to Base64
//   Future<List<String>> _encodeImages(List<File> images) async {
//     return Future.wait(images.map((img) async {
//       final bytes = await img.readAsBytes();
//       return base64Encode(bytes);
//     }));
//   }
//
//   // AES-256-CBC encryption matching your PHP API
//   String _encryptData(String plainText) {
//     final iv = encrypt.IV.fromUtf8(encryptionKey.substring(0, 16));
//     final key = encrypt.Key(Uint8List.fromList(sha256.convert(utf8.encode(encryptionKey)).bytes));
//     final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
//     final encrypted = encrypter.encrypt(plainText, iv: iv);
//     return base64Encode(encrypted.bytes);
//   }
//
//
// }
///new code working but encryted error
// import 'dart:convert';
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:crypto/crypto.dart';
// import 'package:encrypt/encrypt.dart' as encrypt;
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
//
// class SaveLocationViewModel extends ChangeNotifier {
//   final String apiUrl;
//   final String encryptionKey;
//   final String bearerToken; // pass the user token here
//
//   SaveLocationViewModel({
//     required this.apiUrl,
//     required this.encryptionKey,
//     required this.bearerToken,
//   });
//
//   bool isLoading = false;
//   bool isSuccess = false;
//   String? errorMessage;
//
//
//
//   Future<void> saveLocation({
//     required LocationModel location,
//     required bool isDatabaseLocation,
//     required String shapeType,
//     double? radius,
//     List<Map<String, double>>? polygonPoints,
//     required String name,
//     required String alias,
//     required String stoppageCode,
//     required String district,
//     required String districtCode,
//     required String stoppageId,
//     required String suffix,
//     LocationModel? parentStoppage,
//     required String towards,
//     required String stoppageDescription,
//     required String infraType,
//     required String wheelchairAccess,
//     required String category,
//     required List<String> selectedLandmarks,
//     // required List<File> images,
//     // required String type,
//     // required String branch,
//     // required String company,
//     // required String addedBy,
//     String? status,
//     String? approvalStatus,
//     String? surveyStatus,
//     // String? agency,
//     int? qa,
//     int? infraInput,
//     int? noOfBqs,
//     String? newCode,
//   }) async {
//     isLoading = true;
//     isSuccess = false;
//     errorMessage = null;
//     notifyListeners();
//
//     try {
//
//       final double computedRadius = radius ?? 0.0;
//
//       // --- Handle pair stoppage ---
//       String finalSuffix = suffix.isNotEmpty ? suffix : 'A';
//       String finalName = name.trim();
//       if (parentStoppage != null) {
//         finalSuffix = 'B';
//         finalName = "${parentStoppage.name} $finalSuffix";
//       }
//
// // --- Compute radius from infra input ---
// //       final double computedRadius = (infraInput ?? 0) * 40.0; // meters
//
//
//
//
//
//       // Prepare payload matching PHP fields
//       final Map<String, dynamic> payload = {
//         'name': name,
//         // 'type': type,
//         'direction': towards,
//         'radius': computedRadius,
//         // 'branch': branch,
//         // 'company': company,
//         // 'added_by': addedBy,
//         'stoppage_code': stoppageCode,
//         'stoppage_category': category,
//         'suffix': finalSuffix,
//         'parent_id': parentStoppage?.id,
//         'latitude': location.latitude,
//         'longitude': location.longitude,
//         'district_region': district,
//         'district_code': districtCode,
//         'towards_directions': towards,
//         'nearby_landmarks': selectedLandmarks,
//         'bqs_type': infraType,
//         'wheelchair_accessible': wheelchairAccess,
//         'alias': alias,
//         if (newCode != null) 'new_code': newCode,
//         if (noOfBqs != null) 'no_of_bqs': noOfBqs,
//         'shape_type':shapeType,
//         'shape_coordinates': polygonPoints,
//         //'images': await _encodeImages(images),
//         'status': status ?? 'Active',
//         'approval_status': approvalStatus ?? 'Pending',
//         'survey_status': surveyStatus ?? 'Pending',
//         // 'agency': agency ?? 'DTC',
//         'qa': qa ?? 0,
//         'added_dt': DateTime.now().toIso8601String(),
//       };
//
//
//       print(payload);
//       // Encrypt payload correctly
//       // final encryptedData = _encryptData(payload);
//
//       final encryptedData = encryptPayload(payload, "dtcBusStopSecureKey2025abcd@#123");
//
//       // Send POST request
//       final response = await http.post(
//         Uri.parse(apiUrl),
//         headers: {
//           'Content-Type': 'application/x-www-form-urlencoded',
//           'Authorization': 'Bearer $bearerToken',
//         },
//         body: {'encrypted_data': encryptedData}, // <--- form-data key-value
//       );
//
//     print(encryptedData);
//       if (response.statusCode == 200) {
//         final res = jsonDecode(response.body);
//         if (res['status'] == 'success') {
//           isSuccess = true;
//         } else {
//           errorMessage = res['message'] ?? 'Unknown API error';
//         }
//       } else {
//         errorMessage = 'HTTP ${response.statusCode}';
//       }
//     } catch (e) {
//       errorMessage = e.toString();
//     }
//
//     isLoading = false;
//     notifyListeners();
//   }
//
//
//
//
//
//   // Encode images to Base64
//   Future<List<String>> _encodeImages(List<File> images) async {
//     return Future.wait(images.map((img) async {
//       final bytes = await img.readAsBytes();
//       final base64Str = base64Encode(bytes);
//       print("Encoded image: ${base64Str.substring(0, 100)}...");
//       return base64Encode(bytes);
//     }));
//   }
//
//   // Encrypt payload for PHP API
//   String encryptPayload(Map<String, dynamic> payload, String encryptionKey) {
//     // Convert payload to JSON bytes
//     List<int> plainBytes = utf8.encode(jsonEncode(payload));
//
//     // Key: 32 bytes raw
//     final key = encrypt.Key(Uint8List.fromList(utf8.encode(encryptionKey)));
//
//     // IV: first 16 bytes of SHA256 of key
//     final ivBytes = sha256.convert(utf8.encode(encryptionKey)).bytes.sublist(0, 16);
//     final iv = encrypt.IV(Uint8List.fromList(ivBytes));
//
//     // AES-256-CBC with NO padding (we apply PKCS7 manually)
//     final encrypter = encrypt.Encrypter(
//       encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: null),
//     );
//
//     // Apply PKCS7 padding manually
//     List<int> paddedBytes = _pkcs7Pad(plainBytes, 16);
//
//     final encrypted = encrypter.encryptBytes(paddedBytes, iv: iv);
//
//     // Return Base64 string (send as form-data)
//     return base64Encode(encrypted.bytes);
//   }
//
// // PKCS7 padding
//   List<int> _pkcs7Pad(List<int> data, int blockSize) {
//     int pad = blockSize - (data.length % blockSize);
//     return List<int>.from(data)..addAll(List.filled(pad, pad));
//   }
//
//
// }

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
import '../../../../services/api_service.dart';

class SaveLocationViewModel extends ChangeNotifier {
  bool isLoading = false;
  bool isSuccess = false;
  String? errorMessage;


  Future<void> saveLocation({
    required LocationModel location,
    required bool isDatabaseLocation,
    required String shapeType,
    double? radius,
    List<Map<String, double>>? polygonPoints,
    required String name,
    required String alias,
    required String stoppageCode,
    required String district,
    required String districtCode,
    required String StateCode,
    required String sublocalityName,
    required String stoppageId,
    required String suffix,
    LocationModel? parentStoppage,
    required String towards,
    required String stoppageDescription,
    required String infraType,
    required String wheelchairAccess,
    required String category,
    required List<String> selectedLandmarks,
    String? status,
    String? approvalStatus,
    String? surveyStatus,
    int? qa,
    int? infraInput,
    int? noOfBqs,
    String? newCode,
    List<File>? images,
  }) async {
    isLoading = true;
    isSuccess = false;
    errorMessage = null;
    notifyListeners();

    try {

      final double computedRadius = radius ?? 40.0;
      String finalSuffix = suffix.isNotEmpty ? suffix : 'A';
      // String finalName = name.trim();
      // if (parentStoppage != null) {
      //   finalSuffix = 'B';
      //   finalName = "${parentStoppage.name} $finalSuffix";
      // }

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken') ?? '';

      if (token.isEmpty) {
        errorMessage = "Missing auth token";
        notifyListeners();
        return;
      }

      final Map<String, dynamic> requestBody = {
        'name': name,
        'direction': '',
        'radius': computedRadius,
        'stoppage_code': stoppageCode,
        'stoppage_category': category,
        'suffix': suffix,
        'parent_id': parentStoppage?.id ?? '',
        'latitude': location.latitude,
        'longitude': location.longitude,
        'district_region': district,
        'district_code': districtCode,
        'state_code': StateCode,
        'sublocality': sublocalityName,
        'towards_directions': towards,
        'nearby_landmarks': selectedLandmarks.join(', '),
        'bqs_type': infraType,
        'stoppage_description' : stoppageDescription,
        'wheelchair_accessible': wheelchairAccess,
        'alias': alias,
        if (newCode != null) 'new_code': newCode,
        if (noOfBqs != null) 'no_of_bqs': noOfBqs.toString() ?? 1,
        'shape_type': shapeType,
        'shape_coordinates': jsonEncode(polygonPoints ?? []),
        'status': status ?? 'InActive',
        'approval_status': approvalStatus ?? 'Pending',
        'survey_status': surveyStatus ?? 'Surveyed',
        'qa': qa?.toString() ?? '0',
        'added_dt': DateTime.now().toIso8601String(),
      };

      final List<MapEntry<String, File>> fileEntries = [];
      if (images != null && images.isNotEmpty) {
        for (int i = 0; i < images.length; i++) {
          fileEntries.add(MapEntry("images[$i]", images[i])); // ✅ unique key for each file
        }
      }

      final apiService = ApiService();
      await apiService.sendMultipartDataWithFiles(
        endpoint: "stoppage_planNew.php",
        token: token,
        requestBody: requestBody,
        files: fileEntries,
        onSuccess: (data) {
          if (data['status'] == 'success') {
            isSuccess = true;
            errorMessage = null;
          } else {
            isSuccess = false;
            errorMessage = data['message'] ?? 'Unknown error';
          }
          notifyListeners();
        },
        onError: (err) {
          isSuccess = false;
          // errorMessage = err.toString();
          // notifyListeners();
          // Check if err is Map (API returned JSON), extract 'message'
          if (err is Map && err.containsKey('message')) {
            errorMessage = err['message'];
          }
          // Else if err is String (e.g., DioException), use the message
          else if (err is String) {
            errorMessage = err;
          }
          // Fallback
          else {
            errorMessage = 'Unknown error';
          }
          notifyListeners();

        },
      );
    } catch (e) {
      isSuccess = false;
      errorMessage = e.toString();
      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }




  ///update part

  Future<void> updateLocation({
    required LocationModel location,
    required int stoppageId,
    required String name,
    required String alias,
    required String stoppageCode,
    required String district,
    required String districtCode,
    required String stateCode,
    required String suffix,
    required String towards,
    required String stoppageDescription,
    required String infraType,
    required String wheelchairAccess,
    required String category,
    List<String>? selectedLandmarks, // <- make nullable
    double? radius,
    double? latitude,
    double? longitude,
    List<Map<String, double>>? polygonPoints,
    int? noOfBqs,
    List<File>? images,
  }) async {
    isLoading = true;
    isSuccess = false;
    errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken') ?? '';

      if (token.isEmpty) {
        errorMessage = "Missing auth token";
        notifyListeners();
        return;
      }




      final Map<String, dynamic> requestBody = {
        'id': stoppageId,
        'name': name,
        'alias': alias,
        'latitude': latitude ?? location.latitude,
        'longitude': longitude ?? location.longitude,
        'stoppage_code': stoppageCode,
        'district_region': district,
        'district_code': districtCode,
        'state_code': stateCode,
        'suffix': suffix,
        'towards_directions': towards,
        'stoppage_description': stoppageDescription,
        'bqs_type': infraType,
        'wheelchair_accessible': wheelchairAccess,
        'stoppage_category': category,
        'radius': radius?.toString() ?? location.radius.toString(),
        'shape_coordinates': jsonEncode(polygonPoints ?? []),
        if (selectedLandmarks != null && selectedLandmarks.isNotEmpty)
          'nearby_landmarks': selectedLandmarks.join(', '),
        if (infraType == 'BQS' && noOfBqs != null) 'no_of_bqs': noOfBqs.toString(),
      };

      // Attach files if any
      final List<MapEntry<String, File>> fileEntries = [];
      if (images != null && images.isNotEmpty) {
        for (int i = 0; i < images.length; i++) {
          fileEntries.add(MapEntry("images[$i]", images[i]));
        }
      }

      final apiService = ApiService();
      await apiService.sendMultipartDataWithFiles(
        endpoint: "stoppage_planNew.php",
        token: token,
        requestBody: requestBody,
        files: fileEntries,
        onSuccess: (data) {
          if (data['status'] == 'success') {
            isSuccess = true;
            errorMessage = null;
          } else {
            isSuccess = false;
            errorMessage = data['message'] ?? 'Unknown error';
          }
          notifyListeners();
        },
        onError: (err) {
          isSuccess = false;
          if (err is Map && err.containsKey('message')) {
            errorMessage = err['message'];
          } else if (err is String) {
            errorMessage = err;
          } else {
            errorMessage = 'Unknown error';
          }
          notifyListeners();
        },
      );
    } catch (e) {
      isSuccess = false;
      errorMessage = e.toString();
      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

}

