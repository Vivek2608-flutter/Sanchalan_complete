// import 'dart:convert';
// import 'dart:io';
// import 'dart:math';
// import 'package:dio/dio.dart';
// import 'package:dio/io.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../Utils/constants.dart';
// import '../Utils/crypto_helper.dart';
//
// class AuthenticationService {
//
//   Future<Map<String, dynamic>> login(
//       String id, String password, String deviceId) async {
//     try {
//       /// Prepare plain body
//       final plainBody = jsonEncode({
//         'user_email': id,
//         'password': password,
//         'device_id': deviceId,
//         'token': '',
//       });
//
//       print("Raw Body Before Encryption: $plainBody");
//
//       /// Generate AES Key + IV
//       final key = CryptoHelper.generateAESKey();
//       final iv = CryptoHelper.generateIV();
//
//       /// Encrypt payload
//       final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);
//
//       print("Encrypted Payload (Base64): $encryptedPayload");
//
//       /// Secure packet same as old API
//       final secureData = {
//         "payload": encryptedPayload,
//         "key": base64Encode(key),
//         "iv": base64Encode(iv),
//       };
//
//       print("📦 Final Data Sent To Server:");
//       print(jsonEncode(secureData));
//
//       final dio = Dio();
//
//       (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
//           (client) {
//         client.badCertificateCallback =
//             (X509Certificate cert, String host, int port) => false;
//         return client;
//       };
//
//       /// 🔥 HITS NEW API BUT WITH ENCRYPTED BODY
//       final response = await dio.post(
//         '${AppConstants.baseUrl}/loginNew1.php',
//         data: secureData,
//         options: Options(
//           headers: {
//             'Accept': 'application/json',
//             'Content-Type': 'application/json',
//           },
//           validateStatus: (status) => true,
//         ),
//       );
//
//       print('Login API Response: ${response.data}');
//
//       final Map<String, dynamic> data =
//       response.data is String ? jsonDecode(response.data) : response.data;
//
//       print("Decoded Response: $data");
//
//       /// ==========================
//       /// KEEPING YOUR EXISTING LOGIC
//       /// ==========================
//       // Handle API responses
//       final status = data['status'] ?? response.statusCode;
//       switch (status){
//       // switch (response.statusCode) {
//         case 200:
//           final token = data['token'];
//           print('✅ Token from server: $token');
//           final username = data['user'];
//           final depotName = data['depot_name'];
//           final permissions = data['permissions'] ?? [];
//           final email = data['user_email'] ?? id;
//           final appAccess = (data['app_access'] ?? 0).toString();
//
//           // if (token != null) {
//           if (token != null && token.isNotEmpty) {
//             final prefs = await SharedPreferences.getInstance();
//             await prefs.setString('authToken', token);
//             await prefs.setString('user', username ?? 'Unknown User');
//             await prefs.setString('depot_name', depotName ?? 'Unknown Depot');
//             await prefs.setString('permissions', json.encode(permissions));
//             await prefs.setString('user_email', email);
//             await prefs.setString('device_id', deviceId);
//             await prefs.setBool('isLoggedIn', true);
//
//             // return {
//             //   'success': true,
//             //   'token': token,
//             //   'permissions': permissions,
//             //   'email': email,
//             //   'app_access': appAccess,
//             //   'device_mismatch': data['device_mismatch'] ?? false,
//             //   'force_logout': data['force_logout'] ?? false,
//             //   'message': data['message'] ?? 'Login successful',
//             // };
//             return {
//               'success': true,
//               'token': token,
//               'permissions': permissions,
//               'email': email,
//               'app_access': appAccess,
//
//               'message': data['message'],
//               'status': data['status'],
//               'support_email': data['support_email'],
//
//               'device_mismatch': data['device_mismatch'] ?? false,
//               'force_logout': data['force_logout'] ?? false,
//             };
//             // return {
//             //   'valid': true,
//             //   'token': data['token'] ?? '',
//             //   'device_mismatch': data['device_mismatch'] ?? false,
//             //   'force_logout': data['force_logout'] ?? false,
//             //   'message': data['message'] ?? 'Access is still valid.'
//             // };
//           }
//
//           // return {'success': false, 'message': 'Token missing in response'};
//           else {
//             // Always return if token is missing
//             return {'success': false, 'message': 'Token missing in response'};
//           }
//
//         case 400:
//           return {
//             'success': false,
//             'message': data['message'],
//             'status': data['status'],
//           };
//           // return {
//           //   'success': false,
//           //   'message': data['message'] ?? 'Bad request. Check input.'
//           // };
//
//         // case 401:
//         //   return {
//         //     'valid': false,
//         //     'device_mismatch': false,
//         //     'force_logout': data['force_logout'] ?? true,
//         //     'message': data['message'] ?? 'Invalid token.'
//         //   };
//         case 401:
//           return {
//             'success': false,
//             'valid': false,
//
//             'message': data['message'],
//             'attempts_left': data['attempts_left'],
//             'support_email': data['support_email'],
//             'status': data['status'],
//             'device_mismatch': false,
//             'force_logout': data['force_logout'] ?? false,
//           };
//           // return {
//           //   'success': false,
//           //   'valid': false,
//           //   'device_mismatch': false,
//           //   'force_logout': data['force_logout'] ?? true,
//           //   'message': data['message'] ?? 'Invalid token.',
//           //   'attempts_left': data['attempts_left'],
//           // };
//
//         case 403:
//         // ✅ Token temporarily save karo taaki device verification ke baad use ho sake
//           if (data['token'] != null && data['token'].toString().isNotEmpty) {
//             final prefs = await SharedPreferences.getInstance();
//             await prefs.setString('authToken', data['token'].toString());
//             await prefs.setString('user_email', id);
//             await prefs.setString('device_id', deviceId);
//           }
//           // return {
//           //   'valid': false,
//           //   'device_mismatch': data['device_mismatch'] ?? false,
//           //   'force_logout': data['force_logout'] ?? false,
//           //   'message': data['message'] ?? 'Access denied.'
//           // };
//         return {
//           // Backend Driven Fields
//       'success': false,
//       'message': data['message'],
//       'attempts_left': data['attempts_left'],
//       'support_email': data['support_email'],
//       'status': data['status'],
//
//       // Existing Fields
//       'device_mismatch': data['device_mismatch'] ?? false,
//       'force_logout': data['force_logout'] ?? false,
//       'app_access': data['app_access']?.toString() ?? '0',
//       };
//
//         case 404:
//           return {
//             'success': false,
//             'message': data['message'] ?? 'User not found',
//             'status': data['status'],
//           };
//           //return {'success': false, 'message': 'User not found'};
//
//         case 500:
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Server error',
//             'status': data['status'],
//           };
//           //return {'success': false, 'message': 'Server error'};
//
//         default:
//           return {
//             'success': false,
//             'message': 'Unexpected error: ${response.statusCode}'
//           };
//       }
//     } catch (e) {
//       print("Error during login: $e");
//
//       final isNetworkError = e.toString().contains('SocketException') ||
//           e.toString().contains('TimeoutException') ||
//           e.toString().contains('HandshakeException');
//
//       return {
//         'success': false,
//         'network_error': isNetworkError,
//         'message': isNetworkError
//             ? "Network error"
//             : "Unexpected error",
//       };
//     }
//   }
//
//
//   Future<String?> getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('authToken');
//   }
//
//
//   // Check if the user is authenticated by checking the token validity
//   Future<bool> checkAuthentication() async {
//     final token = await getToken();
//     if (token == null) {
//       print('No token found. User is not authenticated.');
//       return false;
//     }
//
//     final url = Uri.parse('${AppConstants.baseUrl}/auth_status.php');
//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return data['isAuthenticated'] ?? false;
//       } else {
//         print('Authentication check failed: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Error checking authentication: $e');
//     }
//
//     return false; // Return false if any error occurs
//   }
//
//   // Fetch user details (e.g., username, depot name) from the backend
//   Future<Map<String, String>?> fetchUserDetails() async {
//     final token = await getToken();
//     if (token == null) {
//       print('No token found. Unable to fetch user details.');
//       return null;
//     }
//
//     final url = Uri.parse('${AppConstants.baseUrl}/user-details');
//
//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return {
//           'username': data['user'] ?? 'Unknown User',
//           'depotName': data['depot_name'] ?? 'Unknown Depot',
//         };
//       } else {
//         print('Failed to fetch user details: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Error fetching user details: $e');
//     }
//
//     return null; // Return null if fetching user details fails
//   }
//
//
//   // Future<Map<String, dynamic>?> validateAccess(String email, String token, String deviceId) async {
//   //   final dio = Dio();
//   //   final url = '${AppConstants.baseUrl}/loginNew.php';
//   //
//   //   try {
//   //     /// Prepare plain request
//   //     final plainBody = jsonEncode({
//   //       'user_email': email,
//   //       'token': token,
//   //       'device_id': deviceId,
//   //     });
//   //
//   //     print("validateAccess → Raw Body: $plainBody");
//   //
//   //     /// AES Key + IV
//   //     final key = CryptoHelper.generateAESKey();
//   //     final iv = CryptoHelper.generateIV();
//   //
//   //     /// Encrypt payload
//   //     final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);
//   //
//   //     final secureData = {
//   //       "payload": encryptedPayload,
//   //       "key": base64Encode(key),
//   //       "iv": base64Encode(iv),
//   //     };
//   //
//   //     print("validateAccess → Final Sent Data: $secureData");
//   //
//   //     final response = await dio.post(
//   //       url,
//   //       data: secureData,
//   //       options: Options(
//   //         headers: {
//   //           'Accept': 'application/json',
//   //           'Content-Type': 'application/json',
//   //         },
//   //         validateStatus: (status) => true, // handle manually
//   //       ),
//   //     );
//   //
//   //     final data = response.data is String
//   //         ? jsonDecode(response.data)
//   //         : response.data;
//   //
//   //     print('validateAccess response: $data');
//   //
//   //     switch (response.statusCode) {
//   //       case 200:
//   //         return {
//   //           'valid': true,
//   //           'token': data['token'],         // ← token return karo
//   //           'device_mismatch': data['device_mismatch'] ?? false,
//   //           'message': data['message'] ?? 'Access is still valid.'
//   //         };
//   //         // return {
//   //         //   'valid': true,
//   //         //   'device_mismatch': data['device_mismatch'] ?? false,
//   //         //   'message': data['message'] ?? 'Access is still valid.'
//   //         // };
//   //
//   //       case 403:
//   //         return {
//   //           'valid': false,
//   //           'device_mismatch': data['device_mismatch'] ?? false,
//   //           'message': data['message'] ?? 'Access denied.'
//   //         };
//   //
//   //       case 401:
//   //         return {
//   //           'valid': false,
//   //           'device_mismatch': false,
//   //           'message': data['message'] ?? 'Invalid token.'
//   //         };
//   //
//   //       default:
//   //         return {
//   //           'valid': false,
//   //           'device_mismatch': false,
//   //           'message': 'Unexpected error: ${response.statusCode}'
//   //         };
//   //     }
//   //   } catch (e) {
//   //     print('validateAccess error: $e');
//   //
//   //     // Network issue — DO NOT logout user
//   //     return null;
//   //   }
//   // }
//   Future<Map<String, dynamic>?> validateAccess(
//       String email, String token, String deviceId) async {
//     final dio = Dio();
//     final url = '${AppConstants.baseUrl}/loginNew1.php';
//
//     try {
//       final plainBody = jsonEncode({
//         'user_email': email,
//         'token': token,
//         'device_id': deviceId,
//       });
//
//       print("validateAccess email = $email");
//       print("validateAccess token = $token");
//       print("validateAccess deviceId = $deviceId");
//
//       final key = CryptoHelper.generateAESKey();
//       final iv = CryptoHelper.generateIV();
//
//       final encryptedPayload =
//       CryptoHelper.encrypt(plainBody, key, iv);
//
//       final secureData = {
//         "payload": encryptedPayload,
//         "key": base64Encode(key),
//         "iv": base64Encode(iv),
//       };
//
//       final response = await dio.post(
//         url,
//         data: secureData,
//         options: Options(
//           headers: {
//             'Accept': 'application/json',
//             'Content-Type': 'application/json',
//           },
//           validateStatus: (status) => true,
//         ),
//       );
//
//       final data = response.data is String
//           ? jsonDecode(response.data)
//           : response.data;
//
//       print("HTTP Status = ${response.statusCode}");
//       print("validateAccess response = $data");
//
//       /// ===== FORCE LOGOUT =====
//       if (data['force_logout'] == true ||
//           data['status'] == 'error') {
//
//         final prefs = await SharedPreferences.getInstance();
//
//         await prefs.remove('authToken');
//         await prefs.remove('sessionKey');
//         await prefs.remove('user');
//         await prefs.remove('depot_name');
//         await prefs.remove('permissions');
//         await prefs.remove('user_email');
//         await prefs.remove('device_id');
//         await prefs.setBool('isLoggedIn', false);
//
//         return {
//           'valid': false,
//           'force_logout': true,
//           'message':
//           data['message'] ?? 'Session expired. Please login again.',
//         };
//       }
//
//       switch (response.statusCode) {
//         case 200:
//           return {
//             'valid': true,
//             'force_logout': false,
//             'token': data['token'],
//             'device_mismatch':
//             data['device_mismatch'] ?? false,
//             'message':
//             data['message'] ?? 'Access is still valid.',
//           };
//
//         case 403:
//           return {
//             'valid': false,
//             'force_logout': false,
//             'device_mismatch':
//             data['device_mismatch'] ?? false,
//             'message': data['message'] ?? 'Access denied.',
//           };
//         // case 401:
//         //   return {
//         //     'success': false,
//         //     'valid': false,
//         //     'device_mismatch': false,
//         //     'force_logout': data['force_logout'] ?? true,
//         //     'message': data['message'] ?? 'Invalid token.',
//         //     'attempts_left': data['attempts_left'],
//         //   };
//
//         case 401:
//           return {
//             'valid': false,
//             'force_logout': true,
//             'device_mismatch': false,
//             'message': data['message'] ?? 'Invalid token.',
//           };
//
//         default:
//           return {
//             'valid': false,
//             'force_logout': false,
//             'device_mismatch': false,
//             'message':
//             'Unexpected error: ${response.statusCode}',
//           };
//       }
//     } catch (e) {
//       print('validateAccess error: $e');
//
//       return {
//         'valid': false,
//         'force_logout': false,
//         'message': 'Network error',
//       };
//     }
//   }
//
//   /// ✅ Send OTP (auto-fetch mobile from backend)
//   Future<Map<String, dynamic>> sendOtp(String email, String deviceId) async {
//     final url = Uri.parse('${AppConstants.baseUrl}/sanchalanDevice_otp1.php?user_email=$email&device_id=$deviceId');
//
//     try {
//       final response = await http.get(url);
//       print('sendDeviceOtp raw response: ${response.body}');
//
//       if (response.body.isEmpty) {
//         return {'success': false, 'message': 'Empty response', 'statusCode': response.statusCode};
//       }
//
//       final data = json.decode(response.body);
//       return {
//         'success': data['success'] ?? false,
//         'message': data['message'] ?? '',
//         'mobile': data['mobile'] ?? '',
//         'otp_expiry': data['otp_expiry'],
//         'statusCode': response.statusCode,
//       };
//     } catch (e) {
//       print('Error sending OTP: $e');
//       return {'success': false, 'message': 'Error sending OTP: $e', 'statusCode': null};
//     }
//   }
//
//   /// ✅ Verify OTP
//   Future<Map<String, dynamic>> verifyOtp(String email, String deviceId, String otp) async {
//     final url = Uri.parse('${AppConstants.baseUrl}/sanchalanDevice_otp1.php?user_email=$email&device_id=$deviceId&otp=$otp');
//
//     try {
//       final response = await http.get(url);
//       print('verifyOtp raw response: ${response.body}');
//
//       if (response.body.isEmpty) {
//         return {'verified': false, 'message': 'Empty response', 'statusCode': response.statusCode};
//       }
//       final data = json.decode(response.body);
//       // return {
//       //   'success': data['success'] ?? false,  // ✅ add karo
//       //   'verified': data['verified'] ?? false,
//       //   'message': data['message'] ?? '',
//       //   'statusCode': response.statusCode,
//       // };
//
//       return {
//         'success': data['success'] ?? (data['status'] == 200), // ✅ status 200 = success
//         'verified': data['token'] != null && data['token'].toString().isNotEmpty, // ✅ token hai = verified
//         'message': data['message'] ?? '',
//         'token': data['token'] ?? '',           // ✅ token pass karo
//         'permissions': data['permissions'],     // ✅ permissions pass karo
//         'user': data['user'],
//         'depot_name': data['depot_name'],
//         'user_email': data['user_email'],
//         'app_access': data['app_access'],
//         'statusCode': response.statusCode,
//       };
//     } catch (e) {
//       print('Error verifying OTP: $e');
//       return {'verified': false, 'message': 'Error verifying OTP: $e', 'statusCode': null};
//     }
//   }
//
//
//
//   Future<void> clearToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove('authToken');
//     await prefs.remove('username');
//     await prefs.remove('depotName');
//     await prefs.remove('permissions');
//     // await prefs.remove('app_access');
//     await prefs.remove('sessionKey');
//     await prefs.setBool('isLoggedIn', false);
//     print('Token and user details cleared successfully');
//   }
//
//
// }
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Utils/constants.dart';
import '../Utils/crypto_helper.dart';

class AuthenticationService {

  // ─────────────────────────────────────────────────────────────────────────
  // LOGIN
  // Backend: loginNew1.php
  // Encrypted payload: user_email, password, device_id, token
  // ─────────────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> login(
      String id, String password, String deviceId) async {
    try {
      final plainBody = jsonEncode({
        'user_email': id,
        'password': password,
        'device_id': deviceId,
        'token': '',
      });

      final key = CryptoHelper.generateAESKey();
      final iv  = CryptoHelper.generateIV();
      final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);

      final secureData = {
        "payload": encryptedPayload,
        "key": base64Encode(key),
        "iv":  base64Encode(iv),
      };

      final dio = Dio();
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (client) {
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => false;
        return client;
      };

      final response = await dio.post(
        '${AppConstants.baseUrl}/loginNew1.php',
        data: secureData,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true,
        ),
      );

      final Map<String, dynamic> data =
      response.data is String
          ? jsonDecode(response.data)
          : response.data;

      final int status = data['status'] ?? response.statusCode ?? 0;

      // ── 200: Login successful ─────────────────────────────────────────
      if (status == 200) {
        final token       = data['token']?.toString() ?? '';
        final username    = data['user']?.toString() ?? '';
        final depotName   = data['depot_name']?.toString() ?? '';
        final permissions = data['permissions'] ?? [];
        final email       = data['user_email']?.toString() ?? id;
        final appAccess   = (data['app_access'] ?? 0).toString();

        if (token.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken',    token);
          await prefs.setString('user',         username);
          await prefs.setString('depot_name',   depotName);
          await prefs.setString('permissions',  json.encode(permissions));
          await prefs.setString('user_email',   email);
          await prefs.setString('device_id',    deviceId);
          await prefs.setBool('isLoggedIn',     true);

          return {
            'success':        true,
            'token':          token,
            'permissions':    permissions,
            'email':          email,
            'app_access':     appAccess,
            'device_mismatch': data['device_mismatch'] ?? false,
            'force_logout':   data['force_logout'] ?? false,
            'message':        data['message'] ?? 'Login successful',
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Token missing in response',
          };
        }
      }

      // ── 401: Invalid credentials ──────────────────────────────────────
      if (status == 401) {
        return {
          'success':      false,
          'valid':        false,
          'device_mismatch': false,
          'force_logout': data['force_logout'] ?? false,
          // attempts_left: backend se as-is — null ho sakta hai
          'attempts_left': data['attempts_left'],
          'message':      data['message'] ?? 'Invalid credentials.',
        };
      }

      // ── 403: Multiple sub-cases ───────────────────────────────────────
      if (status == 403) {
        // Token save karo agar mila (device verify flow)
        if (data['token'] != null &&
            data['token'].toString().isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken',  data['token'].toString());
          await prefs.setString('user_email', id);
          await prefs.setString('device_id',  deviceId);
        }

        return {
          'success':        false,
          'device_mismatch': data['device_mismatch'] ?? false,
          'force_logout':   data['force_logout'] ?? false,
          // attempts_left: backend se as-is
          'attempts_left':  data['attempts_left'],
          'app_access':     data['app_access']?.toString() ?? '0',
          'support_email':  data['support_email'] ?? '',
          'message':        data['message'] ?? 'Access denied.',
        };
      }

      // ── 404: User / depot not found ───────────────────────────────────
      if (status == 404) {
        return {
          'success': false,
          'message': data['message'] ?? 'User not found.',
        };
      }

      // ── 500: Server error ─────────────────────────────────────────────
      if (status == 500) {
        return {
          'success': false,
          'message': data['message'] ?? 'Server error. Please try again.',
        };
      }

      // ── Unexpected ────────────────────────────────────────────────────
      return {
        'success': false,
        'message': data['message'] ?? 'Unexpected error: $status',
      };

    } catch (e) {
      final isNetworkError =
          e.toString().contains('SocketException') ||
              e.toString().contains('TimeoutException') ||
              e.toString().contains('HandshakeException');

      return {
        'success':       false,
        'network_error': isNetworkError,
        'message':       isNetworkError
            ? 'Network error. Please check internet connection.'
            : 'Unexpected error. Please try again.',
      };
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // VALIDATE ACCESS (token-only check on app resume).
  // Backend: loginNew1.php — email + token, no password
  // ─────────────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> validateAccess(
      String email, String token, String deviceId) async {
    try {
      final plainBody = jsonEncode({
        'user_email': email,
        'token':      token,
        'device_id':  deviceId,
      });

      final key = CryptoHelper.generateAESKey();
      final iv  = CryptoHelper.generateIV();
      final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);

      final secureData = {
        "payload": encryptedPayload,
        "key": base64Encode(key),
        "iv":  base64Encode(iv),
      };

      final dio = Dio();
      // Explicit timeouts add kiye gaye hain taaki request kabhi
      dio.options.connectTimeout = const Duration(seconds: 15);
      dio.options.receiveTimeout = const Duration(seconds: 15);

      final response = await dio.post(
        '${AppConstants.baseUrl}/loginNew1.php',
        data: secureData,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true,
        ),
      );

      final data = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      // Force logout flag — backend explicitly bheji ho to
      if (data['force_logout'] == true) {
        await _clearSession();
        return {
          'valid':        false,
          'force_logout': true,
          'message':      data['message'] ?? 'Session expired. Please login again.',
        };
      }

      switch (response.statusCode) {
        case 200:
          return {
            'valid':          true,
            'force_logout':   false,
            'token':          data['token'],
            'device_mismatch': data['device_mismatch'] ?? false,
            'message':        data['message'] ?? 'Access is still valid.',
          };

        case 403:
          return {
            'valid':          false,
            'force_logout':   false,
            'device_mismatch': data['device_mismatch'] ?? false,
            'message':        data['message'] ?? 'Access denied.',
          };

        case 401:
          return {
            'valid':          false,
            'force_logout':   data['force_logout'] ?? false,
            'device_mismatch': false,
            'message':        data['message'] ?? 'Invalid token.',
          };

        default:
          return {
            'valid':        false,
            'force_logout': false,
            'message':      data['message'] ?? 'Unexpected error: ${response.statusCode}',
          };
      }
    } catch (e) {
      // ⚠️ FIX: Network error / timeout / server-down case me PEHLE
      // yahan `{'valid': false, ...}` return ho raha tha — jisse
      print('validateAccess network/exception error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SEND OTP.
  // ─────────────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> sendOtp(String email, String deviceId) async {
    final url = Uri.parse(
        '${AppConstants.baseUrl}/sanchalanDevice_otp1.php?user_email=$email&device_id=$deviceId');
    try {
      final response = await http.get(url);
      if (response.body.isEmpty) {
        return {
          'success':    false,
          'message':    'Empty response from server.',
          'statusCode': response.statusCode,
        };
      }
      final data = json.decode(response.body);
      return {
        'success':    data['success'] ?? false,
        'message':    data['message'] ?? '',
        'mobile':     data['mobile'] ?? '',
        'otp_expiry': data['otp_expiry'],
        'statusCode': response.statusCode,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error sending OTP. Please try again.',
        'statusCode': null,
      };
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // VERIFY OTP
  // ─────────────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> verifyOtp(
      String email, String deviceId, String otp) async {
    final url = Uri.parse(
        '${AppConstants.baseUrl}/sanchalanDevice_otp1.php?user_email=$email&device_id=$deviceId&otp=$otp');
    try {
      final response = await http.get(url);
      if (response.body.isEmpty) {
        return {
          'verified':   false,
          'message':    'Empty response from server.',
          'statusCode': response.statusCode,
        };
      }
      final data = json.decode(response.body);
      return {
        'success':    data['success'] ?? (data['status'] == 200),
        'verified':   data['token'] != null && data['token'].toString().isNotEmpty,
        'message':    data['message'] ?? '',
        'token':      data['token'] ?? '',
        'permissions': data['permissions'],
        'user':       data['user'],
        'depot_name': data['depot_name'],
        'user_email': data['user_email'],
        'app_access': data['app_access'],
        'statusCode': response.statusCode,
      };
    } catch (e) {
      return {
        'verified': false,
        'message':  'Error verifying OTP. Please try again.',
        'statusCode': null,
      };
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  Future<void> clearToken() async {
    await _clearSession();
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('sessionKey');
    await prefs.remove('user');
    await prefs.remove('depot_name');
    await prefs.remove('permissions');
    await prefs.remove('user_email');
    await prefs.remove('device_id');
    await prefs.remove('username');
    await prefs.remove('depotName');
    await prefs.setBool('isLoggedIn', false);
  }
}