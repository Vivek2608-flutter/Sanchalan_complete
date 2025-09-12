// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:open_file/open_file.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:qtloads_sanchalan/Utils/size_config.dart';
//
// class UpdateHelper {
//   static Future<void> downloadAndInstallApk(BuildContext context) async {
//     try {
//       // Check for install permission
//       if (!await _requestInstallPermission()) {
//         _showSnackbar(context, "❌ Install permission denied!");
//         return;
//       }
//
//       String apkUrl =
//           "https://github.com/Vivek2608-flutter/Sanchalan-V2.0/releases/download/latest_version/sanchalan.apk";
//
//       // Get a temporary directory
//       Directory tempDir = await getTemporaryDirectory();
//       String tempFilePath = '${tempDir.path}/sanchalan.apk';
//
//       bool downloadSuccess = await _showDownloadProgress(context, apkUrl, tempFilePath);
//       if (!downloadSuccess) {
//         _showSnackbar(context, "❌ Download failed!");
//         return;
//       }
//
//       if (await File(tempFilePath).exists()) {
//         _showSnackbar(context, "✅ Update downloaded. Installing...");
//         OpenFile.open(tempFilePath);
//       } else {
//         _showSnackbar(context, "❌ APK file not found!");
//       }
//     } catch (e) {
//       print("🚨 Error: $e");
//       _showSnackbar(context, "❌ Update failed!");
//     }
//   }
//
//   static Future<bool> _requestInstallPermission() async {
//     PermissionStatus status = await Permission.requestInstallPackages.request();
//     return status.isGranted;
//   }
//
//   // static Future<bool> _showDownloadProgress(
//   //     BuildContext context, String url, String savePath) async {
//   //   Dio dio = Dio();
//   //
//   //   return await showDialog<bool>(
//   //     context: context,
//   //     barrierDismissible: false,
//   //     builder: (BuildContext dialogContext) {
//   //       return _DownloadProgressDialog(dio: dio, url: url, savePath: savePath);
//   //     },
//   //   ).then((value) => value ?? false);
//   // }
//
//   static Future<bool> _showDownloadProgress(
//       BuildContext context, String url, String savePath) async {
//     Dio dio = Dio();
//
//     return await showModalBottomSheet<bool>(
//       context: context,
//       isDismissible: false,
//       enableDrag: false,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(16))),
//       ),
//       builder: (context) {
//         return _DownloadProgressDialog(dio: dio, url: url, savePath: savePath);
//       },
//     ).then((value) => value ?? false);
//   }
//
//
//   static void _showSnackbar(BuildContext context, String message) {
//     if (context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message)),
//       );
//     }
//   }
// }
//
// // class _DownloadProgressDialog extends StatefulWidget {
// //   final Dio dio;
// //   final String url;
// //   final String savePath;
// //
// //   const _DownloadProgressDialog(
// //       {required this.dio, required this.url, required this.savePath});
// //
// //   @override
// //   State<_DownloadProgressDialog> createState() =>
// //       _DownloadProgressDialogState();
// // }
// //
// // class _DownloadProgressDialogState extends State<_DownloadProgressDialog> {
// //   double progress = 0.0;
// //   bool isDownloading = true;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _startDownload();
// //   }
// //
// //   Future<void> _startDownload() async {
// //     try {
// //       await widget.dio.download(
// //         widget.url,
// //         widget.savePath,
// //         onReceiveProgress: (received, total) {
// //           if (total != -1) {
// //             setState(() {
// //               progress = received / total;
// //             });
// //           }
// //         },
// //       );
// //       setState(() => isDownloading = false);
// //       Navigator.pop(context, true);
// //     } catch (e) {
// //       print("❌ Download error: $e");
// //       setState(() => isDownloading = false);
// //       Navigator.pop(context, false);
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return AlertDialog(
// //       title: const Text("Downloading Update"),
// //       content: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           LinearProgressIndicator(value: isDownloading ? progress : null),
// //           const SizedBox(height: 10),
// //           Text(isDownloading
// //               ? "${(progress * 100).toStringAsFixed(1)}% completed"
// //               : "Download Completed"),
// //         ],
// //       ),
// //       actions: [
// //         if (isDownloading)
// //           TextButton(
// //             onPressed: () {
// //               widget.dio.close();
// //               Navigator.pop(context, false);
// //             },
// //             child: const Text("Cancel"),
// //           ),
// //       ],
// //     );
// //   }
// // }
//
// class _DownloadProgressDialog extends StatefulWidget {
//   final Dio dio;
//   final String url;
//   final String savePath;
//
//   const _DownloadProgressDialog({
//     required this.dio,
//     required this.url,
//     required this.savePath,
//   });
//
//   @override
//   State<_DownloadProgressDialog> createState() =>
//       _DownloadProgressDialogState();
// }
//
// class _DownloadProgressDialogState extends State<_DownloadProgressDialog> {
//   double progress = 0.0;
//   bool isDownloading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _startDownload();
//   }
//
//   Future<void> _startDownload() async {
//     try {
//       await widget.dio.download(
//         widget.url,
//         widget.savePath,
//         onReceiveProgress: (received, total) {
//           if (total != -1) {
//             setState(() {
//               progress = received / total;
//             });
//           }
//         },
//       );
//       setState(() => isDownloading = false);
//       Navigator.pop(context, true);
//     } catch (e) {
//       print("❌ Download error: $e");
//       setState(() => isDownloading = false);
//       Navigator.pop(context, false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.only(
//         left: SizeConfig.adaptiveWidth(16),
//         right: SizeConfig.adaptiveWidth(16),
//         top: SizeConfig.adaptiveHeight(16),
//         bottom: MediaQuery.of(context).viewInsets.bottom + SizeConfig.adaptiveHeight(16),
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(16))),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             "Downloading Update",
//             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18), fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: SizeConfig.adaptiveHeight(10)),
//           LinearProgressIndicator(value: isDownloading ? progress : null),
//           SizedBox(height: SizeConfig.adaptiveHeight(10)),
//           Text(
//             isDownloading
//                 ? "${(progress * 100).toStringAsFixed(1)}% completed"
//                 : "Download Completed",
//           ),
//           SizedBox(height: SizeConfig.adaptiveHeight(10)),
//           if (isDownloading)
//             TextButton(
//               onPressed: () {
//                 widget.dio.close();
//                 Navigator.pop(context, false);
//               },
//               child: const Text("Cancel"),
//             ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';

class UpdateHelper {
  static Future<void> downloadAndInstallApk(BuildContext context) async {
    try {
      // Check for install permission
      if (!await _requestInstallPermission()) {
        _showSnackbar(context, "❌ Install permission denied!");
        return;
      }

      String apkUrl =
          "https://github.com/Vivek2608-flutter/Sanchalan-V2.0/releases/download/latest_version/sanchalan.apk";

      // Get a temporary directory
      Directory tempDir = await getTemporaryDirectory();
      String tempFilePath = '${tempDir.path}/sanchalan.apk';

      bool downloadSuccess =
      await _showDownloadProgress(context, apkUrl, tempFilePath);
      if (!downloadSuccess) {
        _showSnackbar(context, "❌ Download failed!");
        return;
      }

      if (await File(tempFilePath).exists()) {
        _showSnackbar(context, "✅ Update downloaded. Installing...");
        OpenFile.open(tempFilePath);
      } else {
        _showSnackbar(context, "❌ APK file not found!");
      }
    } catch (e) {
      print("🚨 Error: $e");
      _showSnackbar(context, "❌ Update failed!");
    }
  }

  static Future<bool> _requestInstallPermission() async {
    PermissionStatus status = await Permission.requestInstallPackages.request();
    return status.isGranted;
  }

  static Future<bool> _showDownloadProgress(
      BuildContext context, String url, String savePath) async {
    Dio dio = Dio();

    return await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false, // Disable dismiss on tap outside
      enableDrag: false, // Disable drag to close
      isScrollControlled: true, // Allow full-screen bottom sheet
      backgroundColor: Colors.transparent, // Make it look like a modal dialog
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Block back button until download completes
          child: _DownloadProgressBottomSheet(dio: dio, url: url, savePath: savePath),
        );
      },
    ).then((value) => value ?? false);
  }

  static void _showSnackbar(BuildContext context, String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
}

class _DownloadProgressBottomSheet extends StatefulWidget {
  final Dio dio;
  final String url;
  final String savePath;

  const _DownloadProgressBottomSheet({
    required this.dio,
    required this.url,
    required this.savePath,
  });

  @override
  State<_DownloadProgressBottomSheet> createState() =>
      _DownloadProgressBottomSheetState();
}

class _DownloadProgressBottomSheetState
    extends State<_DownloadProgressBottomSheet> {
  double progress = 0.0;
  bool isDownloading = true;

  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  Future<void> _startDownload() async {
    try {
      await widget.dio.download(
        widget.url,
        widget.savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              progress = received / total;
            });
          }
        },
      );
      setState(() => isDownloading = false);
      Navigator.pop(context, true);
    } catch (e) {
      print("❌ Download error: $e");
      setState(() => isDownloading = false);
      Navigator.pop(context, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.adaptiveWidth(20),
        vertical: SizeConfig.adaptiveHeight(24),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(20))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.download, size: SizeConfig.adaptiveFontSize(40), color: Colors.blue),
          SizedBox(height: SizeConfig.adaptiveHeight(10)),

          Text(
            "Downloading Update",
            style: TextStyle(
              fontSize: SizeConfig.adaptiveFontSize(20),
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(12)),

          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: SizeConfig.adaptiveWidth(60),
                height: SizeConfig.adaptiveWidth(60),
                child: CircularProgressIndicator(
                  value: isDownloading ? progress : null,
                  strokeWidth: 6,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              ),
              Text(
                "${(progress * 100).toStringAsFixed(1)}%",
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(16),
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(16)),

          LinearProgressIndicator(
            value: isDownloading ? progress : null,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            minHeight: SizeConfig.adaptiveHeight(8),
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10)),
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(16)),

          Text(
            isDownloading ? "Please wait while the update downloads..." : "Download Completed!",
            style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.black54),
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(16)),

          if (isDownloading)
            ElevatedButton.icon(
              onPressed: () {
                widget.dio.close();
                Navigator.pop(context, false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.adaptiveWidth(20),
                  vertical: SizeConfig.adaptiveHeight(12),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                ),
              ),
              icon: Icon(LucideIcons.xCircle, color: Colors.white),
              label: Text(
                "Cancel Download",
                style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14)),
              ),
            ),
        ],
      ),
    );
  }
}
