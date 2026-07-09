// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:dio/io.dart';

// class DioUtils {
//   // Singleton instance
//   static final DioUtils _instance = DioUtils._internal();
//   late final Dio dio;

//   factory DioUtils() => _instance;


//   DioUtils._internal() {
//     dio = Dio(BaseOptions(
//       connectTimeout: const Duration(milliseconds: 30000),
//       receiveTimeout: const Duration(milliseconds: 30000),
//       headers: {
//         "Accept": "application/json",
//       },
//     ));

//     // const bool bypassSSL = true; // ✅ Development only. Set false in production
//     const bool bypassSSL = false; // ✅ Development only. Set false in production

//     if (bypassSSL) {
//       (dio.httpClientAdapter as IOHttpClientAdapter).onHttpClientCreate =
//           (HttpClient client) {
//         client.badCertificateCallback =
//             (X509Certificate cert, String host, int port) => true;
//         return client;
//       };
//     }
//   }
// }
///
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:qtloads_sanchalan/views/Authentication/login_view.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../main.dart'; // navigatorKey ke liye — apna path adjust karo
//  // apna login screen path daalo
//
// class DioUtils {
//   static final DioUtils _instance = DioUtils._internal();
//   factory DioUtils() => _instance;
// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
//   late Dio dio;
// bool _isLoggingOut = false;
//   DioUtils._internal() {
//     dio = Dio(BaseOptions(
//       connectTimeout: const Duration(seconds: 30),
//       receiveTimeout: const Duration(seconds: 60),
//       sendTimeout: const Duration(seconds: 120),
//     ));
//
//     // ✅ Force Logout Interceptor — sab methods cover ho jayenge
//    dio.interceptors.add(
//   InterceptorsWrapper(
//
//     onResponse: (response, handler) async {
//
//       final data = response.data;
//
//       if (data is Map<String, dynamic>) {
//
//         final bool forceLogout =
//             data['force_logout'] == true;
//
//         if (forceLogout) {
//
//           debugPrint("🔴 Force Logout Triggered");
//
//           await _handleForceLogout();
//
//           return;
//         }
//       }
//
//       handler.next(response);
//     },
//
//     onError: (error, handler) async {
//
//       if (error.response?.statusCode == 401) {
//
//         debugPrint("🔴 401 Unauthorized");
//
//         await _handleForceLogout();
//
//         return;
//       }
//
//       handler.next(error);
//     },
//   ),
// );
//   }
//
//   Future<void> _handleForceLogout() async {
//   if (_isLoggingOut) return;
//
//   _isLoggingOut = true;
//
//   final prefs = await SharedPreferences.getInstance();
//
//   await prefs.clear();
//
//   navigatorKey.currentState?.pushAndRemoveUntil(
//     MaterialPageRoute(
//       builder: (_) => LoginView(),
//     ),
//     (route) => false,
//   );
// }
// }


import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

class DioUtils {
  static final DioUtils _instance = DioUtils._internal();

  late final Dio dio;

  factory DioUtils() => _instance;

  DioUtils._internal() {
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    const bool bypassSSL = true; // Development only

    if (bypassSSL) {
      (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
        final client = HttpClient();

        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) {
          print('⚠️ Bad certificate detected');
          print('Host: $host');
          print('Subject: ${cert.subject}');
          print('Issuer: ${cert.issuer}');
          return true;
        };

        return client;
      };
    }
  }
}