// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:provider/provider.dart';
// import 'package:in_app_update/in_app_update.dart';
//
// import '../services/deep_link_service.dart';
// import '../services/navigation_service.dart';
// import '../Utils/GlobalPermissionHandler.dart';
// import '../view_models/Authentication/login_viewmodel_new.dart';
//
// class BootLoaderService {
//
//   static bool _running = false;
//
//   /// ===========================
//   /// PUBLIC ENTRY
//   /// ===========================
//
//   static Future<void> boot(BuildContext context) async {
//
//     if (_running) return;
//     _running = true;
//
//     try {
//
//       /// 1. Permissions Gate
//       await GlobalPermissionHandler.requestAllPermissions();
//
//       /// 2. Firebase Bootstrap
//       if (Firebase.apps.isEmpty) {
//         await Firebase.initializeApp();
//       }
//
//       /// 3. Deep link + notification listeners
//       await DeepLinkService.initialize();
//
//       /// IMPORTANT: Wait for Flutter to build Navigator
//       await Future.delayed(const Duration(milliseconds: 300));
//
//       /// FIRST PRIORITY → Cold start deep link
//       final deepLinkHandled =
//       await DeepLinkService.processPendingLink();
//
//       if (deepLinkHandled) {
//         _running = false;
//         return; // STOP boot flow here
//       }
//
//       /// 4. Update Gate
//       final updateOk =
//       await _checkUpdate(context);
//
//       // if (!updateOk) return;
//       if (!updateOk) {
//         _running = false;
//         return;
//       }
//
//       /// 5. Authentication Boot Routing
//       print("Calling auth routing...");
//       await _authRouting(context);
//       print("Auth routing finished");
//       // await _authRouting(context);
//
//     } catch (e) {
//       print("Bootloader Error: $e");
//
//       NavigationService.navigatorKey.currentState
//           ?.pushReplacementNamed("/login");
//     }
//
//     _running = false;
//   }
//
//   /// ===========================
//   /// UPDATE GATE
//   /// ===========================
//
//   static Future<bool> _checkUpdate(BuildContext context) async {
//
//     try {
//
//       final info =
//       await InAppUpdate.checkForUpdate();
//
//       if (info.updateAvailability ==
//           UpdateAvailability.updateAvailable) {
//
//         if (info.immediateUpdateAllowed) {
//
//           await InAppUpdate.performImmediateUpdate();
//
//           return false;
//
//         } else {
//
//           _showUpdateDialog(context);
//           return false;
//         }
//       }
//
//       return true;
//
//     } catch (_) {
//       return true;
//     }
//   }
//
//   static void _showUpdateDialog(BuildContext context) {
//
//     showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (_) => AlertDialog(
//           title: const Text("Update Required"),
//           content: const Text(
//               "Please update app to continue"),
//           actions: [
//
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: const Text("Update Later"),
//             )
//
//           ],
//         ));
//   }
//
//   /// ===========================
//   /// AUTH + DEEPLINK ROUTING...
//   /// ===========================
//
//   static Future<void> _authRouting(BuildContext context) async {
//
//     debugPrint("AUTH ROUTING STARTED");
//
//     await Future.delayed(const Duration(seconds: 2));
//
//     final loginVM =
//     Provider.of<LoginViewModel>(context, listen: false);
//
//     final isLoggedIn =
//     await loginVM.checkLoginStatus();
//
//     /// Priority Routing
//     final deepLinkHandled =
//     await DeepLinkService.processPendingLink();
//
//     if (deepLinkHandled) return;
//
//     if (!context.mounted) return;
//
//     final navigator =
//         NavigationService.navigatorKey.currentState;
//
//     navigator?.pushReplacementNamed(
//         isLoggedIn ? "/dashboard" : "/login"
//     );
//   }
//
// }

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/deep_link_service.dart';
import '../services/navigation_service.dart';
import '../Utils/GlobalPermissionHandler.dart';
import '../view_models/Authentication/login_viewmodel_new.dart';

class BootLoaderService {

  static bool _running = false;

  static const String _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.flutter.qtloads_sanchalan';

  /// ===========================
  /// PUBLIC ENTRY
  /// ===========================

  static Future<void> boot(BuildContext context) async {

    if (_running) return;
    _running = true;

    try {

      /// 1. Permissions Gate
      await GlobalPermissionHandler.requestAllPermissions();

      /// 2. Firebase Bootstrap
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      /// 3. Deep link + notification listeners
      await DeepLinkService.initialize();

      /// IMPORTANT: Wait for Flutter to build Navigator
      await Future.delayed(const Duration(milliseconds: 300));

      /// FIRST PRIORITY → Cold start deep link
      final deepLinkHandled =
      await DeepLinkService.processPendingLink();

      if (deepLinkHandled) {
        _running = false;
        return; // STOP boot flow here
      }

      /// 4. Update Gate
      if (!context.mounted) {
        _running = false;
        return;
      }
      final updateOk = await _checkUpdate(context);

      if (!updateOk) {
        print("Update gate stopped boot flow");
        _running = false;
        return;
      }

      /// 5. Authentication Boot Routing
      print("Calling auth routing...");
      await _authRouting(context);
      print("Auth routing finished");

    } catch (e) {
      print("Bootloader Error: $e");

      NavigationService.navigatorKey.currentState
          ?.pushReplacementNamed("/login");
    }

    _running = false;
  }

  /// ===========================
  /// UPDATE TO PLAY STORE..
  /// ===========================

  static bool isUpdateRequired(String current, String latest) {
    final currentParts = current.split('.').map(int.parse).toList();
    final latestParts = latest.split('.').map(int.parse).toList();

    final maxLength = currentParts.length > latestParts.length
        ? currentParts.length
        : latestParts.length;

    while (currentParts.length < maxLength) {
      currentParts.add(0);
    }

    while (latestParts.length < maxLength) {
      latestParts.add(0);
    }

    for (int i = 0; i < maxLength; i++) {
      if (currentParts[i] < latestParts[i]) {
        return true;
      }
      if (currentParts[i] > latestParts[i]) {
        return false;
      }
    }

    return false;
  }

  /// ===========================
  /// UPDATE GATE
  /// ===========================

  static Future<bool> _checkUpdate(BuildContext context) async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;

      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );

      await remoteConfig.fetchAndActivate();

      final latestVersion = remoteConfig.getString('latest_version');
      final forceUpdate = remoteConfig.getBool('force_update');

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      print("Current Version : $currentVersion");
      print("Latest Version  : $latestVersion");
      print("Force Update    : $forceUpdate");

      if (forceUpdate &&
          isUpdateRequired(currentVersion, latestVersion)) {
        if (!context.mounted) return false;

        _showUpdateDialog(context);
        return false;
      }

      return true;
    } catch (e) {
      print("Update Check Error : $e");
      return true;
    }
  }
//-------------02-07-2026 working code then update----------------------
  static void _showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text("Update Now"),
          content: const Text(
              "Please update the app to continue using it."),
          actions: [
            ElevatedButton(
              onPressed: () async {
                print(" Update Now tapped");
                final uri = Uri.parse(_playStoreUrl);
                final canLaunch = await canLaunchUrl(uri);
                print("canLaunchUrl result: $canLaunch");
                if (canLaunch) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  print(" Could not launch Play Store URL - check AndroidManifest <queries>");
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("Update Now"),
            ),
          ],
        ),
      ),
    );
  }

  // static void _showUpdateDialog(BuildContext context) {
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isDismissible: false,
  //     enableDrag: false,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (_) {
  //       return PopScope(
  //         canPop: false,
  //         child: Container(
  //           padding: const EdgeInsets.all(20),
  //           decoration: const BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.vertical(
  //               top: Radius.circular(30),
  //             ),
  //           ),
  //           child: SafeArea(
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 Container(
  //                   width: 45,
  //                   height: 5,
  //                   decoration: BoxDecoration(
  //                     color: Colors.grey.shade300,
  //                     borderRadius: BorderRadius.circular(20),
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 20),
  //
  //                 Row(
  //                   children: [
  //                     Image.asset(
  //                       "assets/icons/icon.png",
  //                       width: 50,
  //                       height: 50,
  //                     ),
  //                     const SizedBox(width: 15),
  //
  //                     const Expanded(
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Text(
  //                             "Sanchalan",
  //                             style: TextStyle(
  //                               fontSize: 20,
  //                               fontWeight: FontWeight.bold,
  //                             ),
  //                           ),
  //
  //                           SizedBox(height: 5),
  //
  //                           Text(
  //                             "Update available",
  //                             style: TextStyle(
  //                               color: Colors.grey,
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     )
  //
  //                   ],
  //                 ),
  //
  //                 const SizedBox(height: 25),
  //
  //                 const Align(
  //                   alignment: Alignment.centerLeft,
  //                   child: Text(
  //                     "To continue using this app, please install the latest version.",
  //                     style: TextStyle(fontSize: 16),
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 30),
  //
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: OutlinedButton(
  //                         onPressed: () async {
  //                           final uri = Uri.parse(_playStoreUrl);
  //                           await launchUrl(
  //                             uri,
  //                             mode: LaunchMode.externalApplication,
  //                           );
  //                         },
  //                         child: const Text("More Info"),
  //                       ),
  //                     ),
  //
  //                     const SizedBox(width: 12),
  //
  //                     Expanded(
  //                       child: ElevatedButton(
  //                         style: ElevatedButton.styleFrom(
  //                           minimumSize: const Size.fromHeight(50),
  //                         ),
  //                         onPressed: () async {
  //                           final uri = Uri.parse(_playStoreUrl);
  //                           await launchUrl(
  //                             uri,
  //                             mode: LaunchMode.externalApplication,
  //                           );
  //                         },
  //                         child: const Text("Update"),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //
  //                 const SizedBox(height: 10),
  //
  //               ],
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
  /// ===========================
  /// AUTH + DEEPLINK ROUTING.
  /// ===========================

  static Future<void> _authRouting(BuildContext context) async {

    print("AUTH ROUTING STARTED");

    await Future.delayed(const Duration(seconds: 2));

    if (!context.mounted) return;

    final loginVM =
    Provider.of<LoginViewModel>(context, listen: false);

    final isLoggedIn =
    await loginVM.checkLoginStatus();

    /// Priority Routing
    final deepLinkHandled =
    await DeepLinkService.processPendingLink();

    if (deepLinkHandled) return;
    if (!context.mounted) return;

    final navigator =
        NavigationService.navigatorKey.currentState;

    navigator?.pushReplacementNamed(
        isLoggedIn ? "/dashboard" : "/login"
    );
  }

}