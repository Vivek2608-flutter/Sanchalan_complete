import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Utils/constants.dart';
import '../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';

class ApiService {
  ///main URL(Live URL)
  // static const String baseUrl =   'https://dtc.qtloads.com/camapi/webapi/api';

  ///UAT URL 1
  // static const String baseUrl = 'https://uat.dms.qtloads.com/camapi/webapi/api';

  ///UAT URL 2
  // static const String baseUrl = 'https://uat.dms.qtloads.com/camapi/webapi/testing-live-app';

  ///localhost URL
  // static const String baseUrl = 'http://10.0.2.2/qtloads_dtcLive/camapi/webapi/api';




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

  // Map<String, dynamic> _handleResponse(http.Response response) {
  //   if (response.statusCode == 200 || response.statusCode == 201) {
  //     return {
  //       'statusCode': response.statusCode,
  //       'body': json.decode(response.body),
  //     };
  //   } else if (response.statusCode == 401) {
  //     throw Exception('Unauthorized. Token is invalid or expired.');
  //   } else {
  //     throw Exception('Failed with status code ${response.statusCode}: ${response.body}');
  //   }
  // }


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

    final url = Uri.parse('${AppConstants.baseUrl}/$endpoint').replace(queryParameters: queryParameters);
    final headers = {
      'Content-Type': 'application/json',
      if (!includeTokenInQuery) 'Authorization': 'Bearer $token',
    };

    final response = await http.get(url, headers: headers);
    // 🔍 Print raw HTTP details

    final responseData = _handleResponse(response);
    return onSuccess(responseData);

    // final responseMap = _handleResponse(response);
    // final responseBody = responseMap['body'];
    //
    // print("📥 Status Code: ${responseMap['statusCode']}");
    // print("📥 Decoded Body: $responseBody");

    // return onSuccess(responseBody);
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

    final url = Uri.parse('${AppConstants.baseUrl}/$endpoint');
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
    required Function(Map<String, dynamic>) onSuccess,
    required Function(dynamic) onError,
  }) async {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    ));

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
      );

      debugPrint("📩 Response Status: ${response.statusCode}");
      debugPrint("📩 Response Data: ${response.data}");

      if (response.statusCode == 200 && response.data != null) {
        final decoded =
        response.data is String ? jsonDecode(response.data) : response.data;
        onSuccess(decoded as Map<String, dynamic>);
      } else {
        onError("API Error: ${response.statusCode} - ${response.data}");
      }
    } on DioException catch (dioErr) {
      debugPrint("🚨 DioException: ${dioErr.message}");
      debugPrint("📡 Dio Response: ${dioErr.response?.data}");
      onError(dioErr.response?.data ?? dioErr.toString());
    } catch (e) {
      debugPrint("🚨 General Exception: $e");
      onError(e.toString());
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





