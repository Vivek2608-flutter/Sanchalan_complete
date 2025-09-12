// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class ApiService {
//   static const String baseUrl = 'https://dms.qtloads.com/api/app'; // Base URL for API
//
//   // Helper to get the saved token
//   Future<String?> _getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('authToken');
//     print('Retrieved Token: $token'); // Debugging log for token retrieval
//     return token;
//   }
//
//   // Helper to handle API responses
//   dynamic _handleResponse(http.Response response) {
//     print('Response Status Code: ${response.statusCode}');
//     print('Response Body: ${response.body}');
//
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       return json.decode(response.body);
//     } else if (response.statusCode == 401) {
//       throw Exception('Unauthorized. Token is invalid or expired.');
//     } else if (response.statusCode == 400) {
//       throw Exception('Bad Request: ${response.body}');
//     } else {
//       throw Exception('Failed with status code ${response.statusCode}: ${response.body}');
//     }
//   }
//
//   // Generic POST method to make API requests
//   Future<T> postRequest<T>(
//       String endpoint, {
//         Map<String, dynamic>? body,
//         required T Function(dynamic) onSuccess,
//         bool includeTokenInBody = false,
//       }) async {
//     final token = await _getToken();
//
//     if (token == null || token.isEmpty) {
//       throw Exception('No token available. Please log in again.');
//     }
//
//     final url = Uri.parse('$baseUrl/$endpoint');
//     final headers = {
//       'Content-Type': 'application/json',
//       if (!includeTokenInBody) 'Authorization': 'Bearer $token',
//     };
//
//     if (includeTokenInBody) {
//       body ??= {};
//       body['token'] = token; // Add token to the request body
//     }
//
//     print('POST Request to: $url');
//     print('Headers: $headers');
//     if (body != null) print('Request Body: ${json.encode(body)}');
//
//     final response = await http.post(
//       url,
//       headers: headers,
//       body: body != null ? json.encode(body) : null,
//     );
//
//     final responseData = _handleResponse(response);
//     return onSuccess(responseData);
//   }
//
//   // Reintroduced fetchItems method
//   Future<List<T>> fetchItems<T>(
//       String endpoint,
//       T Function(Map<String, dynamic>) fromJson, {
//         Map<String, dynamic>? body,
//         bool includeTokenInBody = false,
//       }) async {
//     return await postRequest<List<T>>(
//       endpoint,
//       body: body,
//       onSuccess: (responseData) {
//         if (responseData['drivers'] is List) {
//           return (responseData['drivers'] as List)
//               .map((item) => fromJson(item as Map<String, dynamic>))
//               .toList();
//         } else {
//           throw Exception('Unexpected response format: $responseData');
//         }
//       },
//       includeTokenInBody: includeTokenInBody,
//     );
//   }
// }



//Get Method

// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class ApiService {
//   static const String baseUrl = 'https://dms.qtloads.com/api/app';
//
//   // Helper to get the saved token
//   Future<String?> _getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('authToken');
//     return token;
//   }
//
//   // Helper to handle API responses
//   dynamic _handleResponse(http.Response response) {
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       return json.decode(response.body);
//     } else if (response.statusCode == 401) {
//       throw Exception('Unauthorized. Token is invalid or expired.');
//     } else {
//       throw Exception('Failed with status code ${response.statusCode}: ${response.body}');
//     }
//   }
//
//   // Generic GET request
//   Future<T> getRequest<T>(
//       String endpoint, {
//         Map<String, dynamic>? queryParams,
//         required T Function(dynamic) onSuccess,
//         bool includeTokenInQuery = false,
//       }) async {
//     final token = await _getToken();
//     if (token == null || token.isEmpty) {
//       throw Exception('No token available. Please log in again.');
//     }
//
//     final queryParameters = {
//       if (queryParams != null) ...queryParams,
//       if (includeTokenInQuery) 'token': token,
//     };
//
//     final url = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParameters);
//     final headers = {
//       'Content-Type': 'application/json',
//       if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
//     };
//
//     final response = await http.get(url, headers: headers);
//     final responseData = _handleResponse(response);
//     return onSuccess(responseData);
//   }
//
//   // Fetch items (specific for drivers)
//   Future<Map<String, dynamic>> fetchItems<T>(
//       String endpoint,
//       T Function(Map<String, dynamic>) fromJson, {
//         Map<String, dynamic>? queryParams,
//         bool includeTokenInQuery = false,
//       }) async {
//     return await getRequest<Map<String, dynamic>>(
//       endpoint,
//       queryParams: queryParams,
//       onSuccess: (responseData) {
//         return responseData;
//       },
//       includeTokenInQuery: includeTokenInQuery,
//     );
//   }
// }

// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class ApiService {
//   static const String baseUrl = 'https://dms.qtloads.com/api/app';
//
//   // Helper to get the saved token
//   Future<String?> _getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('authToken');
//     return token;
//   }
//
//   Future<String?> getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('authToken');
//     return token;
//   }
//
//   // Helper to handle API responses
//   dynamic _handleResponse(http.Response response) {
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       return json.decode(response.body);
//     } else if (response.statusCode == 401) {
//       throw Exception('Unauthorized. Token is invalid or expired.');
//     } else {
//       throw Exception('Failed with status code ${response.statusCode}: ${response.body}');
//     }
//   }
//
//   // Generic GET request
//   Future<T> getRequest<T>(
//       String endpoint, {
//         Map<String, dynamic>? queryParams,
//         required T Function(dynamic) onSuccess,
//         bool includeTokenInQuery = false,
//       }) async {
//     final token = await _getToken();
//     if (token == null || token.isEmpty) {
//       throw Exception('No token available. Please log in again.');
//     }
//
//     final queryParameters = {
//       if (queryParams != null) ...queryParams,
//       if (includeTokenInQuery) 'token': token,
//     };
//
//     final url = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParameters);
//     final headers = {
//       'Content-Type': 'application/json',
//       if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
//     };
//
//     final response = await http.get(url, headers: headers);
//     final responseData = _handleResponse(response);
//     return onSuccess(responseData);
//   }
//
//   // Generic POST request
//   Future<T> postRequest<T>(
//       String endpoint, {
//         required Map<String, dynamic> body,
//         required T Function(dynamic) onSuccess,
//         bool includeTokenInBody = false,
//       }) async {
//     final token = await _getToken();
//     if (token == null || token.isEmpty) {
//       throw Exception('No token available. Please log in again.');
//     }
//
//     final url = Uri.parse('$baseUrl/$endpoint');
//     final headers = {
//       'Content-Type': 'application/json',
//       'Authorization': 'Bearer $token',
//     };
//
//     if (includeTokenInBody) {
//       body['token'] = token;
//     }
//
//     final response = await http.post(
//       url,
//       headers: headers,
//       body: json.encode(body),
//     );
//     final responseData = _handleResponse(response);
//     return onSuccess(responseData);
//   }
//
//   // Fetch items (specific for drivers)
//   Future<Map<String, dynamic>> fetchItems<T>(
//       String endpoint,
//       T Function(Map<String, dynamic>) fromJson, {
//         Map<String, dynamic>? queryParams,
//         bool includeTokenInQuery = false,
//       }) async {
//     return await getRequest<Map<String, dynamic>>(
//       endpoint,
//       queryParams: queryParams,
//       onSuccess: (responseData) {
//         return responseData;
//       },
//       includeTokenInQuery: includeTokenInQuery,
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // static const String baseUrl = 'https://dms.qtloads.com/api/app';
  //static const String baseUrl =   'http://livecam.qtloads.com/V2';
  //static const String baseUrl =   'https://dtc.qtloads.com/camapi/webapi/api';
  static const String baseUrl = 'https://uat.dms.qtloads.com/';

  // Helper to get the saved token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    //await prefs.clear(); // Clear the cached data
    final token = prefs.getString('authToken');
    return token;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    //await prefs.clear();
    final token = prefs.getString('authToken');
    return token;
  }

  // Helper to handle API responses
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Token is invalid or expired.');
    } else {
      throw Exception('Failed with status code ${response.statusCode}: ${response.body}');
    }
  }

  // Generic GET request
  Future<T> getRequest<T>(
      String endpoint, {
        Map<String, dynamic>? queryParams,
        required T Function(dynamic) onSuccess,
        bool includeTokenInQuery = false,
      }) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No token available. Please log in again.');
    }

    final queryParameters = {
      if (queryParams != null) ...queryParams,
      if (includeTokenInQuery) 'token': token,
    };

    final url = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParameters);
    final headers = {
      'Content-Type': 'application/json',
      if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
    };

    final response = await http.get(url, headers: headers);
    final responseData = _handleResponse(response);
    return onSuccess(responseData);
  }

  // Generic POST request
  Future<T> postRequest<T>(
      String endpoint, {
        required Map<String, dynamic> body,
        required T Function(dynamic) onSuccess,
        bool includeTokenInBody = false,
      }) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No token available. Please log in again.');
    }

    final url = Uri.parse('$baseUrl/$endpoint');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    if (includeTokenInBody) {
      body['token'] = token;
    }

    final response = await http.post(
      url,
      headers: headers,
      body: json.encode(body),
    );
    final responseData = _handleResponse(response);
    return onSuccess(responseData);
  }

  // Fetch items (specific for drivers)
  Future<Map<String, dynamic>> fetchItems<T>(
      String endpoint,
      T Function(Map<String, dynamic>) fromJson, {
        Map<String, dynamic>? queryParams,
        bool includeTokenInQuery = false,
      }) async {
    return await getRequest<Map<String, dynamic>>(
      endpoint,
      queryParams: queryParams,
      onSuccess: (responseData) {
        return responseData;
      },
      includeTokenInQuery: includeTokenInQuery,
    );
  }

  Future<void> sendMultipartDataWithFiles({
    required String endpoint,
    required String token,
    required Map<String, dynamic> requestBody,
    List<MapEntry<String, File>>? files,
    required Function(Map<String, dynamic>) onSuccess,
    required Function(String) onError,
  }) async {
    final dio = Dio();
    final url = "$baseUrl/$endpoint";

    try {
      debugPrint("🔑 Sending Token in Body: $token");

      // Include token in request body
      requestBody["token"] = token;

      // Create FormData
      FormData formData = FormData.fromMap(requestBody);

      // Attach files if available
      if (files != null && files.isNotEmpty) {
        for (var fileEntry in files) {
          File file = fileEntry.value;
          String fileName = file.path.split('/').last;

          debugPrint("📂 Attaching File: ${fileEntry.key} - $fileName");

          formData.files.add(
            MapEntry(
              fileEntry.key,
              await MultipartFile.fromFile(file.path, filename: fileName),
            ),
          );
        }
      }

      debugPrint("🌍 API URL: $url");
      debugPrint("📜 Request Data: ${formData.fields}");
      debugPrint("📂 Attached Files: ${files?.map((f) => "${f.key}: ${f.value.path}").toList()}");

      final response = await dio.post(
        url,
        data: formData,
        options: Options(
          headers: {
            "Accept": "application/json",
            "Content-Type": "multipart/form-data",
          },
        ),
      );

      debugPrint("📩 Response Status: ${response.statusCode}");
      debugPrint("📩 Response Data: ${response.data}");

      if (response.statusCode == 200 && response.data != null) {
        onSuccess(response.data);
      } else {
        onError("API Error: ${response.statusCode} - ${response.data}");
      }
    } catch (e) {
      debugPrint("🚨 Exception: $e");
      onError("Exception: $e");
    }
  }

  Future<File> downloadFile(String url) async {
    final response = await http.get(Uri.parse(url));
    final bytes = response.bodyBytes;

    final tempDir = await getTemporaryDirectory();
    final fileName = url.split('/').last;
    final file = File('${tempDir.path}/$fileName');

    return await file.writeAsBytes(bytes);
  }



}





