// import 'dart:convert';
// import 'dart:io';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// import 'api_service.dart';
// import 'device_service.dart';
//
// class PermissionService extends ChangeNotifier {
//   Set<int> _permissions = {};
//
//   Set<int> get permissions => _permissions;
//
//   /// Load permissions from SharedPreferences
//   Future<void> loadFromPrefs() async {
//     final prefs = await SharedPreferences.getInstance();
//     final String? jsonPermissions = prefs.getString('permissions');
//
//     if (jsonPermissions != null) {
//       final List<dynamic> raw = json.decode(jsonPermissions);
//       _permissions = raw
//           .map((e) => int.tryParse(e.toString()))
//           .where((e) => e != null)
//           .cast<int>()
//           .toSet();
//
//       print('Loaded permissions from prefs: $_permissions');
//       notifyListeners();
//     }
//   }
//
//   /// Initialize and store device ID (run once early in app)
//   // Future<void> initDeviceId() async {
//   //   final prefs = await SharedPreferences.getInstance();
//   //   final savedDeviceId = prefs.getString('deviceId');
//   //
//   //   if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
//   //     print('Device ID already saved: $savedDeviceId');
//   //     return;
//   //   }
//   //
//   //   final deviceInfo = DeviceInfoPlugin();
//   //   String? deviceId;
//   //
//   //   try {
//   //     if (Platform.isAndroid) {
//   //       final androidInfo = await deviceInfo.androidInfo;
//   //       deviceId = androidInfo.id;
//   //     } else if (Platform.isIOS) {
//   //       final iosInfo = await deviceInfo.iosInfo;
//   //       deviceId = iosInfo.identifierForVendor;
//   //     }
//   //
//   //     if (deviceId != null && deviceId.isNotEmpty) {
//   //       await prefs.setString('deviceId', deviceId);
//   //       print('Device ID saved: $deviceId');
//   //     } else {
//   //       throw Exception('Device ID could not be determined.');
//   //     }
//   //   } catch (e) {
//   //     print('Failed to retrieve device ID: $e');
//   //   }
//   // }
//
//   Future<void> initDeviceId() async {
//
//     final prefs = await SharedPreferences.getInstance();
//     final savedDeviceId = prefs.getString('deviceId');
//
//     /// If already stored, stop
//     if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
//       print('Device ID already saved: $savedDeviceId');
//       return;
//     }
//
//     try {
//
//       /// Ensure global device service is initialized
//       await DeviceService.init();
//
//       final deviceId = DeviceService.deviceId;
//
//       if (deviceId != null && deviceId.isNotEmpty) {
//
//         await prefs.setString('deviceId', deviceId);
//
//         print('Device ID saved: $deviceId');
//
//       } else {
//
//         throw Exception('Device ID could not be determined.');
//
//       }
//
//     } catch (e) {
//
//       print('Failed to retrieve device ID: $e');
//
//     }
//   }
//
//   /// Fetch permissions from backend API and save locally
//   // Future<void> fetchFromBackend() async {
//   //   try {
//   //     final prefs = await SharedPreferences.getInstance();
//   //     final email = prefs.getString('user_email');
//   //     String? deviceId = prefs.getString('deviceId');
//   //
//   //     if (deviceId == null || deviceId.isEmpty) {
//   //       print('Device ID missing. Attempting to generate...');
//   //       await initDeviceId();
//   //       deviceId = prefs.getString('deviceId');
//   //     }
//   //
//   //     print('Fetching permissions for: $email, $deviceId');
//   //
//   //     if (email == null || deviceId == null) {
//   //       throw Exception('Email or device ID missing from SharedPreferences.');
//   //     }
//   //
//   //     final List<int> freshPermissions = await ApiService().getRequest<List<int>>(
//   //       'get-permissionsNew',
//   //       queryParams: {
//   //         'user_email': email,
//   //         'device_id': deviceId,
//   //       },
//   //       onSuccess: (data) {
//   //         final rawList = data['permissions'] as List;
//   //
//   //         // Flatten, split comma-separated, parse to int, convert to 0-based
//   //         return rawList
//   //             .expand((e) => e.toString().split(','))
//   //             .map((e) => int.tryParse(e.trim()))
//   //             .where((index) => index != null && index > 0)
//   //             .map((index) => index! - 1)
//   //             .toList();
//   //       },
//   //     );
//   //
//   //     _permissions = freshPermissions.toSet();
//   //     await prefs.setString('permissions', json.encode(freshPermissions));
//   //     print('✅ Permissions fetched and saved: $_permissions');
//   //
//   //     notifyListeners();
//   //   } catch (e) {
//   //     print('❌ Error fetching permissions: $e');
//   //   }
//   // }
//
//   Future<void> fetchFromBackend() async {
//     try {
//
//       final prefs = await SharedPreferences.getInstance();
//       final email = prefs.getString('user_email');
//
//       /// Ensure device ID is initialized
//       await DeviceService.init();
//       final deviceId = DeviceService.deviceId;
//
//       print('Fetching permissions for: $email, $deviceId');
//
//       if (email == null || deviceId == null || deviceId.isEmpty) {
//         throw Exception('Email or device ID missing.');
//       }
//
//       final List<int> freshPermissions =
//       await ApiService().getRequest<List<int>>(
//         'get-permissionsNew',
//         queryParams: {
//           'user_email': email,
//           'device_id': deviceId,
//         },
//         onSuccess: (data) {
//
//           final rawList = data['permissions'] as List;
//
//           return rawList
//               .expand((e) => e.toString().split(','))
//               .map((e) => int.tryParse(e.trim()))
//               .where((index) => index != null && index > 0)
//               .map((index) => index! - 1)
//               .toList();
//         },
//       );
//
//       _permissions = freshPermissions.toSet();
//
//       await prefs.setString('permissions', json.encode(freshPermissions));
//
//       print('✅ Permissions fetched and saved: $_permissions');
//
//       notifyListeners();
//
//     } catch (e) {
//
//       print('❌ Error fetching permissions: $e');
//
//     }
//   }
//
// }

import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';

class PermissionService extends ChangeNotifier {
  Set<int> _permissions = {};

  Set<int> get permissions => _permissions;

  /// Load permissions from SharedPreferences
  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonPermissions = prefs.getString('permissions');

    if (jsonPermissions != null) {
      final List<dynamic> raw = json.decode(jsonPermissions);
      _permissions = raw
          .map((e) => int.tryParse(e.toString()))
          .where((e) => e != null)
          .cast<int>()
          .toSet();

      print('Loaded permissions from prefs: $_permissions');
      notifyListeners();
    }
  }

  /// Initialize and store device ID (run once early in app)
  Future<void> initDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDeviceId = prefs.getString('deviceId');

    if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
      print('Device ID already saved: $savedDeviceId');
      return;
    }

    final deviceInfo = DeviceInfoPlugin();
    String? deviceId;

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor;
      }

      if (deviceId != null && deviceId.isNotEmpty) {
        await prefs.setString('deviceId', deviceId);
        print('Device ID saved: $deviceId');
      } else {
        throw Exception('Device ID could not be determined.');
      }
    } catch (e) {
      print('Failed to retrieve device ID: $e');
    }
  }

  /// Fetch permissions from backend API and save locally
  Future<void> fetchFromBackend() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('user_email');
      String? deviceId = prefs.getString('deviceId');

      if (deviceId == null || deviceId.isEmpty) {
        print('Device ID missing. Attempting to generate...');
        await initDeviceId();
        deviceId = prefs.getString('deviceId');
      }

      print('Fetching permissions for: $email, $deviceId');

      if (email == null || deviceId == null) {
        throw Exception('Email or device ID missing from SharedPreferences.');
      }

      final List<int> freshPermissions = await ApiService().getRequest<List<int>>(
        'get-permissionsNew',
        queryParams: {
          'user_email': email,
          'device_id': deviceId,
        },
        onSuccess: (data) {
          final rawList = data['permissions'] as List;

          // Flatten, split comma-separated, parse to int, convert to 0-based
          return rawList
              .expand((e) => e.toString().split(','))
              .map((e) => int.tryParse(e.trim()))
              .where((index) => index != null && index > 0)
              .map((index) => index! - 1)
              .toList();
        },
      );

      _permissions = freshPermissions.toSet();
      await prefs.setString('permissions', json.encode(freshPermissions));
      print('✅ Permissions fetched and saved: $_permissions');

      notifyListeners();
    } catch (e) {
      print('❌ Error fetching permissions: $e');
    }
  }

}
