// import 'package:firebase_remote_config/firebase_remote_config.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:in_app_update/in_app_update.dart';
// import 'package:package_info_plus/package_info_plus.dart';
//
// import '../../models/InApp Update/UpdateModel.dart';
//
// class UpdateViewModel extends ChangeNotifier{
//   final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
//
//   Future<void> initializeRemoteConfig() async {
//     await _remoteConfig.setConfigSettings(RemoteConfigSettings(
//       fetchTimeout: const Duration(seconds: 10),
//       minimumFetchInterval: const Duration(seconds: 1),
//     ));
//     //await _remoteConfig.fetchAndActivate();
//     // Fetch and activate Remote Config values
//     bool isUpdated = await _remoteConfig.fetchAndActivate();
//
//     print("Remote Config Updated: $isUpdated");
//     print("Fetched latest_version: ${_remoteConfig.getString("latest_version")}");
//     print("Fetched force_update: ${_remoteConfig.getBool("force_update")}");
//   }
//
//   Future<UpdateModel> checkForUpdate() async {
//     await initializeRemoteConfig();
//
//     String latestVersion = _remoteConfig.getString("latest_version");
//     bool forceUpdate = _remoteConfig.getBool("force_update");
//
//     return UpdateModel(
//       latestVersion: latestVersion,
//       forceUpdate: forceUpdate,
//     );
//   }
//
//   Future<bool> isUpdateAvailable() async {
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//     String currentVersion = packageInfo.version;
//
//     UpdateModel updateInfo = await checkForUpdate();
//     print("📌 Current App Version: $currentVersion");
//     print("📢 Latest Version from Remote Config: ${updateInfo.latestVersion}");
//     return currentVersion != updateInfo.latestVersion;
//   }
//
//   Future<void> triggerUpdate() async {
//     final updateInfo = await InAppUpdate.checkForUpdate();
//     if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
//       await InAppUpdate.performImmediateUpdate();
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:firebase_remote_config/firebase_remote_config.dart';
// import 'package:in_app_update/in_app_update.dart';
// import '../../Utils/update_helper.dart';
// import '../../models/InApp Update/UpdateModel.dart';
//
//
// class UpdateViewModel extends ChangeNotifier {
//   final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
//
//   Future<void> initializeRemoteConfig() async {
//     await _remoteConfig.setConfigSettings(RemoteConfigSettings(
//       fetchTimeout: const Duration(seconds: 10),
//       minimumFetchInterval: const Duration(seconds: 1),
//     ));
//
//     bool isUpdated = await _remoteConfig.fetchAndActivate();
//
//     print("Remote Config Updated: $isUpdated");
//     print("Fetched latest_version: ${_remoteConfig.getString("latest_version")}");
//     print("Fetched force_update: ${_remoteConfig.getBool("force_update")}");
//   }
//
//   Future<UpdateModel> checkForUpdate() async {
//     await initializeRemoteConfig();
//
//     String latestVersion = _remoteConfig.getString("latest_version");
//     bool forceUpdate = _remoteConfig.getBool("force_update");
//
//     return UpdateModel(
//       latestVersion: latestVersion,
//       forceUpdate: forceUpdate,
//     );
//   }
//
//   Future<bool> isUpdateAvailable() async {
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//     String currentVersion = packageInfo.version;
//
//     UpdateModel updateInfo = await checkForUpdate();
//     print("📌 Current App Version: $currentVersion");
//     print("📢 Latest Version from Remote Config: ${updateInfo.latestVersion}");
//     return currentVersion != updateInfo.latestVersion;
//   }
//
//   Future<void> triggerUpdate(BuildContext context) async {
//     final updateInfo = await InAppUpdate.checkForUpdate();
//
//     if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
//       try {
//         await InAppUpdate.performImmediateUpdate();
//       } catch (e) {
//         print("In-app update failed, fallback to APK download...");
//         await UpdateHelper.downloadAndInstallApk(context);
//       }
//     } else {
//       // If in-app update is not available, fallback to APK download
//       await UpdateHelper.downloadAndInstallApk(context);
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:firebase_remote_config/firebase_remote_config.dart';
// import 'package:in_app_update/in_app_update.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import '../../Utils/update_helper.dart';
// import '../../models/InApp Update/UpdateModel.dart';
//
// class UpdateViewModel extends ChangeNotifier {
//   final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
//
//   Future<void> initializeRemoteConfig() async {
//     await _remoteConfig.setConfigSettings(RemoteConfigSettings(
//       fetchTimeout: const Duration(seconds: 10),
//       minimumFetchInterval: const Duration(seconds: 1),
//     ));
//
//     bool isUpdated = await _remoteConfig.fetchAndActivate();
//     print("🔄 Remote Config Updated: $isUpdated");
//     print("🔹 Latest Version: ${_remoteConfig.getString("latest_version")}");
//     print("🔹 Force Update: ${_remoteConfig.getBool("force_update")}");
//   }
//
//   Future<UpdateModel> checkForUpdate() async {
//     await initializeRemoteConfig();
//     String latestVersion = _remoteConfig.getString("latest_version");
//     bool forceUpdate = _remoteConfig.getBool("force_update");
//
//     return UpdateModel(
//       latestVersion: latestVersion,
//       forceUpdate: forceUpdate,
//     );
//   }
//
//   Future<bool> isUpdateAvailable() async {
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//     String currentVersion = packageInfo.version;
//     UpdateModel updateInfo = await checkForUpdate();
//
//     print("📌 Current App Version: $currentVersion");
//     print("📢 Latest Version from Remote Config: ${updateInfo.latestVersion}");
//
//     return currentVersion != updateInfo.latestVersion;
//   }
//
//   Future<void> triggerUpdate(BuildContext context) async {
//     try {
//       final updateInfo = await InAppUpdate.checkForUpdate();
//
//       if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
//         try {
//           await InAppUpdate.performImmediateUpdate();
//         } catch (e) {
//           print("❌ In-app update failed, switching to GitHub APK download...");
//           await UpdateHelper.downloadAndInstallApk(context);
//         }
//       } else {
//         print("⚠️ In-app update not available, downloading from GitHub...");
//         await UpdateHelper.downloadAndInstallApk(context);
//       }
//     } catch (e) {
//       print("🚨 Error checking update: $e");
//       await UpdateHelper.downloadAndInstallApk(context);
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:firebase_remote_config/firebase_remote_config.dart';
// import 'package:in_app_update/in_app_update.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import '../../Utils/update_helper.dart';
// import '../../models/InApp Update/UpdateModel.dart';
//
// class UpdateViewModel extends ChangeNotifier {
//   final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
//
//   Future<void> initializeRemoteConfig() async {
//     await _remoteConfig.setConfigSettings(RemoteConfigSettings(
//       fetchTimeout: const Duration(seconds: 10),
//       minimumFetchInterval: const Duration(seconds: 1),
//     ));
//     await _remoteConfig.fetchAndActivate();
//   }
//
//   Future<UpdateModel> checkForUpdate() async {
//     await initializeRemoteConfig();
//     return UpdateModel(
//       latestVersion: _remoteConfig.getString("latest_version"),
//       forceUpdate: _remoteConfig.getBool("force_update"),
//     );
//   }
//
//   Future<bool> isUpdateAvailable() async {
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//     UpdateModel updateInfo = await checkForUpdate();
//     return packageInfo.version != updateInfo.latestVersion;
//   }
//
//   Future<void> triggerUpdate(BuildContext context) async {
//     try {
//       final updateInfo = await InAppUpdate.checkForUpdate();
//       if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
//         await InAppUpdate.performImmediateUpdate();
//       } else {
//         await UpdateHelper.downloadAndInstallApk(context);
//       }
//     } catch (e) {
//       await UpdateHelper.downloadAndInstallApk(context);
//     }
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:firebase_remote_config/firebase_remote_config.dart';
// import 'package:in_app_update/in_app_update.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../Utils/update_helper.dart';
// import '../../models/InApp Update/UpdateModel.dart';
//
// class UpdateViewModel extends ChangeNotifier {
//   final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
//
//   Future<void> initializeRemoteConfig() async {
//     await _remoteConfig.setConfigSettings(RemoteConfigSettings(
//       fetchTimeout: const Duration(seconds: 10),
//       minimumFetchInterval: const Duration(seconds: 1),
//     ));
//     await _remoteConfig.fetchAndActivate();
//   }
//
//   Future<UpdateModel> checkForUpdate() async {
//     await initializeRemoteConfig();
//     return UpdateModel(
//       latestVersion: _remoteConfig.getString("latest_version"),
//       forceUpdate: _remoteConfig.getBool("force_update"),
//     );
//   }
//
//   Future<bool> isUpdateAvailable() async {
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//     UpdateModel updateInfo = await checkForUpdate();
//     return packageInfo.version != updateInfo.latestVersion;
//
//   }
//
//   Future<void> triggerUpdate(BuildContext context) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       PackageInfo packageInfo = await PackageInfo.fromPlatform();
//
//       // Store current version before updating
//       await prefs.setString("previous_version", packageInfo.version);
//
//       final updateInfo = await InAppUpdate.checkForUpdate();
//       if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
//         await InAppUpdate.performImmediateUpdate();
//       } else {
//         await UpdateHelper.downloadAndInstallApk(context);
//       }
//     } catch (e) {
//       await UpdateHelper.downloadAndInstallApk(context);
//     }
//   }
//
//   Future<void> checkForSuccessfulUpdate(BuildContext context) async {
//     final prefs = await SharedPreferences.getInstance();
//     String? previousVersion = prefs.getString("previous_version");
//
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//     String currentVersion = packageInfo.version;
//
//     if (previousVersion != null && previousVersion != currentVersion) {
//       // Show success message
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("Your app has been updated successfully to version $currentVersion!"),
//             backgroundColor: Colors.green,
//           ),
//         );
//       });
//
//       // Remove the stored version so the message only appears once
//       await prefs.remove("previous_version");
//     }
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Utils/update_helper.dart';
import '../../models/InApp Update/UpdateModel.dart';

class UpdateViewModel extends ChangeNotifier {
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  // Future<void> initializeRemoteConfig() async {
  //   await _remoteConfig.setConfigSettings(RemoteConfigSettings(
  //     fetchTimeout: const Duration(seconds: 10),
  //     minimumFetchInterval: const Duration(seconds: 1),
  //   ));
  //   await _remoteConfig.fetchAndActivate();
  // }

  Future<void> initializeRemoteConfig() async {
    try {
      await _remoteConfig.ensureInitialized(); // Ensure Firebase is initialized

      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero, // Force fresh fetch every time
      ));

      await _remoteConfig.fetch(); // Fetch fresh data
      bool updated = await _remoteConfig.activate(); // Apply the new values

      debugPrint(updated
          ? "✅ Remote Config updated successfully!"
          : "⚠️ Remote Config used cached values.");
    } catch (e) {
      debugPrint("🚨 Error fetching Remote Config: $e");
    }
  }

  // Future<UpdateModel> checkForUpdate() async {
  //   await initializeRemoteConfig();
  //   //await isUpdateAvailable();
  //   return UpdateModel(
  //     latestVersion: _remoteConfig.getString("latest_version"),
  //     forceUpdate: _remoteConfig.getBool("force_update"),
  //     whatsNew: List<String>.from(jsonDecode(_remoteConfig.getString("whats_new"))),
  //   );
  // }

  Future<UpdateModel> checkForUpdate() async {
    await initializeRemoteConfig();

    String latestVersion = _remoteConfig.getString("latest_version");
    bool forceUpdate = _remoteConfig.getBool("force_update");

    List<String> whatsNew = await fetchUpdateInfo(); // Fetch "What's New" separately

    return UpdateModel(
      latestVersion: latestVersion,
      forceUpdate: forceUpdate,
      whatsNew: whatsNew,
    );
  }

  Future<List<String>> fetchUpdateInfo() async {
    try {
      final response = await http.get(Uri.parse(
          'https://raw.githubusercontent.com/Vivek2608-flutter/Sanchalan-V2.0/refs/heads/main/update_info.json'
      ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['whatsNew'] ?? []);
      } else {
        print("Failed to fetch update info. Status code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching What's New from GitHub: $e");
    }
    return [];
  }

  Future<bool> isUpdateAvailable() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      UpdateModel updateInfo = await checkForUpdate();

      String currentVersion = packageInfo.version;
      String latestVersion = updateInfo.latestVersion;

      // Debugging prints
      print("📌 Current App Version: $currentVersion");
      print("📌 Latest Remote Config Version: $latestVersion");


      // Handle cases where Remote Config fails to fetch latest version
      if (latestVersion.isEmpty) {
        debugPrint("⚠️ Remote Config failed to fetch version. Skipping update check.");
        return false;
      }

      // If the current version is the latest, no update is needed
      if (currentVersion == latestVersion) {
        debugPrint("✅ No update needed. App is up-to-date.");
        return false;
      }

      // Prevent repeated prompts if already updated
      String? previousVersion = prefs.getString("previous_version");
      if (previousVersion != null && previousVersion == latestVersion) {
        debugPrint("🔄 Update already applied. Skipping prompt.");
        return false;
      }

      debugPrint("🚀 Update available! Prompting user.");
      return true; // Show update prompt
    } catch (e) {
      debugPrint("❌ Error checking for update: $e");
      return false; // In case of failure, don't show update prompt
    }
  }

  Future<void> triggerUpdate(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      PackageInfo packageInfo = await PackageInfo.fromPlatform();

      // Store the current version before updating
      await prefs.setString("previous_version", packageInfo.version);

      final updateInfo = await InAppUpdate.checkForUpdate();
      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        await InAppUpdate.performImmediateUpdate();
      } else {
        await UpdateHelper.downloadAndInstallApk(context);
      }
    } catch (e) {
      await UpdateHelper.downloadAndInstallApk(context);
    }
  }

  Future<void> checkForSuccessfulUpdate(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    String? previousVersion = prefs.getString("previous_version");

    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String currentVersion = packageInfo.version;

    if (previousVersion != null && previousVersion != currentVersion) {
      // Show success message
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Your app has been updated successfully to version $currentVersion!"),
            backgroundColor: Colors.green,
          ),
        );
      });

      // Remove stored version so the message only appears once
      await prefs.remove("previous_version");
    }
  }

}
