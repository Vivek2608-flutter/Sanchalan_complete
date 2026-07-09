// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/services.dart';
// import 'package:in_app_update/in_app_update.dart';
// import 'package:package_info_plus/package_info_plus.dart';
//
// import '../models/inAppUpdateInfoModel.dart';
// import '../services/inAppUpdateService.dart';
//
// /// Optional: Platform channel helper for completeFlexibleUpdate (not used here, but can be implemented natively)
// class InAppUpdatePlatform {
//   static const MethodChannel _channel = MethodChannel('in_app_update');
//
//   static Future<void> completeFlexibleUpdate() async {
//     try {
//       await _channel.invokeMethod('completeFlexibleUpdate');
//     } catch (e) {
//       debugPrint("Error completing flexible update: $e");
//     }
//   }
// }
//
// class InAppUpdateViewModel extends ChangeNotifier {
//   final InAppUpdateService _updateService = InAppUpdateService();
//
//   InAppUpdateInfoModel _updateInfo = InAppUpdateInfoModel(status: UpdateStatus.unknown);
//   InAppUpdateInfoModel get updateInfo => _updateInfo;
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   AppUpdateInfo? _appUpdateInfo;
//
//   /// Tracks whether flexible update is in progress
//   bool _flexibleUpdateInProgress = false;
//   bool get flexibleUpdateInProgress => _flexibleUpdateInProgress;
//
//   /// Indicates flexible update has been downloaded and ready to complete
//   bool _flexibleUpdateDownloaded = false;
//   bool get flexibleUpdateDownloaded => _flexibleUpdateDownloaded;
//
//   /// Call this to check for update availability and update internal state
//
//   Future<void> checkAndUpdateApp({void Function(String message)? onStatusMessage}) async {
//     _setLoading(true);
//     try {
//       final hasConnection = await _hasInternetConnection();
//       if (!hasConnection) {
//         _setUpdateInfo(UpdateStatus.failed, "No internet connection.");
//         onStatusMessage?.call("No internet connection.");
//         return;
//       }
//
//       final packageInfo = await PackageInfo.fromPlatform();
//       final currentVersion = packageInfo.version;
//
//       final info = await _updateService.checkForUpdate();
//       if (info == null) {
//         _setUpdateInfo(UpdateStatus.failed, "Unable to retrieve update info.");
//         return;
//       }
//
//       _appUpdateInfo = info;
//
//       // ✅ Load dynamic update info from assets
//       final String jsonString = await rootBundle.loadString('assets/update_info/update_info.json');
//       final Map<String, dynamic> jsonData = json.decode(jsonString);
//       final String latestVersion = jsonData['latestVersion'] ?? currentVersion;
//       final String releaseNotes = jsonData['releaseNotes'] ?? "No release notes available.";
//
//       if (info.updateAvailability == UpdateAvailability.updateAvailable) {
//         _updateInfo = InAppUpdateInfoModel(
//           status: info.flexibleUpdateAllowed
//               ? UpdateStatus.flexibleUpdateAvailable
//               : (info.immediateUpdateAllowed ? UpdateStatus.updateAvailable : UpdateStatus.upToDate),
//           message: info.flexibleUpdateAllowed
//               ? "Flexible Update Available! 🎉"
//               : (info.immediateUpdateAllowed ? "Immediate Update Available! 🎉" : "Update available but not supported."),
//           updateAvailability: info.updateAvailability,
//           currentVersion: currentVersion,
//           latestVersion: latestVersion,
//           releaseNotes: releaseNotes,
//         );
//       } else {
//         _updateInfo = InAppUpdateInfoModel(
//           status: UpdateStatus.upToDate,
//           message: "App is already up to date.",
//           currentVersion: currentVersion,
//           latestVersion: currentVersion,
//           releaseNotes: releaseNotes,
//         );
//       }
//       notifyListeners();
//     } catch (e) {
//       _setUpdateInfo(UpdateStatus.failed, e.toString());
//     } finally {
//       _setLoading(false);
//     }
//   }
//   /// Starts immediate update flow with Google default UI
//   Future<void> startImmediateUpdate() async {
//     if (_appUpdateInfo == null) {
//       _setUpdateInfo(UpdateStatus.failed, "No update info available");
//       return;
//     }
//
//     if (_appUpdateInfo!.updateAvailability == UpdateAvailability.updateAvailable &&
//         _appUpdateInfo!.immediateUpdateAllowed) {
//       try {
//         await InAppUpdate.performImmediateUpdate();
//       } catch (e) {
//         _setUpdateInfo(UpdateStatus.failed, "Failed to start immediate update: $e");
//       }
//     }
//   }
//
//   /// Pass the BuildContext to show snackbar on download completion
//   Future<void> startFlexibleUpdate(BuildContext context) async {
//     if (_appUpdateInfo == null) {
//       _setUpdateInfo(UpdateStatus.failed, "No update info available");
//       return;
//     }
//
//     if (_appUpdateInfo!.updateAvailability == UpdateAvailability.updateAvailable &&
//         _appUpdateInfo!.flexibleUpdateAllowed) {
//       try {
//         _flexibleUpdateInProgress = true;
//         notifyListeners();
//
//         // Start flexible update
//         await InAppUpdate.startFlexibleUpdate();
//
//         _flexibleUpdateInProgress = false;
//         _flexibleUpdateDownloaded = true;
//
//         _updateInfo = _updateInfo.copyWith(
//           status: UpdateStatus.flexibleUpdateDownloaded,
//           message: "Update downloaded. Restart to apply.",
//         );
//         notifyListeners();
//
//         // Show snackbar to prompt restart
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: const Text("Update downloaded. Restart the app to apply."),
//             action: SnackBarAction(
//               label: "Restart",
//               onPressed: () {
//                 // Removed non-existent method call
//                 // Instead: prompt user to manually restart the app or implement platform channel to complete update
//                 ScaffoldMessenger.of(context).hideCurrentSnackBar();
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("Please restart the app to apply the update.")),
//                 );
//               },
//             ),
//           ),
//         );
//       } catch (e) {
//         _flexibleUpdateInProgress = false;
//         _setUpdateInfo(UpdateStatus.failed, "Flexible update failed: $e");
//       } finally {
//         notifyListeners();
//       }
//     }
//   }
//
//   /// Checks for internet connectivity
//   Future<bool> _hasInternetConnection() async {
//     final connectivity = await Connectivity().checkConnectivity();
//     return connectivity != ConnectivityResult.none;
//   }
//
//   /// Helper to update internal state and notify listeners
//   void _setUpdateInfo(UpdateStatus status, String? msg) {
//     _updateInfo = InAppUpdateInfoModel(status: status, message: msg);
//     notifyListeners();
//   }
//
//   /// Controls loading state
//   void _setLoading(bool val) {
//     _isLoading = val;
//     notifyListeners();
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../models/inAppUpdateInfoModel.dart';
import '../services/inAppUpdateService.dart';

class InAppUpdateViewModel extends ChangeNotifier {
  final InAppUpdateService _updateService = InAppUpdateService();

  InAppUpdateInfoModel _updateInfo = InAppUpdateInfoModel(status: UpdateStatus.unknown);
  InAppUpdateInfoModel get updateInfo => _updateInfo;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  AppUpdateInfo? _appUpdateInfo;

  Future<void> checkAndUpdateApp({void Function(String message)? onStatusMessage}) async {
    _setLoading(true);
    try {
      final hasConnection = await _hasInternetConnection();
      if (!hasConnection) {
        _setUpdateInfo(UpdateStatus.failed, "No internet connection.");
        onStatusMessage?.call("No internet connection.");
        return;
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final info = await _updateService.checkForUpdate();
      if (info == null) {
        _setUpdateInfo(UpdateStatus.failed, "Unable to retrieve update info.");
        return;
      }

      _appUpdateInfo = info;

      // ✅ Load dynamic update info from assets
      final String jsonString = await rootBundle.loadString('assets/update_info/update_info.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final String latestVersion = jsonData['latestVersion'] ?? currentVersion;
      final String releaseNotes = jsonData['releaseNotes'] ?? "No release notes available.";

      if (info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.immediateUpdateAllowed) {
        _updateInfo = InAppUpdateInfoModel(
          status: UpdateStatus.updateAvailable,
          message: "Immediate Update Available! 🎉",
          updateAvailability: info.updateAvailability,
          currentVersion: currentVersion,
          latestVersion: latestVersion,
          releaseNotes: releaseNotes,
        );
        notifyListeners();

        // 🔥 Start immediate update
        await startImmediateUpdate();
      } else {
        _updateInfo = InAppUpdateInfoModel(
          status: UpdateStatus.upToDate,
          message: "App is already up to date.",
          currentVersion: currentVersion,
          latestVersion: currentVersion,
          releaseNotes: releaseNotes,
        );
        notifyListeners();
      }
    } catch (e) {
      _setUpdateInfo(UpdateStatus.failed, e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// 🔥 Immediate update only..
  Future<void> startImmediateUpdate() async {
    if (_appUpdateInfo == null) {
      _setUpdateInfo(UpdateStatus.failed, "No update info available");
      return;
    }

    if (_appUpdateInfo!.updateAvailability == UpdateAvailability.updateAvailable &&
        _appUpdateInfo!.immediateUpdateAllowed) {
      try {
        await InAppUpdate.performImmediateUpdate();
      } catch (e) {
        _setUpdateInfo(UpdateStatus.failed, "Failed to start immediate update: $e");
      }
    }
  }

  /// Internet check..
  Future<bool> _hasInternetConnection() async {
    final connectivity = await Connectivity().checkConnectivity();
    return connectivity != ConnectivityResult.none;
  }

  void _setUpdateInfo(UpdateStatus status, String? msg) {
    _updateInfo = _updateInfo.copyWith(status: status, message: msg);
    notifyListeners();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}
