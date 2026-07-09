// import 'dart:convert';
// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:http/http.dart' as http;
// import 'package:http_parser/http_parser.dart';
// // import 'package:path_provider/path_provider.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // import '../Utils/api_error_utils.dart';
// // import '../Utils/constants.dart';
// // import '../Utils/dio_utils.dart';
// // import '../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
// //
// // class ApiService {
// //
// //   // Helper to get the saved token
// //   Future<String?> _getToken() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     //await prefs.clear(); // Clear the cached data
// //     final token = prefs.getString('authToken');
// //     return token;
// //   }
// //
// //   Future<String?> getToken() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     //await prefs.clear();
// //     final token = prefs.getString('authToken');
// //     return token;
// //   }
// //
// //
// //
// //   dynamic _handleResponse(http.Response response) {
// //     return ApiErrorUtils.handleHttpResponse(response);
// //   }
// //
// //
// //
// // //====================DutiesAllotment API DutiesAllotmentViewModel============================
// //
// //   Future<T> getRequest<T>(
// //       String endpoint, {
// //         Map<String, dynamic>? queryParams,
// //         required T Function(dynamic) onSuccess,
// //         bool includeTokenInQuery = false,
// //       }) async {
// //     final token = await _getToken();
// //     if (token == null || token.isEmpty) {
// //       throw Exception('No token available. Please log in again.');
// //     }
// //
// //     final dio = DioUtils().dio;
// //
// //     final Map<String, dynamic> qp = {
// //       if (queryParams != null) ...queryParams,
// //       if (includeTokenInQuery) 'token': token,
// //     };
// //
// //     final headers = {
// //       'Content-Type': 'application/json',
// //       if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
// //     };
// //
// //     try {
// //       final response = await dio.get(
// //         '${AppConstants.baseUrl}/$endpoint',
// //         queryParameters: qp.isEmpty ? null : qp,
// //         options: Options(headers: headers),
// //       );
// //
// //       //print('DutiesAllotment_url ${AppConstants.baseUrl}/allotment.php');
// //
// //       final data = response.data;
// //
// //       // 🔹 BACKWARD-COMPATIBLE NORMALIZATION
// //       if (data is String) {
// //         try {
// //           final decoded = json.decode(data);
// //           return onSuccess(decoded);
// //         } catch (_) {
// //           // Not JSON → return as-is
// //           return onSuccess(data);
// //         }
// //       }
// //       return onSuccess(data);
// //     } on DioException catch (e) {
// //       // final statusCode = e.response?.statusCode;
// //       // final message = e.response?.data ?? e.message;
// //       // throw Exception('GET failed ($statusCode): $message');
// //       throw Exception(ApiErrorUtils.handleDioError(e));
// //     } catch (e) {
// //       // throw Exception('Unexpected error: $e');
// //       throw Exception(ApiErrorUtils.handleDioError(e));
// //     }
// //   }
// //
// //   Future<T> fetchFromExternal<T>({
// //     required String baseUrl,
// //     required String endpoint,
// //     required Map<String, dynamic> queryParams,
// //     required T Function(dynamic) onSuccess,
// //     bool usePost = false,
// //   }) async {
// //     final url = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParams);
// //     final headers = {'Content-Type': 'application/json'};
// //
// //     http.Response response;
// //
// //     if (usePost) {
// //       response = await http.post(url, headers: headers);
// //     } else {
// //       response = await http.get(url, headers: headers);
// //     }
// //
// //     final data = _handleResponse(response); // Your existing response handler
// //     return onSuccess(data);
// //   }
// //
// //
// //   Future<T> postRequest<T>(
// //       String endpoint, {
// //         required Map<String, dynamic> body,
// //         required T Function(dynamic) onSuccess,
// //         bool includeTokenInBody = false,
// //       }) async {
// //     final token = await _getToken();
// //     print("Token: $token");
// //     if (token == null || token.isEmpty) {
// //       throw Exception('No token available. Please log in again.');
// //     }
// //
// //     final url = '${AppConstants.baseUrl}/$endpoint';
// //     print("Posting to: $url");
// //
// //     if (includeTokenInBody) {
// //       body['token'] = token;
// //     }
// //     print("Request body with token: $body");
// //
// //     final dio = DioUtils().dio;
// //
// //     try {
// //       final response = await dio.post(
// //         url,
// //         data: body,
// //         options: Options(
// //           headers: {
// //             'Content-Type': 'application/json',
// //             'Authorization': 'Bearer $token',
// //           },
// //         ),
// //       );
// //
// //       print("HTTP Status: ${response.statusCode}");
// //       print("Response Body: ${response.data}");
// //
// //       final data = response.data;
// //
// // if (data is Map && data['force_logout'] == true) {
// //   throw Exception("FORCE_LOGOUT");
// // }
// //
// //       // 🔥 BACKWARD-COMPATIBLE NORMALIZATION
// //       if (data is String) {
// //         try {
// //           final decoded = json.decode(data);
// //           return onSuccess(decoded);
// //         } catch (_) {
// //           // Not JSON → return as-is (old modules may expect String)
// //           return onSuccess(data);
// //         }
// //       }
// //
// //       // return onSuccess(response.data);
// //       return onSuccess(data);
// //     } catch (e) {
// //       print("Error during API submission: $e");
// //       throw Exception(ApiErrorUtils.handleDioError(e));
// //       // rethrow;
// //     }
// //   }
// //
// //   Future<T> postRequestWithoutToken<T>(
// //       String endpoint, {
// //         required Map<String, dynamic> body,
// //         required T Function(dynamic) onSuccess,
// //       }) async {
// //     final url = Uri.parse('${AppConstants.baseUrl}/$endpoint');
// //
// //     final headers = {
// //       'Content-Type': 'application/json',
// //     };
// //
// //     final response = await http.post(
// //       url,
// //       headers: headers,
// //       body: json.encode(body),
// //     );
// //
// //     final responseData = _handleResponse(response);
// //     return onSuccess(responseData);
// //   }
// //
// // ///post function for forgot password
// //   Future<T> publicPostRequest<T>(
// //       String endpoint, {
// //         required Map<String, dynamic> body,
// //         required T Function(dynamic) onSuccess,
// //       }) async {
// //
// //     final url = '${AppConstants.baseUrl}/$endpoint';
// //     print("Public POST to: $url");
// //     print("Request body: $body");
// //
// //     final dio = DioUtils().dio;
// //
// //     try {
// //       final response = await dio.post(
// //         url,
// //         data: body,
// //         options: Options(
// //           headers: {
// //             'Content-Type': 'application/json',
// //           },
// //         ),
// //       );
// //
// //       print("HTTP Status: ${response.statusCode}");
// //       print("Response Body: ${response.data}");
// //
// //       final data = response.data;
// //
// //       if (data is String) {
// //         try {
// //           final decoded = json.decode(data);
// //           return onSuccess(decoded);
// //         } catch (_) {
// //           return onSuccess(data);
// //         }
// //       }
// //
// //       return onSuccess(data);
// //
// //     } catch (e) {
// //       print("Public API Error: $e");
// //       throw Exception(ApiErrorUtils.handleDioError(e));
// //     }
// //   }
// //
// //   Future<T> fetchItems<T>(
// //       String endpoint,
// //       T Function(Map<String, dynamic>) fromJson, {
// //         Map<String, dynamic>? queryParams,
// //         bool includeTokenInQuery = false,
// //       }) async {
// //     return await getRequest<T>(
// //       endpoint,
// //       queryParams: queryParams,
// //       includeTokenInQuery: includeTokenInQuery,
// //       onSuccess: (responseData) {
// //         if (responseData is Map<String, dynamic>) {
// //           return fromJson(responseData);
// //         }
// //         throw Exception('Invalid response format');
// //       },
// //     );
// //   }
// //
// //
// //
// //   Future<void> sendMultipartDataWithFiles({
// //     required String endpoint,
// //     required String token,
// //     required Map<String, dynamic> requestBody,
// //     List<MapEntry<String, File>>? files,
// //     // required Function(Map<String, dynamic>) onSuccess,
// //     required Function(dynamic) onSuccess,
// //     required Function(dynamic) onError,
// //     Duration connectTimeout = const Duration(seconds: 30),
// //     Duration sendTimeout = const Duration(seconds: 120),
// //     Duration receiveTimeout = const Duration(seconds: 120),
// //     Function(int sent, int total)? onSendProgress,
// //   }) async {
// //
// //     final dio = DioUtils().dio;
// //
// //     final url = "${AppConstants.baseUrl}/$endpoint";
// //     try {
// //       debugPrint("🔑 Sending Token in Body: $token");
// //
// //       // Include token in the body
// //       requestBody['token'] = token;
// //
// //       // Prepare file entries
// //       final formMap = <String, dynamic>{...requestBody};
// //       if (files != null) {
// //         for (var fileEntry in files) {
// //           final file = fileEntry.value;
// //           final fileName = file.path.split('/').last;
// //           debugPrint("📂 Attaching File: ${fileEntry.key} - $fileName");
// //
// //           formMap[fileEntry.key] =
// //           await MultipartFile.fromFile(file.path, filename: fileName);
// //         }
// //       }
// //
// //       final formData = FormData.fromMap(formMap);
// //
// //       debugPrint("🌍 API URL: $url");
// //       debugPrint("📜 FormData Fields: ${formData.fields}");
// //       debugPrint("📂 Attached Files: ${formData.files.map((e) => e.key).toList()}");
// //
// //       final response = await dio.post(
// //         url,
// //         data: formData,
// //         options: Options(headers: {
// //           "Accept": "application/json",
// //         }),
// //         onSendProgress: onSendProgress,
// //       );
// //
// //       debugPrint("📩 Response Status: ${response.statusCode}");
// //       debugPrint("📩 Response Data: ${response.data}");
// //
// //       // 🔥 BACKWARD-COMPATIBLE NORMALIZATION
// //       final data = response.data;
// //       if (data is String) {
// //         try {
// //           final decoded = jsonDecode(data);
// //           onSuccess(decoded);
// //         } catch (_) {
// //           // Not JSON → return as-is
// //           onSuccess(data);
// //         }
// //       } else {
// //         onSuccess(data);
// //       }
// //     }
// //     on DioException catch (dioErr) {
// //
// //       debugPrint("🚨 DioException: ${dioErr.type}");
// //       debugPrint("🚨 DioException Message: ${dioErr.message}");
// //       debugPrint("🚨 DioException Response: ${dioErr.response?.data}");
// //
// //       final errorMessage = ApiErrorUtils.handleDioError(dioErr);
// //       onError(errorMessage);
// //
// //     } catch (e) {
// //       // General exception
// //       // debugPrint("🚨 General Exception: $e");
// //       // onError(e.toString());
// //
// //       final message = e.toString().replaceFirst('Exception: ', '');
// //       debugPrint("🚨 General Exception handled: $message");
// //       onError(message);
// //     }
// //   }
// //
// //
// //
// //   Future<File> downloadFile(String url) async {
// //     final response = await http.get(Uri.parse(url));
// //     final bytes = response.bodyBytes;
// //
// //     final tempDir = await getTemporaryDirectory();
// //     final fileName = url.split('/').last;
// //     final file = File('${tempDir.path}/$fileName');
// //
// //     return await file.writeAsBytes(bytes);
// //   }
// //
// //
// //   Future<void> sendMultipartOrJson({
// //     required String endpoint,
// //     required String token,
// //     required Map<String, dynamic> requestBody,
// //     List<MapEntry<String, File>>? files,
// //     required Function(Map<String, dynamic>) onSuccess,
// //     required Function(dynamic) onError,
// //     Duration connectTimeout = const Duration(seconds: 30),
// //     Duration sendTimeout = const Duration(seconds: 120),
// //     Duration receiveTimeout = const Duration(seconds: 120),
// //     Function(int sent, int total)? onSendProgress,
// //   }) async {
// //     final dio = Dio(BaseOptions(
// //       connectTimeout: connectTimeout,
// //       sendTimeout: sendTimeout,
// //       receiveTimeout: receiveTimeout,
// //     ));
// //
// //     final url = "${AppConstants.baseUrl}/$endpoint";
// //
// //     // Always include token
// //     requestBody['token'] = token;
// //
// //     try {
// //       if (files != null && files.isNotEmpty) {
// //         // ----------------------------
// //         // Multipart upload
// //         // ----------------------------
// //         final formMap = {...requestBody};
// //         for (var fileEntry in files) {
// //           final file = fileEntry.value;
// //           final fileName = file.path.split('/').last;
// //           formMap[fileEntry.key] =
// //           await MultipartFile.fromFile(file.path, filename: fileName);
// //         }
// //         final formData = FormData.fromMap(formMap);
// //
// //         final response = await dio.post(
// //           url,
// //           data: formData,
// //           options: Options(headers: {"Accept": "application/json"}),
// //           onSendProgress: onSendProgress,
// //         );
// //
// //         final decoded = response.data is String
// //             ? jsonDecode(response.data)
// //             : response.data;
// //         onSuccess(decoded as Map<String, dynamic>);
// //       } else {
// //         // ----------------------------
// //         // JSON POST (or fallback to x-www-form-urlencoded)
// //         // ----------------------------
// //         final response = await dio.post(
// //           url,
// //           data: jsonEncode(requestBody),
// //           options: Options(headers: {
// //             "Accept": "application/json",
// //             "Content-Type": "application/json",
// //           }),
// //         );
// //
// //         final decoded = response.data is String
// //             ? jsonDecode(response.data)
// //             : response.data;
// //         onSuccess(decoded as Map<String, dynamic>);
// //       }
// //     } on DioException catch (dioErr) {
// //       if (dioErr.response?.data != null) {
// //         try {
// //           final data = dioErr.response!.data;
// //           if (data is String) {
// //             final decoded = jsonDecode(data);
// //             onError(decoded['message'] ?? data);
// //           } else if (data is Map) {
// //             onError(data['message'] ?? dioErr.message);
// //           } else {
// //             onError(dioErr.message);
// //           }
// //         } catch (_) {
// //           onError(dioErr.message);
// //         }
// //       } else {
// //         onError(dioErr.message);
// //       }
// //     } catch (e) {
// //       onError(e.toString());
// //     }
// //   }
// //
// //
// //   Future<T> getSecureRequest<T>(
// //       String endpoint, {
// //         Map<String, dynamic>? queryParams,
// //         required T Function(dynamic) onSuccess,
// //         bool includeTokenInQuery = false, // if true, token is sent in query
// //       }) async {
// //     final token = await _getToken();
// //     if (token == null || token.isEmpty) {
// //       throw Exception('No token available. Please log in again.');
// //     }
// //
// //     // Merge query params and optionally include token in query
// //     final params = {
// //       if (queryParams != null) ...queryParams,
// //       if (includeTokenInQuery) 'token': token,
// //     };
// //
// //     // Set headers: send Bearer if token not in query
// //     final headers = {
// //       'Content-Type': 'application/json',
// //       'Accept': 'application/json',
// //       if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
// //     };
// //
// //     try {
// //       final response = await DioUtils().dio.get(
// //         '${AppConstants.baseUrl}/$endpoint',
// //         queryParameters: params,
// //         options: Options(headers: headers),
// //       );
// //
// //       // Dio automatically parses JSON if responseType is JSON
// //       return onSuccess(response.data);
// //     } catch (e) {
// //       // Handle Dio errors uniformly
// //       throw Exception('Network request failed: $e');
// //     }
// //   }
// //
// //   Future<Map<String, dynamic>> fetchSecureItems<T>(
// //       String endpoint,
// //       T Function(Map<String, dynamic>) fromJson, {
// //         Map<String, dynamic>? queryParams,
// //         bool includeTokenInQuery = false, // default: false => send token as Bearer
// //       }) async {
// //     return await getSecureRequest<Map<String, dynamic>>(
// //       endpoint,
// //       queryParams: queryParams,
// //       onSuccess: (responseData) {
// //         // Directly return Map<String, dynamic>
// //         return responseData as Map<String, dynamic>;
// //       },
// //       includeTokenInQuery: includeTokenInQuery,
// //     );
// //   }
// //
// //   Future<T> postRequestSignup<T>(
// //       String endpoint, {
// //         required Map<String, dynamic> body,
// //         required T Function(dynamic) onSuccess,
// //         bool includeTokenInBody = false, // optional if needed later
// //       }) async {
// //
// //     final url = '${AppConstants.baseUrl}/$endpoint';
// //     debugPrint("📡 Posting to: $url");
// //
// //     debugPrint("📦 Request body: $body");
// //
// //     final dio = DioUtils().dio;
// //
// //     try {
// //       final response = await dio.post(
// //         url,
// //         data: body,
// //         options: Options(
// //           headers: {
// //             'Content-Type': 'application/json',
// //           },
// //         ),
// //       );
// //
// //       debugPrint("✅ HTTP Status: ${response.statusCode}");
// //       debugPrint("📥 Response Body: ${response.data}");
// //
// //       final data = response.data;
// //
// //       // 🔥 BACKWARD-COMPATIBLE NORMALIZATION
// //       if (data is String) {
// //         try {
// //           final decoded = json.decode(data);
// //           return onSuccess(decoded);
// //         } catch (_) {
// //           return onSuccess(data);
// //         }
// //       }
// //
// //       return onSuccess(data);
// //
// //     } catch (e) {
// //       debugPrint("❌ Error during API submission: $e");
// //       throw Exception(ApiErrorUtils.handleDioError(e));
// //     }
// //   }
// //
// // }
//

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Utils/api_error_utils.dart';
import '../Utils/constants.dart';
import '../Utils/dio_utils.dart';
import '../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';

class ApiService {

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

  dynamic _handleResponse(http.Response response) {
    return ApiErrorUtils.handleHttpResponse(response);
  }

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

    final dio = DioUtils().dio;

    final Map<String, dynamic> qp = {
      if (queryParams != null) ...queryParams,
      if (includeTokenInQuery) 'token': token,
    };

    final headers = {
      'Content-Type': 'application/json',
      if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
    };

    try {
      final response = await dio.get(
        '${AppConstants.baseUrl}/$endpoint',
        queryParameters: qp.isEmpty ? null : qp,
        options: Options(headers: headers),
      );



      final data = response.data;

      // 🔹 BACKWARD-COMPATIBLE NORMALIZATION
      if (data is String) {
        try {
          final decoded = json.decode(data);
          return onSuccess(decoded);
        } catch (_) {
          // Not JSON → return as-is
          return onSuccess(data);
        }
      }
      return onSuccess(data);
    } on DioException catch (e) {
      // final statusCode = e.response?.statusCode;
      // final message = e.response?.data ?? e.message;
      // throw Exception('GET failed ($statusCode): $message');
      throw Exception(ApiErrorUtils.handleDioError(e));
    } catch (e) {
      // throw Exception('Unexpected error: $e');
      throw Exception(ApiErrorUtils.handleDioError(e));
    }
  }


  // // ✅ NEW GET method for external endpoints (e.g., Waybill URL)
  // Future<T> getFromExternal<T>({
  //   required String baseUrl,
  //   required String endpoint,
  //   Map<String, dynamic>? queryParams,
  //   required T Function(dynamic) onSuccess,
  // }) async {
  //   final uri = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParams);
  //
  //   final response = await http.get(uri, headers: {
  //     'Content-Type': 'application/json',
  //   });
  //
  //   final responseData = _handleResponse(response);
  //   return onSuccess(responseData);
  // }
  //
  // Future<T> postWithQueryParamsToExternal<T>({
  //   required String baseUrl,
  //   required String endpoint,
  //   required Map<String, dynamic> queryParams,
  //   required T Function(dynamic) onSuccess,
  // }) async {
  //   final uri = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParams);
  //
  //   final response = await http.post(
  //     uri,
  //     headers: {'Content-Type': 'application/json'},
  //   );
  //
  //   final responseData = _handleResponse(response);
  //   return onSuccess(responseData);
  // }





  // Generic POST request

  Future<T> fetchFromExternal<T>({
    required String baseUrl,
    required String endpoint,
    required Map<String, dynamic> queryParams,
    required T Function(dynamic) onSuccess,
    bool usePost = false,
  }) async {
    final url = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParams);
    final headers = {'Content-Type': 'application/json'};

    http.Response response;

    if (usePost) {
      response = await http.post(url, headers: headers);
    } else {
      response = await http.get(url, headers: headers);
    }

    final data = _handleResponse(response); // Your existing response handler
    return onSuccess(data);
  }



  // Future<T> postRequest<T>(
  //     String endpoint, {
  //       required Map<String, dynamic> body,
  //       required T Function(dynamic) onSuccess,
  //       bool includeTokenInBody = false,
  //     }) async {
  //   final token = await _getToken();
  //   if (token == null || token.isEmpty) {
  //     throw Exception('No token available. Please log in again.');
  //   }
  //
  //   final url = Uri.parse('${AppConstants.baseUrl}/$endpoint');
  //   final headers = {
  //     'Content-Type': 'application/json',
  //     'Authorization': 'Bearer $token',
  //   };
  //
  //   if (includeTokenInBody) {
  //     body['token'] = token;
  //   }
  //
  //   final response = await http.post(
  //     url,
  //     headers: headers,
  //     body: json.encode(body),
  //   );
  //   final responseData = _handleResponse(response);
  //   return onSuccess(responseData);
  // }


  Future<T> postRequest<T>(
      String endpoint, {
        required Map<String, dynamic> body,
        required T Function(dynamic) onSuccess,
        bool includeTokenInBody = false,
      }) async {
    final token = await _getToken();
    print("Token: $token");
    if (token == null || token.isEmpty) {
      throw Exception('No token available. Please log in again.');
    }

    final url = '${AppConstants.baseUrl}/$endpoint';
    print("Posting to: $url");

    if (includeTokenInBody) {
      body['token'] = token;
    }
    print("Request body with token: $body");

    final dio = DioUtils().dio;

    try {
      final response = await dio.post(
        url,
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      print("HTTP Status: ${response.statusCode}");
      print("Response Body: ${response.data}");

      final data = response.data;

      // 🔥 BACKWARD-COMPATIBLE NORMALIZATION
      if (data is String) {
        try {
          final decoded = json.decode(data);
          return onSuccess(decoded);
        } catch (_) {
          // Not JSON → return as-is (old modules may expect String)
          return onSuccess(data);
        }
      }

      // return onSuccess(response.data);
      return onSuccess(data);
    } catch (e) {
      print("Error during API submission: $e");
      throw Exception(ApiErrorUtils.handleDioError(e));
      // rethrow;
    }
  }

  Future<T> postRequestWithoutToken<T>(
      String endpoint, {
        required Map<String, dynamic> body,
        required T Function(dynamic) onSuccess,
      }) async {
    final url = Uri.parse('${AppConstants.baseUrl}/$endpoint');

    final headers = {
      'Content-Type': 'application/json',
    };

    final response = await http.post(
      url,
      headers: headers,
      body: json.encode(body),
    );

    final responseData = _handleResponse(response);
    return onSuccess(responseData);
  }

  ///post function for forgot password
  Future<T> publicPostRequest<T>(
      String endpoint, {
        required Map<String, dynamic> body,
        required T Function(dynamic) onSuccess,
      }) async {

    final url = '${AppConstants.baseUrl}/$endpoint';
    print("Public POST to: $url");
    print("Request body: $body");

    final dio = DioUtils().dio;

    try {
      final response = await dio.post(
        url,
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      print("HTTP Status: ${response.statusCode}");
      print("Response Body: ${response.data}");

      final data = response.data;

      if (data is String) {
        try {
          final decoded = json.decode(data);
          return onSuccess(decoded);
        } catch (_) {
          return onSuccess(data);
        }
      }

      return onSuccess(data);

    } catch (e) {
      print("Public API Error: $e");
      throw Exception(ApiErrorUtils.handleDioError(e));
    }
  }

  // Fetch items (specific for drivers)
  // Future<Map<String, dynamic>> fetchItems<T>(
  //     String endpoint,
  //     T Function(Map<String, dynamic>) fromJson, {
  //       Map<String, dynamic>? queryParams,
  //       bool includeTokenInQuery = false,
  //     }) async {
  //   return await getRequest<Map<String, dynamic>>(
  //     endpoint,
  //     queryParams: queryParams,
  //     onSuccess: (responseData) {
  //       return responseData;
  //     },
  //     includeTokenInQuery: includeTokenInQuery,
  //   );
  // }

  Future<T> fetchItems<T>(
      String endpoint,
      T Function(Map<String, dynamic>) fromJson, {
        Map<String, dynamic>? queryParams,
        bool includeTokenInQuery = false,
      }) async {
    return await getRequest<T>(
      endpoint,
      queryParams: queryParams,
      includeTokenInQuery: includeTokenInQuery,
      onSuccess: (responseData) {
        if (responseData is Map<String, dynamic>) {
          return fromJson(responseData);
        }
        throw Exception('Invalid response format');
      },
    );
  }


  // Future<void> sendMultipartDataWithFiles({
  //   required String endpoint,
  //   required String token,
  //   required Map<String, dynamic> requestBody,
  //   List<MapEntry<String, File>>? files,
  //   required Function(Map<String, dynamic>) onSuccess,
  //   // required Function(String) onError,
  //   required Function(dynamic) onError,
  // }) async {
  //   final dio = Dio();
  //   final url = "$baseUrl/$endpoint";
  //
  //   try {
  //     debugPrint("🔑 Sending Token in Body: $token");
  //
  //     // Include token in request body
  //     requestBody["token"] = token;
  //
  //     // Create FormData
  //     // FormData formData = FormData.fromMap(requestBody);
  //     FormData formData = FormData();
  //     requestBody.forEach((key, value) {
  //       formData.fields.add(MapEntry(key, value?.toString() ?? ''));
  //     });
  //
  //
  //     // Attach files if available
  //     if (files != null && files.isNotEmpty) {
  //       for (var fileEntry in files) {
  //         File file = fileEntry.value;
  //         String fileName = file.path.split('/').last;
  //
  //         debugPrint("📂 Attaching File: ${fileEntry.key} - $fileName");
  //
  //         formData.files.add(
  //           MapEntry(
  //             fileEntry.key,
  //             await MultipartFile.fromFile(file.path, filename: fileName),
  //           ),
  //         );
  //       }
  //     }
  //
  //     debugPrint("🌍 API URL: $url");
  //     debugPrint("📜 Request Data: ${formData.fields}");
  //     debugPrint("📂 Attached Files: ${files?.map((f) => "${f.key}: ${f.value.path}").toList()}");
  //
  //     final response = await dio.post(
  //       url,
  //       data: formData,
  //       options: Options(
  //         headers: {
  //           "Accept": "application/json",
  //           "Content-Type": "multipart/form-data",
  //         },
  //       ),
  //     );
  //
  //     debugPrint("📩 Response Status: ${response.statusCode}");
  //     debugPrint("📩 Response Data: ${response.data}");
  //
  //     // if (response.statusCode == 200 && response.data != null) {
  //     //   onSuccess(response.data);
  //     // } else {
  //     //   onError("API Error: ${response.statusCode} - ${response.data}");
  //     // }
  //     if (response.statusCode == 200 && response.data != null) {
  //       try {
  //         final data = response.data;
  //
  //         // Parse string response to JSON if necessary
  //         final decoded = data is String ? jsonDecode(data) : data;
  //
  //         onSuccess(decoded as Map<String, dynamic>);
  //       } catch (e) {
  //         debugPrint("🚨 JSON parsing failed: $e");
  //         onError("Failed to parse server response.");
  //       }
  //     } else {
  //       onError("API Error: ${response.statusCode} - ${response.data}");
  //     }
  //
  //   } on DioException catch (dioErr) {
  //     debugPrint("🚨 DioException: ${dioErr.message}");
  //     debugPrint("📡 Dio response: ${dioErr.response?.data}");
  //     onError("Dio error: ${dioErr.message}");
  //   }catch (e) {
  //     debugPrint("🚨 Exception: $e");
  //     onError(e);
  //   }
  // }

  Future<void> sendMultipartDataWithFiles({
    required String endpoint,
    required String token,
    required Map<String, dynamic> requestBody,
    List<MapEntry<String, File>>? files,
    // required Function(Map<String, dynamic>) onSuccess,
    required Function(dynamic) onSuccess,
    required Function(dynamic) onError,
    Duration connectTimeout = const Duration(seconds: 30),
    Duration sendTimeout = const Duration(seconds: 120),
    Duration receiveTimeout = const Duration(seconds: 120),
    Function(int sent, int total)? onSendProgress,
  }) async {
    // final dio = Dio(BaseOptions(
    //   connectTimeout: const Duration(seconds: 30),
    //   sendTimeout : const Duration(seconds: 120),
    //   receiveTimeout: const Duration(seconds: 120),
    // ));
    // final dio = Dio(BaseOptions(
    //   connectTimeout: connectTimeout,
    //   sendTimeout: sendTimeout,
    //   receiveTimeout: receiveTimeout,
    // ));

    final dio = DioUtils().dio;

    final url = "${AppConstants.baseUrl}/$endpoint";
    try {
      debugPrint("🔑 Sending Token in Body: $token");

      // Include token in the body
      requestBody['token'] = token;

      // Prepare file entries
      final formMap = <String, dynamic>{...requestBody};
      if (files != null) {
        for (var fileEntry in files) {
          final file = fileEntry.value;
          final fileName = file.path.split('/').last;
          debugPrint("📂 Attaching File: ${fileEntry.key} - $fileName");

          formMap[fileEntry.key] =
          await MultipartFile.fromFile(file.path, filename: fileName);
        }
      }

      final formData = FormData.fromMap(formMap);

      debugPrint("🌍 API URL: $url");
      debugPrint("📜 FormData Fields: ${formData.fields}");
      debugPrint("📂 Attached Files: ${formData.files.map((e) => e.key).toList()}");

      final response = await dio.post(
        url,
        data: formData,
        options: Options(headers: {
          "Accept": "application/json",
        }),
        onSendProgress: onSendProgress,
      );

      debugPrint("📩 Response Status: ${response.statusCode}");
      debugPrint("📩 Response Data: ${response.data}");

      // if (response.statusCode == 200 && response.data != null) {
      //   final decoded =
      //   response.data is String ? jsonDecode(response.data) : response.data;
      //   onSuccess(decoded as Map<String, dynamic>);
      // } else {
      //   onError("API Error: ${response.statusCode} - ${response.data}");
      // }

      // 🔥 BACKWARD-COMPATIBLE NORMALIZATION
      final data = response.data;
      if (data is String) {
        try {
          final decoded = jsonDecode(data);
          onSuccess(decoded);
        } catch (_) {
          // Not JSON → return as-is
          onSuccess(data);
        }
      } else {
        onSuccess(data);
      }
    }
    // on DioException catch (dioErr) {
    //   debugPrint("🚨 DioException: ${dioErr.type}");
    //   debugPrint("🚨 DioException Message: ${dioErr.message}");
    //   debugPrint("🚨 DioException Response: ${dioErr.response?.data}");
    //
    //   final errorMessage = ApiErrorUtils.handleDioError(dioErr);
    //   onError(errorMessage);
    //
    // }
    on DioException catch (dioErr) {
      print("DioException: ${dioErr.type}");
      print("DioException Message: ${dioErr.message}");
      print("DioException Response: ${dioErr.response?.data}");

      // ✅ Server ka actual message extract karo (409 duplicate ke liye)
      final responseData = dioErr.response?.data;
      if (responseData != null) {
        try {
          final data = responseData is String ? jsonDecode(responseData) : responseData;
          if (data is Map && data.containsKey('message')) {
            onError(data['message']);
            return;
          }
        } catch (_) {}
      }

      final errorMessage = ApiErrorUtils.handleDioError(dioErr);
      onError(errorMessage);
    } catch (e) {
      // General exception
      // debugPrint("🚨 General Exception: $e");
      // onError(e.toString());

      final message = e.toString().replaceFirst('Exception: ', '');
      debugPrint("🚨 General Exception handled: $message");
      onError(message);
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


  Future<void> sendMultipartOrJson({
    required String endpoint,
    required String token,
    required Map<String, dynamic> requestBody,
    List<MapEntry<String, File>>? files,
    required Function(Map<String, dynamic>) onSuccess,
    required Function(dynamic) onError,
    Duration connectTimeout = const Duration(seconds: 30),
    Duration sendTimeout = const Duration(seconds: 120),
    Duration receiveTimeout = const Duration(seconds: 120),
    Function(int sent, int total)? onSendProgress,
  }) async {
    final dio = Dio(BaseOptions(
      connectTimeout: connectTimeout,
      sendTimeout: sendTimeout,
      receiveTimeout: receiveTimeout,
    ));

    final url = "${AppConstants.baseUrl}/$endpoint";

    // Always include token
    requestBody['token'] = token;

    try {
      if (files != null && files.isNotEmpty) {
        // ----------------------------
        // Multipart upload
        // ----------------------------
        final formMap = {...requestBody};
        for (var fileEntry in files) {
          final file = fileEntry.value;
          final fileName = file.path.split('/').last;
          formMap[fileEntry.key] =
          await MultipartFile.fromFile(file.path, filename: fileName);
        }
        final formData = FormData.fromMap(formMap);

        final response = await dio.post(
          url,
          data: formData,
          options: Options(headers: {"Accept": "application/json"}),
          onSendProgress: onSendProgress,
        );

        final decoded = response.data is String
            ? jsonDecode(response.data)
            : response.data;
        onSuccess(decoded as Map<String, dynamic>);
      } else {
        // ----------------------------
        // JSON POST (or fallback to x-www-form-urlencoded)
        // ----------------------------
        final response = await dio.post(
          url,
          data: jsonEncode(requestBody),
          options: Options(headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          }),
        );

        final decoded = response.data is String
            ? jsonDecode(response.data)
            : response.data;
        onSuccess(decoded as Map<String, dynamic>);
      }
    } on DioException catch (dioErr) {
      if (dioErr.response?.data != null) {
        try {
          final data = dioErr.response!.data;
          if (data is String) {
            final decoded = jsonDecode(data);
            onError(decoded['message'] ?? data);
          } else if (data is Map) {
            onError(data['message'] ?? dioErr.message);
          } else {
            onError(dioErr.message);
          }
        } catch (_) {
          onError(dioErr.message);
        }
      } else {
        onError(dioErr.message);
      }
    } catch (e) {
      onError(e.toString());
    }
  }


  Future<T> getSecureRequest<T>(
      String endpoint, {
        Map<String, dynamic>? queryParams,
        required T Function(dynamic) onSuccess,
        bool includeTokenInQuery = false, // if true, token is sent in query
      }) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No token available. Please log in again.');
    }

    // Merge query params and optionally include token in query
    final params = {
      if (queryParams != null) ...queryParams,
      if (includeTokenInQuery) 'token': token,
    };

    // Set headers: send Bearer if token not in query
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
    };

    try {
      final response = await DioUtils().dio.get(
        '${AppConstants.baseUrl}/$endpoint',
        queryParameters: params,
        options: Options(headers: headers),
      );

      // Dio automatically parses JSON if responseType is JSON
      return onSuccess(response.data);
    } catch (e) {
      // Handle Dio errors uniformly
      throw Exception('Network request failed: $e');
    }
  }

  Future<Map<String, dynamic>> fetchSecureItems<T>(
      String endpoint,
      T Function(Map<String, dynamic>) fromJson, {
        Map<String, dynamic>? queryParams,
        bool includeTokenInQuery = false, // default: false => send token as Bearer
      }) async {
    return await getSecureRequest<Map<String, dynamic>>(
      endpoint,
      queryParams: queryParams,
      onSuccess: (responseData) {
        // Directly return Map<String, dynamic>
        return responseData as Map<String, dynamic>;
      },
      includeTokenInQuery: includeTokenInQuery,
    );
  }

  Future<T> postRequestSignup<T>(
      String endpoint, {
        required Map<String, dynamic> body,
        required T Function(dynamic) onSuccess,
        bool includeTokenInBody = false, // optional if needed later
      }) async {

    final url = '${AppConstants.baseUrl}/$endpoint';
    debugPrint("📡 Posting to: $url");

    debugPrint("📦 Request body: $body");

    final dio = DioUtils().dio;

    try {
      final response = await dio.post(
        url,
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      debugPrint("✅ HTTP Status: ${response.statusCode}");
      debugPrint("📥 Response Body: ${response.data}");

      final data = response.data;

      // 🔥 BACKWARD-COMPATIBLE NORMALIZATION
      if (data is String) {
        try {
          final decoded = json.decode(data);
          return onSuccess(decoded);
        } catch (_) {
          return onSuccess(data);
        }
      }

      return onSuccess(data);

    } catch (e) {
      debugPrint("❌ Error during API submission: $e");
      throw Exception(ApiErrorUtils.handleDioError(e));
    }
  }

}





