// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:dio/io.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../Utils/api_error_utils.dart';
// import '../Utils/constants.dart';
// import '../Utils/crypto_helper.dart';
// import 'api_service.dart';
//
// class AuthenticationService {
//
//   final ApiService _apiService = ApiService();
//
//
//   Future<Map<String, dynamic>> login(
//       String id, String password, String deviceId) async {
//     try {
//       final plainBody = jsonEncode({
//         'user_email': id,
//         'password': password,
//         'device_id': deviceId,
//         'token': '',
//       });
//
//       // print("Raw Body Before Encryption: $plainBody");
//
//       /// 🔐 Generate AES KEY + IV
//       final key = CryptoHelper.generateAESKey();
//       final iv = CryptoHelper.generateIV();
//
//
//       final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);
//
//
//       /// Prepare secure payload packet
//       final secureData = {
//         "payload": encryptedPayload,
//         "key": base64Encode(key),   // AES Key base64 (if RSA is not enabled yet)
//         "iv": base64Encode(iv),
//       };
//
//
//
//       // final dio = Dio();
//       //
//       // (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
//       //     (client) {
//       //   client.badCertificateCallback =
//       //       (X509Certificate cert, String host, int port) => false;
//       //   return client;
//       // };
//       final dio = Dio();
//
// //Yeh add karo
//       print('🔍 Login URL: ${AppConstants.baseUrl}/login_run.php');
//
// //onHttpClientCreate ki jagah yeh use karo
//       (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
//         final client = HttpClient();
//         client.badCertificateCallback =
//             (X509Certificate cert, String host, int port) {
//           print('🔍 SSL bypassed for $host:$port');
//           return true;
//         };
//         return client;
//       };
//       final response = await dio.post(
//         '${AppConstants.baseUrl}/login_run.php',
//        //'${AppConstants.baseUrl}/login.php',
//         data: secureData,
//         options: Options(
//           headers: {
//             'Accept': 'application/json',
//             'Content-Type': 'application/json',   // IMPORTANT
//           },
//           validateStatus: (status) => true,
//         ),
//       );
//       print('login_url ${AppConstants.baseUrl}/login_run.php');
//
//       print('Login API Response: ${response.data}');
//
//       final Map<String, dynamic> data =
//       response.data is String ? jsonDecode(response.data) : response.data;
//
//       print("📖 Decoded Response: $data");
//       final status = data['status'] ?? response.statusCode;
//
//       switch (status){
//
//         // switch (response.statusCode) {
//         case 200:
//           final token = data['token'];
//           final username = data['user'];
//           final depotName = data['depot_name'];
//           final permissions = data['permissions'] ?? [];
//           final email = data['user_email'] ?? id;
//           final appAccess = (data['app_access'] ?? 0).toString();
//
//           // if (token != null && token.isNotEmpty) {
//           //   final prefs = await SharedPreferences.getInstance();
//           //   await prefs.setString('authToken', token);
//           //   await prefs.setString('user', username ?? 'Unknown User');
//           //   await prefs.setString('depot_name', depotName ?? 'Unknown Depot');
//           //   await prefs.setString('permissions', json.encode(permissions));
//
//           //   return {
//           //     'success': true,
//           //     'message': data['message'] ?? 'Login successful',
//           //     'token': token,
//           //     'permissions': permissions,
//           //     'email': email,
//           //     'app_access': appAccess,
//           //   };
//           // }
//
// if (token != null && token.toString().isNotEmpty) {
//
//   final prefs = await SharedPreferences.getInstance();
//
//   /// SAVE TOKEN EVERYWHERE
//   await prefs.setString('authToken', token.toString());
//   await prefs.setString('sessionKey', token.toString());
//
//   /// SAVE USER DATA
//   await prefs.setString('user', username ?? 'Unknown User');
//   await prefs.setString('depot_name', depotName ?? 'Unknown Depot');
//   await prefs.setString('permissions', json.encode(permissions));
//
//   /// SAVE LOGIN STATE
//   await prefs.setBool('isLoggedIn', true);
//
//   /// SAVE EMAIL + DEVICE
//   await prefs.setString('user_email', email);
//   await prefs.setString('device_id', deviceId);
//
//   print("TOKEN SAVED SUCCESSFULLY: $token");
//
//   return {
//     'success': true,
//     'message': data['message'] ?? 'Login successful',
//     'token': token.toString(),
//     'permissions': permissions,
//     'email': email,
//     'app_access': appAccess,
//   };
// }
//           // return {'success': false, 'message': 'Token missing in response'};
//           else {
//             // Always return if token is missing
//             return {'success': false, 'message': 'Token missing in response'};
//           }
//
//         case 400:
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Bad request. Check input.'
//           };
//
//         case 401:
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Authentication failed',
//             'attempts_left': data['attempts_left'] ?? null,
//           };
//
//         case 403:
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Access denied',
//             'support_email': data['support_email'],
//             'attempts_left': data['attempts_left'],
//             'app_access': data['app_access']?.toString() ?? '0',
//           };
//
//         case 404:
//           return {'success': false, 'message': 'User not found'};
//         case 500:
//           return {'success': false, 'message': 'Server error'};
//         default:
//           return {
//             'success': false,
//             'message': 'Unexpected error: ${response.statusCode}'
//           };
//       }
//     }
// catch (e) {
//   print("Error during login: $e");
//
//   String message;
//   bool isNetworkError = false;
//
//   if (e is DioException) {
//     message = ApiErrorUtils.handleDioError(e);
//
//     isNetworkError =
//         e.type == DioExceptionType.connectionError ||
//         e.type == DioExceptionType.connectionTimeout ||
//         e.type == DioExceptionType.sendTimeout ||
//         e.type == DioExceptionType.receiveTimeout;
//   }
//   else if (e is SocketException ||
//       e is HandshakeException ||
//       e is TimeoutException) {
//
//     message = "Network error. Please check your internet connection.";
//     isNetworkError = true;
//   }
//   else {
//     if (e.toString().contains("Null")) {
//       message = "Invalid to process request. Try again later.";
//     } else {
//       message = "Something went wrong. Please try again.";
//     }
//   }
//
//   return {
//     'success': false,
//     'network_error': isNetworkError,
//     'message': message,
//   };
// }
//     // catch (e) {
//     //   print("Error during login: $e");
//
//     //   String message;
//     //   bool isNetworkError = false;
//
//     //   if (e is DioException) {
//     //     // ✅ Use global API error handler for Dio/network errors
//     //     message = ApiErrorUtils.handleDioError(e);
//
//     //     // Consider network errors as specific
//     //     isNetworkError = e.type == DioExceptionType.connectionError ||
//     //         e.type == DioExceptionType.connectionTimeout ||
//     //         e.type == DioExceptionType.sendTimeout ||
//     //         e.type == DioExceptionType.receiveTimeout;
//     //   } else if (e is SocketException || e is HandshakeException || e is TimeoutException) {
//     //     // Handle raw Dart network exceptions
//     //     message = "Network error. Please check your connection.";
//     //     isNetworkError = true;
//     //   } else {
//     //     // Other unexpected errors
//     //     message = e.toString().replaceFirst('Exception: ', '');
//     //   }
//
//     //   return {
//     //     'success': false,
//     //     'network_error': isNetworkError,
//     //     'message': message,
//     //   };
//     // }
//
//   }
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
//
//   Future<Map<String, dynamic>?> validateAccess(
//       String email, String token, String deviceId,) async {
//     final dio = Dio();
//     final url = '${AppConstants.baseUrl}/login_run.php';
//
//     try {
//       /// Prepare plain request
//       final plainBody = jsonEncode({
//         'user_email': email,
//         'token': token,
//         'device_id': deviceId,
//       });
//       print("validateAccess → Raw Body: $plainBody");
//
//       /// AES Key + IV
//       final key = CryptoHelper.generateAESKey();
//       final iv = CryptoHelper.generateIV();
//
//       /// Encrypt payload
//       final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);
//
//       final secureData = {
//         "payload": encryptedPayload,
//         "key": base64Encode(key),
//         "iv": base64Encode(iv),
//       };
//
//       print("validateAccess → Final Sent Data: $secureData");
//
//       final response = await dio.post(
//         url,
//         data: secureData,
//         options: Options(
//           headers: {
//             'Accept': 'application/json',
//             'Content-Type': 'application/json',
//           },
//           validateStatus: (status) => true, // handle manually
//         ),
//       );
//
//       final data = response.data is String
//           ? jsonDecode(response.data)
//           : response.data;
//
//       print('validateAccess response: $data');
//
//       switch (response.statusCode) {
//         case 200:
//           return {
//             'valid': true,
//             'device_mismatch': data['device_mismatch'] ?? false,
//             'message': data['message'] ?? 'Access is still valid.'
//           };
//
//         case 403:
//           return {
//             'valid': false,
//             'device_mismatch': data['device_mismatch'] ?? false,
//             'message': data['message'] ?? 'Access denied.'
//           };
//
//         case 401:
//
//   return {
//     'valid': false,
//     'force_logout': data['force_logout'] ?? false, //  ADD THIS
//     'device_mismatch': false,
//     'message': data['message'] ?? 'Invalid token.'
//   };
//           // return {
//           //   'valid': false,
//           //   'device_mismatch': false,
//           //   'message': data['message'] ?? 'Invalid token.'
//           // };
//
//         default:
//           return {
//             'valid': false,
//             'device_mismatch': false,
//             'message': 'Unexpected error: ${response.statusCode}'
//           };
//       }
//     } catch (e) {
//       print('validateAccess error: $e');
//
//       // Network issue — DO NOT logout user
//       return null;
//     }
//   }
//
//
//
//
//   // Clear the saved token (for logout)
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
//Old code above


import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Utils/api_error_utils.dart';
import '../Utils/constants.dart';
import '../Utils/crypto_helper.dart';
import 'api_service.dart';

class AuthenticationService {

  final ApiService _apiService = ApiService();


  ///Main Authentication URL
  //  final String baseUrl = 'https://dtc.qtloads.com/camapi/webapi/api'; // Replace with your API base URL


  ///UAT Authentication URL
  // final String baseUrl = 'https://dtc.qtloads.com/camapi/webapi/testing-live-app';


  ///git URL
  // final String baseUrl = 'http://192.168.1.16/qtloads_dtcLive/camapi/webapi/api';


  ///live code line
  //  Future<Map<String, dynamic>> login(String id, String password) async {

  ///permission wise code changed to post 24-12-2025
  // Future<Map<String, dynamic>> login(String id, String password, String deviceId) async {
  //   ///main login url
  //   //   final url = Uri.parse('${AppConstants.baseUrl}/login?email=$id&password=$password');
  //
  //     ///permission wise code
  //   final url = Uri.parse('${AppConstants.baseUrl}/login?user_email=$id&password=$password&device_id=$deviceId');
  //
  //   try {
  //     final response = await http.get(
  //       url,
  //       headers: {'Content-Type': 'application/json'},
  //     );
  //
  //     print('Login API Response: ${response.body}');
  //
  //     final Map<String, dynamic> data = json.decode(response.body);
  //
  //     switch (response.statusCode) {
  //       case 200:
  //         final token = data['token'];
  //         final username = data['user'];
  //         final depotName = data['depot_name'];
  //         ///rpermission wise code
  //         final permissions = data['permissions'] ?? [];
  //         final email = data['user_email'] ?? id;
  //         final appAccess = (data['app_access'] ?? 0).toString(); // defaults to '0' if null
  //
  //
  //         if (token != null) {
  //           final prefs = await SharedPreferences.getInstance();
  //           await prefs.setString('authToken', token);
  //           await prefs.setString('user', username ?? 'Unknown User');
  //           await prefs.setString('depot_name', depotName ?? 'Unknown Depot');
  //
  //           ///rpermission wise code
  //           await prefs.setString('permissions', json.encode(permissions));
  //
  //           // await prefs.setString('app_access', appAccess);
  //
  //
  //           return {
  //             'success': true,
  //             'message': data['message'] ?? 'Login successful',
  //             'token': token,
  //             'permissions': permissions,     // ✅ FIXED: Return permissions
  //             'email': email, // ✅ FIXED: Return email if needed
  //             'app_access': appAccess,
  //           };
  //         } else {
  //           return {
  //             'success': false,
  //             'message': 'Token missing in response',
  //           };
  //         }
  //
  //       case 400:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'Bad request. Check input.',
  //         };
  //
  //       case 401:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'Invalid password. Please try again.',
  //         };
  //
  //       case 403:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'Access denied. Contact support.',
  //           'app_access': data['app_access']?.toString() ?? '0',
  //         };
  //
  //       case 404:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'User not found.',
  //         };
  //
  //       case 500:
  //         return {
  //           'success': false,
  //           'message': 'Server error. Please try again later.',
  //         };
  //
  //       default:
  //         return {
  //           'success': false,
  //           'message': 'Unexpected error: ${response.statusCode}',
  //         };
  //     }
  //   // } catch (e) {
  //   //   print('Error during login: $e');
  //   //   return {
  //   //     'success': false,
  //   //     'message': 'An error occurred. Please try again.',
  //   //   };
  //   } catch (e) {
  //     print('Error during login: $e');
  //
  //     // Detect network-related errors
  //     final isNetworkError = e.toString().contains('SocketException') ||
  //         e.toString().contains('TimeoutException') ||
  //         e.toString().contains('HandshakeException');
  //
  //     return {
  //       'success': false,
  //       'network_error': isNetworkError, // 👈 pass this flag
  //       'message': isNetworkError
  //           ? 'Network error. Please check your connection and try again.'
  //           : 'An unexpected error occurred. Please try again.',
  //     };
  //   }
  // }


  // Future<Map<String, dynamic>> login(String id, String password, String deviceId) async {
  //   final requestBody = {
  //     'user_email': id,
  //     'password': password,
  //     'device_id': deviceId,
  //     'token': '', // empty string
  //   };
  //
  //   try {
  //     // Convert requestBody to FormData
  //     // final formData = FormData.fromMap(requestBody);
  //
  //     final dio = Dio();
  //     (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
  //         (client) {
  //       client.badCertificateCallback =
  //           (X509Certificate cert, String host, int port) => true;
  //       return client;
  //     };
  //     final response = await dio.post(
  //       '${AppConstants.baseUrl}/login.php',
  //       data: requestBody,
  //       options: Options(
  //         headers: {
  //           'Accept': 'application/json',
  //           'Content-Type': 'application/x-www-form-urlencoded',
  //         },
  //       ),
  //     );
  //
  //     print('Login API Response: ${response.data}');
  //
  //     final Map<String, dynamic> data =
  //     response.data is String ? jsonDecode(response.data) : response.data;
  //
  //     switch (response.statusCode) {
  //       case 200:
  //         final token = data['token'];
  //         final username = data['user'];
  //         final depotName = data['depot_name'];
  //         final permissions = data['permissions'] ?? [];
  //         final email = data['user_email'] ?? id;
  //         final appAccess = (data['app_access'] ?? 0).toString();
  //
  //         if (token != null) {
  //           final prefs = await SharedPreferences.getInstance();
  //           await prefs.setString('authToken', token);
  //           await prefs.setString('user', username ?? 'Unknown User');
  //           await prefs.setString('depot_name', depotName ?? 'Unknown Depot');
  //           await prefs.setString('permissions', json.encode(permissions));
  //
  //           return {
  //             'success': true,
  //             'message': data['message'] ?? 'Login successful',
  //             'token': token,
  //             'permissions': permissions,
  //             'email': email,
  //             'app_access': appAccess,
  //           };
  //         } else {
  //           return {
  //             'success': false,
  //             'message': 'Token missing in response',
  //           };
  //         }
  //
  //       case 400:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'Bad request. Check input.',
  //         };
  //
  //       case 401:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'Invalid password. Please try again.',
  //         };
  //
  //       case 403:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'Access denied. Contact support.',
  //           'app_access': data['app_access']?.toString() ?? '0',
  //         };
  //
  //       case 404:
  //         return {
  //           'success': false,
  //           'message': data['message'] ?? 'User not found.',
  //         };
  //
  //       case 500:
  //         return {
  //           'success': false,
  //           'message': 'Server error. Please try again later.',
  //         };
  //
  //       default:
  //         return {
  //           'success': false,
  //           'message': 'Unexpected error: ${response.statusCode}',
  //         };
  //     }
  //   } catch (e) {
  //     print('Error during login: $e');
  //
  //     final isNetworkError = e.toString().contains('SocketException') ||
  //         e.toString().contains('TimeoutException') ||
  //         e.toString().contains('HandshakeException');
  //
  //     return {
  //       'success': false,
  //       'network_error': isNetworkError,
  //       'message': isNetworkError
  //           ? 'Network error. Please check your connection and try again.'
  //           : 'An unexpected error occurred. Please try again.',
  //     };
  //   }
  // }

  Future<Map<String, dynamic>> login(
      String id, String password, String deviceId) async {
    try {
      final plainBody = jsonEncode({
        'user_email': id,
        'password': password,
        'device_id': deviceId,
        'token': '',
      });

      // print("Raw Body Before Encryption: $plainBody");

      /// 🔐 Generate AES KEY + IV
      final key = CryptoHelper.generateAESKey();
      final iv = CryptoHelper.generateIV();

      // print("AES Key (Base64): ${base64Encode(key)}");
      // print("IV (Base64): ${base64Encode(iv)}");

      /// 🔐 Encrypt payload
      // final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);
      final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);

      // print("🔐 Encrypted Payload (Base64): $encryptedPayload");

      /// Prepare secure payload packet
      final secureData = {
        "payload": encryptedPayload,
        "key": base64Encode(key),   // AES Key base64 (if RSA is not enabled yet)
        "iv": base64Encode(iv),
      };


      // print("📦 Final Data Sent To Server:");
      // print(jsonEncode(secureData));

      final dio = Dio();

      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (client) {
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => false;
        return client;
      };

      final response = await dio.post(
        '${AppConstants.baseUrl}/login_run.php',
        data: secureData,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',   // ⚠️ IMPORTANT
          },
          validateStatus: (status) => true,
        ),
      );

      print('Login API Response: ${response.data}');

      final Map<String, dynamic> data =
      response.data is String ? jsonDecode(response.data) : response.data;

      print("📖 Decoded Response: $data");
      final status = data['status'] ?? response.statusCode;
      switch (status){
      // switch (response.statusCode) {
        case 200:
          final token = data['token'];
          final username = data['user'];
          final depotName = data['depot_name'];
          final permissions = data['permissions'] ?? [];
          final email = data['user_email'] ?? id;
          final appAccess = (data['app_access'] ?? 0).toString();

          if (token != null && token.isNotEmpty) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('authToken', token);
            await prefs.setString('user', username ?? 'Unknown User');
            await prefs.setString('depot_name', depotName ?? 'Unknown Depot');
            await prefs.setString('permissions', json.encode(permissions));

            return {
              'success': true,
              'message': data['message'] ?? 'Login successful',
              'token': token,
              'permissions': permissions,
              'email': email,
              'app_access': appAccess,
            };
          }

          // return {'success': false, 'message': 'Token missing in response'};
          else {
            // Always return if token is missing
            return {'success': false, 'message': 'Token missing in response'};
          }

        case 400:
          return {
            'success': false,
            'message': data['message'] ?? 'Bad request. Check input.'
          };

      // case 401:
      //   return {
      //     'success': false,
      //     'message': data['message'] ?? 'Invalid password.'
      //   };

        case 401:
          return {
            'success': false,
            'message': data['message'] ?? 'Authentication failed',
            'attempts_left': data['attempts_left'] ?? null,
          };

        case 403:
          return {
            'success': false,
            'message': data['message'] ?? 'Access denied',
            'support_email': data['support_email'],
            'attempts_left': data['attempts_left'],
            'app_access': data['app_access']?.toString() ?? '0',
          };

        case 404:
          return {'success': false, 'message': 'User not found'};
        case 500:
          return {'success': false, 'message': 'Server error'};
        default:
          return {
            'success': false,
            'message': 'Unexpected error: ${response.statusCode}'
          };
      }
    }
    // catch (e) {
    //   print("Error during login: $e");
    //   final isNetworkError = e
    //       .toString()
    //       .contains('SocketException') ||
    //       e.toString().contains('TimeoutException') ||
    //       e.toString().contains('HandshakeException');
    //
    //   return {
    //     'success': false,
    //     'network_error': isNetworkError,
    //     'message': isNetworkError
    //         ? "Network error"
    //         : "Unexpected error",
    //   };
    // }
    catch (e) {
      print("Error during login: $e");

      String message;
      bool isNetworkError = false;

      if (e is DioException) {
        // ✅ Use global API error handler for Dio/network errors
        message = ApiErrorUtils.handleDioError(e);

        // Consider network errors as specific
        isNetworkError = e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.receiveTimeout;
      } else if (e is SocketException || e is HandshakeException || e is TimeoutException) {
        // Handle raw Dart network exceptions
        message = "Network error. Please check your connection.";
        isNetworkError = true;
      } else {
        // Other unexpected errors
        message = e.toString().replaceFirst('Exception: ', '');
      }

      return {
        'success': false,
        'network_error': isNetworkError,
        'message': message,
      };
    }

  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }


  // Check if the user is authenticated by checking the token validity
  Future<bool> checkAuthentication() async {
    final token = await getToken();
    if (token == null) {
      print('No token found. User is not authenticated.');
      return false;
    }

    final url = Uri.parse('${AppConstants.baseUrl}/auth_status.php');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['isAuthenticated'] ?? false;
      } else {
        print('Authentication check failed: ${response.statusCode}');
      }
    } catch (e) {
      print('Error checking authentication: $e');
    }

    return false; // Return false if any error occurs
  }

  // Fetch user details (e.g., username, depot name) from the backend
  Future<Map<String, String>?> fetchUserDetails() async {
    final token = await getToken();
    if (token == null) {
      print('No token found. Unable to fetch user details.');
      return null;
    }

    final url = Uri.parse('${AppConstants.baseUrl}/user-details');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'username': data['user'] ?? 'Unknown User',
          'depotName': data['depot_name'] ?? 'Unknown Depot',
        };
      } else {
        print('Failed to fetch user details: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching user details: $e');
    }

    return null; // Return null if fetching user details fails
  }

  // Future<bool> validateAccess(String email, String token) async {
  //   final url = Uri.parse('${AppConstants.baseUrl}/login.php?user_email=$email&token=$token');
  //   try {
  //     final response = await http.get(url);
  //
  //     print(response);
  //
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       return data['app_access']?.toString() == '1';
  //     } else if (response.statusCode == 401 || response.statusCode == 403) {
  //       print('Access denied from backend');
  //       return false;
  //     }
  //   } catch (e) {
  //     print('validateAccess error: $e');
  //   }
  //   return false;
  // }
  ///running code 07-01-2026
  // Future<bool?> validateAccess(String email, String token) async {
  //   final url = Uri.parse('${AppConstants.baseUrl}/login_run.php?user_email=$email&token=$token');
  //
  //   try {
  //     final response = await http.get(url);
  //
  //     print(response);
  //
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       return data['app_access']?.toString() == '1';
  //     } else if (response.statusCode == 401 || response.statusCode == 403) {
  //       print('Access denied from backend');
  //       return false; // Explicit denial
  //     } else {
  //       print('Unexpected status code: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('validateAccess error: $e');
  //     // Network or unexpected error — don't assume revoked
  //   }
  //
  //   return null; // Network issue or unknown error
  // }


  Future<Map<String, dynamic>?> validateAccess(
      String email, String token) async {
    final dio = Dio();
    final url = '${AppConstants.baseUrl}/login_run.php';

    try {
      /// Prepare plain request
      final plainBody = jsonEncode({
        'user_email': email,
        'token': token,
        // 'device_id': deviceId,
      });

      print("validateAccess → Raw Body: $plainBody");

      /// AES Key + IV
      final key = CryptoHelper.generateAESKey();
      final iv = CryptoHelper.generateIV();

      /// Encrypt payload
      final encryptedPayload = CryptoHelper.encrypt(plainBody, key, iv);

      final secureData = {
        "payload": encryptedPayload,
        "key": base64Encode(key),
        "iv": base64Encode(iv),
      };

      print("validateAccess → Final Sent Data: $secureData");

      final response = await dio.post(
        url,
        data: secureData,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true, // handle manually
        ),
      );

      final data = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      print('validateAccess response: $data');

      switch (response.statusCode) {
        case 200:
          return {
            'valid': true,
            'device_mismatch': data['device_mismatch'] ?? false,
            'message': data['message'] ?? 'Access is still valid.'
          };

        case 403:
          return {
            'valid': false,
            'device_mismatch': data['device_mismatch'] ?? false,
            'message': data['message'] ?? 'Access denied.'
          };

        case 401:
          return {
            'valid': false,
            'device_mismatch': false,
            'message': data['message'] ?? 'Invalid token.'
          };

        default:
          return {
            'valid': false,
            'device_mismatch': false,
            'message': 'Unexpected error: ${response.statusCode}'
          };
      }
    } catch (e) {
      print('validateAccess error: $e');

      // Network issue — DO NOT logout user
      return null;
    }
  }




  // Clear the saved token (for logout)
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('username');
    await prefs.remove('depotName');
    await prefs.remove('permissions');
    // await prefs.remove('app_access');
    await prefs.remove('sessionKey');
    await prefs.setBool('isLoggedIn', false);
    print('Token and user details cleared successfully');
  }


}
