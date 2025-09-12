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

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';

class SaveLocationViewModel extends ChangeNotifier {
  final String apiUrl;
  final String encryptionKey;
  final String bearerToken; // pass the user token here

  SaveLocationViewModel({
    required this.apiUrl,
    required this.encryptionKey,
    required this.bearerToken,
  });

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
    required String stoppageId,
    required String suffix,
    LocationModel? parentStoppage,
    required String towards,
    required String stoppageDescription,
    required String infraType,
    required String wheelchairAccess,
    required String category,
    required List<String> selectedLandmarks,
    // required List<File> images,
    required String type,
    required String branch,
    required String company,
    required String addedBy,
    String? status,
    String? approvalStatus,
    String? surveyStatus,
    String? agency,
    int? qa,
  }) async {
    isLoading = true;
    isSuccess = false;
    errorMessage = null;
    notifyListeners();

    try {
      // Prepare payload matching PHP fields
      final Map<String, dynamic> payload = {
        'name': name,
        'type': type,
        'direction': towards,
        'radius': radius ?? 0,
        'branch': branch,
        'company': company,
        'added_by': addedBy,
        'stoppage_code': stoppageCode,
        'suffix': suffix,
        'parent_id': parentStoppage?.id,
        'latitude': location.latitude,
        'longitude': location.longitude,
        'district_region': district,
        'district_code': districtCode,
        'towards_directions': towards,
        'nearby_landmarks': selectedLandmarks,
        'bqs_type': infraType,
        'wheelchair_accessible': wheelchairAccess,
        'alias': alias,
        'shape_type': shapeType,
        'shape_coordinates': polygonPoints,
        // 'images': await _encodeImages(images),
        'status': status ?? 'Active',
        'approval_status': approvalStatus ?? 'Pending',
        'survey_status': surveyStatus ?? 'Pending',
        'agency': agency ?? 'DTC',
        'qa': qa ?? 0,
        'added_dt': DateTime.now().toIso8601String(),
      };

      // Encrypt payload correctly
      // final encryptedData = _encryptData(payload);

      final encryptedData = encryptPayload(payload, "dtcBusStopSecureKey2025abcd@#123");

      // Send POST request
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Bearer $bearerToken',
        },
        body: {'encrypted_data': encryptedData}, // <--- form-data key-value
      );

    print(encryptedData);
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        if (res['status'] == 'success') {
          isSuccess = true;
        } else {
          errorMessage = res['message'] ?? 'Unknown API error';
        }
      } else {
        errorMessage = 'HTTP ${response.statusCode}';
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  // Encode images to Base64
  Future<List<String>> _encodeImages(List<File> images) async {
    return Future.wait(images.map((img) async {
      final bytes = await img.readAsBytes();
      return base64Encode(bytes);
    }));
  }

  // Encrypt payload for PHP API
  String encryptPayload(Map<String, dynamic> payload, String encryptionKey) {
    // Convert payload to JSON bytes
    List<int> plainBytes = utf8.encode(jsonEncode(payload));

    // Key: 32 bytes raw
    final key = encrypt.Key(Uint8List.fromList(utf8.encode(encryptionKey)));

    // IV: first 16 bytes of SHA256 of key
    final ivBytes = sha256.convert(utf8.encode(encryptionKey)).bytes.sublist(0, 16);
    final iv = encrypt.IV(Uint8List.fromList(ivBytes));

    // AES-256-CBC with NO padding (we apply PKCS7 manually)
    final encrypter = encrypt.Encrypter(
      encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: null),
    );

    // Apply PKCS7 padding manually
    List<int> paddedBytes = _pkcs7Pad(plainBytes, 16);

    final encrypted = encrypter.encryptBytes(paddedBytes, iv: iv);

    // Return Base64 string (send as form-data)
    return base64Encode(encrypted.bytes);
  }

// PKCS7 padding
  List<int> _pkcs7Pad(List<int> data, int blockSize) {
    int pad = blockSize - (data.length % blockSize);
    return List<int>.from(data)..addAll(List.filled(pad, pad));
  }


}
