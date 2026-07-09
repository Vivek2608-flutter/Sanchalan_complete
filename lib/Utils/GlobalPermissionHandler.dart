// // import 'package:flutter/material.dart';
// // import 'package:permission_handler/permission_handler.dart';
// //
// // class GlobalPermissionHandler {
// //   // Request all necessary permissions
// //   static Future<void> requestAllPermissions() async {
// //     final permissionsToRequest = await _getPermissionsToRequest();
// //
// //     if (permissionsToRequest.isEmpty) {
// //       debugPrint("✅ All permissions are already granted.");
// //       return;
// //     }
// //
// //     final newStatuses = await permissionsToRequest.request();
// //
// //     // Log permission statuses
// //     newStatuses.forEach((permission, status) {
// //       debugPrint("Permission: $permission, Status: $status");
// //     });
// //
// //     // Handle permission results
// //     await _handlePermissionResults(newStatuses);
// //   }
// //
// //   // Check current permission statuses
// //   static Future<List<Permission>> _getPermissionsToRequest() async {
// //     final permissions = {
// //       Permission.camera,
// //       Permission.photos,
// //       Permission.videos,
// //       Permission.locationWhenInUse,
// //       Permission.manageExternalStorage,
// //     };
// //
// //     final permissionsToRequest = <Permission>[];
// //     for (var permission in permissions) {
// //       if (!(await permission.status).isGranted) {
// //         permissionsToRequest.add(permission);
// //       }
// //     }
// //     return permissionsToRequest;
// //   }
// //
// //   // Handle permission results
// //   static Future<void> _handlePermissionResults(Map<Permission, PermissionStatus> statuses) async {
// //     final allGranted = statuses.values.every((status) => status.isGranted);
// //     final permanentlyDenied = statuses.values.any((status) => status.isPermanentlyDenied);
// //
// //     if (allGranted) {
// //       debugPrint("✅ All requested permissions granted.");
// //     } else if (permanentlyDenied) {
// //       debugPrint("❌ Some permissions are permanently denied. Redirecting to settings...");
// //       await _showSettingsDialog();
// //     } else {
// //       debugPrint("⚠️ Some permissions were denied. Re-request may be needed.");
// //     }
// //   }
// //
// //   // Show settings dialog for permanently denied permissions
// //   static Future<void> _showSettingsDialog() async {
// //     await openAppSettings();
// //   }
// // }
//
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'dart:io';
//
// class GlobalPermissionHandler {
//   // Request all necessary permissions
//   static Future<void> requestAllPermissions() async {
//     try {
//       final permissionsToRequest = await _getPermissionsToRequest();
//
//       if (permissionsToRequest.isEmpty) {
//         debugPrint("✅ All permissions are already granted.");
//         return;
//       }
//
//       final newStatuses = await permissionsToRequest.request();
//       newStatuses.forEach((permission, status) {
//         debugPrint("📲 Permission: ${permission.toString().split('.').last}, Status: ${status.toString().split('.').last}");
//       });
//
//       await _handlePermissionResults(newStatuses);
//     } catch (e, stackTrace) {
//       debugPrint('❌ Error requesting permissions: $e');
//       debugPrint('Stack trace: $stackTrace');
//     }
//   }
//
//   // Request only storage permissions
//   static Future<bool> requestStoragePermission() async {
//     if (Platform.isAndroid) {
//       final androidVersion = await getAndroidVersion();
//       debugPrint('📱 Detected Android version: $androidVersion');
//
//       PermissionStatus status;
//
//       if (androidVersion >= 11) {
//         status = await Permission.manageExternalStorage.status;
//
//
//         if (!status.isGranted) {
//           status = await Permission.manageExternalStorage.request();
//         }
//       } else {
//         status = await Permission.storage.status;
//         // Also request install permission
//        // await Permission.requestInstallPackages.request();
//
//         if (!status.isGranted) {
//           debugPrint('🔹 Requesting STORAGE permission...');
//           status = await Permission.storage.request();
//         }
//         // Request INSTALL_PACKAGES permission separately
//         PermissionStatus installStatus = await Permission.requestInstallPackages.status;
//         if (!installStatus.isGranted) {
//           debugPrint('🔹 Requesting INSTALL_PACKAGES permission...');
//           installStatus = await Permission.requestInstallPackages.request();
//         }
//       }
//
//       if (status.isPermanentlyDenied) {
//         debugPrint('🚫 Permission permanently denied. Opening app settings...');
//         await openAppSettings();
//       }
//
//       debugPrint('📲 Permission: storage, Status: $status');
//       return status.isGranted;
//     }
//     return false; // Not Android, so skip permissions
//   }
//
//
//   static Future<List<Permission>> _getPermissionsToRequest() async {
//     final permissions = <Permission>{
//       Permission.camera,
//       Permission.locationWhenInUse,
//       if (Platform.isAndroid) ...await _getAndroidPermissions(),
//       if (Platform.isIOS) ...await _getIOSPermissions(),
//     };
//
//     final permissionsToRequest = <Permission>[];
//     for (var permission in permissions) {
//       if (!await permission.isGranted) {
//         permissionsToRequest.add(permission);
//       }
//     }
//     return permissionsToRequest;
//   }
//
//   static Future<Set<Permission>> _getAndroidPermissions() async {
//     final androidVersion = await GlobalPermissionHandler.getAndroidVersion();
//     debugPrint('📱 Detected Android version: $androidVersion');
//
//     if (androidVersion >= 13) {
//       return {
//         Permission.photos,
//         Permission.videos,
//         Permission.audio,
//       };
//     } else if (androidVersion >= 11) {
//       return {
//         Permission.manageExternalStorage,
//         Permission.accessMediaLocation,
//         Permission.requestInstallPackages,
//       };
//     } else {
//       return {
//         Permission.storage,
//       };
//     }
//   }
//
//
//   static Set<Permission> _getIOSPermissions() {
//     return {
//       Permission.photos,
//       Permission.videos,
//     };
//   }
//
//   // static int getAndroidVersion() {
//   //   try {
//   //     final rawVersion = Platform.operatingSystemVersion;
//   //     debugPrint('📱 Raw Android version string: $rawVersion');
//   //
//   //     // Match major Android version (after underscore, before a dot or non-digit)
//   //     final match = RegExp(r'_(\d+)(?:\.\d+)*').firstMatch(rawVersion);
//   //     final androidVersion = match != null ? int.parse(match.group(1)!) : 0;
//   //
//   //     debugPrint('✅ Parsed Android version: $androidVersion');
//   //     return androidVersion;
//   //   } catch (e) {
//   //     debugPrint('❌ Error parsing Android version: $e');
//   //     return 0; // Fallback to 0
//   //   }
//   // }
//
//   // Extract numeric Android version from raw string
//   static Future<String> getRawAndroidVersion() async {
//     final deviceInfo = DeviceInfoPlugin();
//     final androidInfo = await deviceInfo.androidInfo;
//     return androidInfo.version.release; // Returns something like "15"
//   }
//
//   static Future<int> getAndroidVersion() async {
//     if (Platform.isAndroid) {
//       final rawVersion = await GlobalPermissionHandler.getRawAndroidVersion();
//       debugPrint('📱 Raw Android version string: $rawVersion');
//
//       // Try to directly parse if it's just a number like "15"
//       final simpleVersion = int.tryParse(rawVersion);
//       if (simpleVersion != null) {
//         debugPrint('📱 Parsed simple Android version: $simpleVersion');
//         return simpleVersion;
//       }
//
//       // Enhanced regex for complex version strings like "CPH2467_15.0.0.400(EX01)"
//       final match = RegExp(r'_(\d+)(?:\.\d+)*').firstMatch(rawVersion);
//       final version = match != null ? int.tryParse(match.group(1) ?? '0') ?? 0 : 0;
//
//       debugPrint('📱 Parsed complex Android version: $version');
//       return version;
//     }
//     return 0;
//   }
//
//
//   static Future<void> _handlePermissionResults(Map<Permission, PermissionStatus> statuses) async {
//     final allGranted = statuses.values.every((status) => status.isGranted);
//     final permanentlyDenied = statuses.values.any((status) => status.isPermanentlyDenied);
//
//     if (allGranted) {
//       debugPrint("✅ All requested permissions granted.");
//     } else if (permanentlyDenied) {
//       debugPrint("⚠️ Some permissions permanently denied. Redirecting to app settings...");
//       await showSettingsDialog();
//     } else {
//       debugPrint("🚫 Some permissions denied. Please check app settings.");
//     }
//   }
//
//   static Future<void> showSettingsDialog() async {
//     final opened = await openAppSettings();
//     debugPrint(opened ? '⚙️ App settings opened.' : '❌ Failed to open app settings.');
//   }
// }

/// this is actual previous code

// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'dart:io';
//
// class GlobalPermissionHandler {
//   // Entry point to request all relevant permissions
//   static Future<void> requestAllPermissions() async {
//     try {
//       final permissionsToRequest = await _getPermissionsToRequest();
//
//       if (permissionsToRequest.isEmpty) {
//         debugPrint("✅ All permissions already granted.");
//         return;
//       }
//
//       final newStatuses = await permissionsToRequest.request();
//
//       newStatuses.forEach((permission, status) {
//         debugPrint(
//             "📲 Permission: ${permission.toString().split('.').last}, Status: ${status.toString().split('.').last}");
//       });
//
//       await _handlePermissionResults(newStatuses);
//     } catch (e, stackTrace) {
//       debugPrint('❌ Error requesting permissions: $e');
//       debugPrint('Stack trace: $stackTrace');
//     }
//   }
//
//   // Request storage/media access permission specifically
//   static Future<bool> requestStoragePermission() async {
//     if (!Platform.isAndroid) return true; // iOS or other platforms: assume granted or handled differently
//
//     final androidVersion = await getAndroidVersion();
//     debugPrint('📱 Android version: $androidVersion');
//
//     Map<Permission, PermissionStatus> result;
//
//     if (androidVersion >= 33) {
//       // Android 13+ - request only photos permission (no audio/video)
//       result = await [
//         Permission.photos,
//       ].request();
//     } else {
//       // Android 12 and below - request legacy storage permission
//       result = await [
//         Permission.storage,
//       ].request();
//     }
//
//     final allGranted = result.values.every((status) => status.isGranted);
//
//     if (!allGranted && result.values.any((s) => s.isPermanentlyDenied)) {
//       debugPrint('🚫 Permissions permanently denied. Opening settings...');
//       await openAppSettings();
//     }
//
//     return allGranted;
//   }
//
//   // Determine which permissions need to be requested depending on platform and Android version
//   static Future<List<Permission>> _getPermissionsToRequest() async {
//     final androidVersion = await getAndroidVersion();
//
//     final permissions = <Permission>[
//       Permission.camera,
//       Permission.locationWhenInUse,
//       if (Platform.isAndroid)
//         if (androidVersion >= 33) ...[
//           // Android 13+: only photos, no audio or videos
//           Permission.photos,
//         ] else
//         // Android 12 and below: legacy storage permission
//           Permission.storage,
//       if (Platform.isIOS) ...[
//         Permission.photos,
//       ],
//     ];
//
//     final permissionsToRequest = <Permission>[];
//     for (final permission in permissions) {
//       if (!await permission.isGranted) {
//         permissionsToRequest.add(permission);
//       }
//     }
//     return permissionsToRequest;
//   }
//
//   // Handle results of permission requests
//   static Future<void> _handlePermissionResults(
//       Map<Permission, PermissionStatus> statuses) async {
//     final allGranted = statuses.values.every((status) => status.isGranted);
//     final permanentlyDenied = statuses.values.any((status) => status.isPermanentlyDenied);
//
//     if (allGranted) {
//       debugPrint("✅ All requested permissions granted.");
//     } else if (permanentlyDenied) {
//       debugPrint("⚠️ Some permissions permanently denied. Redirecting to app settings...");
//       await showSettingsDialog();
//     } else {
//       debugPrint("🚫 Some permissions denied. Please check app settings.");
//     }
//   }
//
//   static Future<void> showSettingsDialog() async {
//     final opened = await openAppSettings();
//     debugPrint(opened ? '⚙️ App settings opened.' : '❌ Failed to open app settings.');
//   }
//
//   // Get raw Android version string, e.g. "15"
//   static Future<String> getRawAndroidVersion() async {
//     final deviceInfo = DeviceInfoPlugin();
//     final androidInfo = await deviceInfo.androidInfo;
//     return androidInfo.version.release;
//   }
//
//   // Parse Android version as int for easier comparisons
//   static Future<int> getAndroidVersion() async {
//     if (Platform.isAndroid) {
//       final rawVersion = await getRawAndroidVersion();
//       debugPrint('📱 Raw Android version string: $rawVersion');
//       final simpleVersion = int.tryParse(rawVersion);
//       debugPrint('📱 Parsed simple Android version: $simpleVersion');
//       return simpleVersion ?? 0;
//     }
//     return 0;
//   }
// }


// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// import 'dart:io';
// import 'package:permission_handler/permission_handler.dart';
//
// class GlobalPermissionHandler {
//   /// Entry point to request all relevant permissions
//   static Future<void> requestAllPermissions() async {
//     try {
//       final permissionsToRequest = await _getPermissionsToRequest();
//
//       if (permissionsToRequest.isEmpty) {
//         debugPrint("✅ All permissions already granted.");
//         return;
//       }
//
//       final newStatuses = await permissionsToRequest.request();
//
//       newStatuses.forEach((permission, status) {
//         debugPrint(
//           "📲 Permission: ${permission.toString().split('.').last}, "
//               "Status: ${status.toString().split('.').last}",
//         );
//       });
//
//       await _handlePermissionResults(newStatuses);
//     } catch (e, stackTrace) {
//       debugPrint('❌ Error requesting permissions: $e');
//       debugPrint('Stack trace: $stackTrace');
//     }
//   }
//
//   /// Request storage/media access permission specifically
//   /// - Android 13+ uses photos permission only
//   /// - Android 11 & 12 use legacy storage permission
//   /// - iOS uses photos permission
//   static Future<bool> requestStoragePermission() async {
//     if (Platform.isAndroid) {
//       final androidVersion = await getAndroidVersion();
//       debugPrint('📱 Android version detected: $androidVersion');
//
//       Map<Permission, PermissionStatus> result;
//
//       if (androidVersion >= 33) {
//         // Android 13+ - request all granular media permissions (photos, videos, audio)
//         result = await [
//           Permission.photos,
//           Permission.videos,
//           Permission.audio,
//         ].request();
//       } else if (androidVersion >= 23) {
//         // Android 6 to 12 - request legacy storage permission
//         result = await [Permission.storage].request();
//       } else {
//         // Below Android 6 - permissions granted at install time
//         return true;
//       }
//
//       final allGranted = result.values.every((status) => status.isGranted);
//
//       if (!allGranted && result.values.any((s) => s.isPermanentlyDenied)) {
//         debugPrint('🚫 Storage permission permanently denied, opening app settings...');
//         await openAppSettings();
//       }
//
//       return allGranted;
//     } else if (Platform.isIOS) {
//       // On iOS, request photos permission
//       final status = await Permission.photos.status;
//       if (!status.isGranted) {
//         final result = await Permission.photos.request();
//         if (result.isPermanentlyDenied) {
//           await openAppSettings();
//         }
//         return result.isGranted;
//       }
//       return true;
//     } else {
//       // Other platforms - assume granted
//       return true;
//     }
//   }
//
//   static Future<List<Permission>> _getPermissionsToRequest() async {
//     final androidVersion = await getAndroidVersion();
//
//     final permissions = <Permission>[
//       Permission.camera,
//       Permission.locationWhenInUse,
//       if (Platform.isAndroid)
//         if (androidVersion >= 33)
//           ...[
//             Permission.photos,
//             Permission.videos,
//             Permission.audio,
//           ]
//         else
//           Permission.storage,
//       if (Platform.isIOS) Permission.photos,
//     ];
//
//     final permissionsToRequest = <Permission>[];
//     for (final permission in permissions) {
//       if (!await permission.isGranted) {
//         permissionsToRequest.add(permission);
//       }
//     }
//     return permissionsToRequest;
//   }
//
//
//   /// Handle the results of permission requests
//   static Future<void> _handlePermissionResults(
//       Map<Permission, PermissionStatus> statuses) async {
//     final allGranted = statuses.values.every((status) => status.isGranted);
//     final permanentlyDenied = statuses.values.any((status) => status.isPermanentlyDenied);
//
//     if (allGranted) {
//       debugPrint("✅ All requested permissions granted.");
//     } else if (permanentlyDenied) {
//       debugPrint("⚠️ Some permissions permanently denied. Prompting user to open app settings...");
//       await showSettingsDialog();
//     } else {
//       debugPrint("🚫 Some permissions denied. User can retry or open settings.");
//     }
//   }
//
//   /// Show a dialog or directly open app settings for the user to manually enable permissions
//   static Future<void> showSettingsDialog() async {
//     final opened = await openAppSettings();
//     debugPrint(opened ? '⚙️ App settings opened.' : '❌ Failed to open app settings.');
//   }
//
//   /// Get raw Android version string, e.g. "15"
//   static Future<String> getRawAndroidVersion() async {
//     final deviceInfo = DeviceInfoPlugin();
//     final androidInfo = await deviceInfo.androidInfo;
//     return androidInfo.version.release;
//   }
//
//   /// Parse Android version as int for easier comparisons
//   static Future<int> getAndroidVersion() async {
//     if (Platform.isAndroid) {
//       final rawVersion = await getRawAndroidVersion();
//       debugPrint('📱 Raw Android version string: $rawVersion');
//       final simpleVersion = int.tryParse(rawVersion);
//       debugPrint('📱 Parsed Android version: $simpleVersion');
//
//       // 🔹 Get and print SDK version
//       final deviceInfo = DeviceInfoPlugin();
//       final androidInfo = await deviceInfo.androidInfo;
//       debugPrint('📱 Android SDK version (sdkInt): ${androidInfo.version.sdkInt}');
//
//       return simpleVersion ?? 0;
//     }
//     return 0;
//   }
// }

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class GlobalPermissionHandler {
  /// Entry point to request all relevant permissions
  static Future<void> requestAllPermissions() async {
    try {
      final permissionsToRequest = await _getPermissionsToRequest();

      if (permissionsToRequest.isEmpty) {
        debugPrint("✅ All permissions already granted.");
        return;
      }

      final newStatuses = await permissionsToRequest.request();

      newStatuses.forEach((permission, status) {
        debugPrint(
          "📲 Permission: ${permission.toString().split('.').last}, "
              "Status: ${status.toString().split('.').last}",
        );
      });

      await _handlePermissionResults(newStatuses);
    } catch (e, stackTrace) {
      debugPrint('❌ Error requesting permissions: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  /// Request storage/media access permission specifically
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final sdkInt = await getAndroidSdkInt();
      final androidVersion = await getAndroidVersion();
      debugPrint('📱 Android SDK version (sdkInt): $sdkInt');
      debugPrint('📱 Android version: $androidVersion');

      Map<Permission, PermissionStatus> result;

      // if (sdkInt >= 33 || androidVersion >= 13) {
      //   // Android 13+ - request granular media permissions
      //   result = await [
      //     Permission.photos,
      //   ].request();
      // } else {
      //   // Android 6 to 12 - request legacy storage permission
      //   result = await [Permission.storage].request();
      // }

      if (sdkInt >= 33 || androidVersion >= 13) {
        // Android 13+ → DO NOT REQUEST MEDIA PERMISSION
        debugPrint("Android 13+ detected → No media permission needed.");
        return true;
      } else {
        result = await [Permission.storage].request();
      }


      final allGranted = result.values.every((status) => status.isGranted);

      if (!allGranted && result.values.any((s) => s.isPermanentlyDenied)) {
        debugPrint('🚫 Storage/media permission permanently denied, opening app settings...');
        await openAppSettings();
      }

      return allGranted;
    } else if (Platform.isIOS) {
      // iOS: request photos permission
      final status = await Permission.photos.status;
      if (!status.isGranted) {
        final result = await Permission.photos.request();
        if (result.isPermanentlyDenied) {
          await openAppSettings();
        }
        return result.isGranted;
      }
      return true;
    } else {
      return true; // Other platforms
    }
  }

  /// Determine which permissions to request based on platform & SDK version
  static Future<List<Permission>> _getPermissionsToRequest() async {
    final sdkInt = await getAndroidSdkInt();
    final androidVersion = await getAndroidVersion();

    final permissions = <Permission>[
      Permission.camera,
      Permission.locationWhenInUse,
      if (Platform.isAndroid)
        // if (sdkInt >= 33 || androidVersion >= 13)
        //   ...[
        //     Permission.photos,
        //
        //   ]
        // else
        //   Permission.storage,
        if (sdkInt >= 33 || androidVersion >= 13)
          ...[] // do not request any media permission
        else
          Permission.storage,

      if (Platform.isIOS) Permission.photos,
    ];

    final permissionsToRequest = <Permission>[];
    for (final permission in permissions) {
      if (!await permission.isGranted) {
        permissionsToRequest.add(permission);
      }
    }
    return permissionsToRequest;
  }

  /// Handle the results of permission requests
  static Future<void> _handlePermissionResults(
      Map<Permission, PermissionStatus> statuses) async {
    final allGranted = statuses.values.every((status) => status.isGranted);
    final permanentlyDenied = statuses.values.any((status) => status.isPermanentlyDenied);

    if (allGranted) {
      debugPrint("✅ All requested permissions granted.");
    } else if (permanentlyDenied) {
      debugPrint("⚠️ Some permissions permanently denied. Prompting user to open app settings...");
      await showSettingsDialog();
    } else {
      debugPrint("🚫 Some permissions denied. User can retry or open settings.");
    }
  }

  /// Show a dialog or directly open app settings for the user to manually enable permissions
  static Future<void> showSettingsDialog() async {
    final opened = await openAppSettings();
    debugPrint(opened ? '⚙️ App settings opened.' : '❌ Failed to open app settings.');
  }

  /// Get Android SDK version (int like 33, 34, 35)
  static Future<int> getAndroidSdkInt() async {
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;

      debugPrint('📱 Raw Android version string: ${androidInfo.version.release}');
      debugPrint('📱 Android SDK version (sdkInt): ${androidInfo.version.sdkInt}');

      return androidInfo.version.sdkInt;
    }
    return 0;
  }
/// Get raw Android version string, e.g. "15"
  static Future<String> getRawAndroidVersion() async {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.version.release;
  }

  /// Parse Android version as int for easier comparisons
  static Future<int> getAndroidVersion() async {
    if (Platform.isAndroid) {
      final rawVersion = await getRawAndroidVersion();
      debugPrint('📱 Raw Android version string: $rawVersion');
      final simpleVersion = int.tryParse(rawVersion);
      debugPrint('📱 Parsed Android version: $simpleVersion');

      return simpleVersion ?? 0;
    }
    return 0;
  }


}





