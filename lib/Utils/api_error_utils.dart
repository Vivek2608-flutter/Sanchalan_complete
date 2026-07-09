import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

class ApiErrorUtils {
  /// 🔹 Handle Dio errors (GET / POST / Multipart)
  static String handleDioError(dynamic error) {
    if (error is DioException) {

      // 🔹 If server responded (400 / 404 / 500 etc.)
      if (error.response != null) {
        final data = error.response?.data;

        final message = _extractMessage(data);

        // ✅ Always prefer backend message
        if (message != null && message.isNotEmpty) {
          return message;
        }

        // Fallback ONLY if backend sent nothing
        return 'Request failed (${error.response?.statusCode})';
      }
      // Timeout & network
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Connection timeout. Please try again.';
        case DioExceptionType.sendTimeout:
          return 'Request timeout while sending data.';
        case DioExceptionType.receiveTimeout:
          return 'Server response timeout.';
        case DioExceptionType.connectionError:
          return 'No internet connection.';
        case DioExceptionType.cancel:
          return 'Request cancelled.';
        case DioExceptionType.badResponse:
          return _extractMessage(error.response?.data) ??
              'Server error (${error.response?.statusCode})';
        default:
          return error.message ?? 'Unexpected network error.';
      }
    }

    return error.toString();
  }

  /// 🔹 Handle http package responses
  static dynamic handleHttpResponse(http.Response response) {
    final body = response.body.trim();

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body.isEmpty) return null;
      return jsonDecode(body);
    }

    if (response.statusCode == 401) {
      throw Exception('Unauthorized. Session expired.');
    }

    final message = _extractMessage(body);
    throw Exception(message ?? 'Request failed (${response.statusCode})');
  }

  /// 🔹 Safely extract `message` from API response
  static String? _extractMessage(dynamic data) {
    try {
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map && decoded['message'] != null) {
          return decoded['message'].toString();
        }
        return data;
      }

      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (_) {}

    return null;
  }
}
