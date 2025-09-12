// // import 'dart:io';
// // import 'dart:typed_data';
// // import 'package:flutter/material.dart';
// // import 'package:path_provider/path_provider.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:image_cropper/image_cropper.dart' as cropper;
// // import 'package:image_editor_plus/image_editor_plus.dart';
// // import 'package:path/path.dart';
// //
// // class GlobalImageEditor {
// //   static final ImagePicker _picker = ImagePicker();
// //
// //   // Pick Image from Camera or Gallery
// //   static Future<File?> pickImage(BuildContext context, {bool fromCamera = true}) async {
// //     final XFile? pickedFile = await _picker.pickImage(
// //       source: fromCamera ? ImageSource.camera : ImageSource.gallery,
// //     );
// //     if (pickedFile == null) return null;
// //     return File(pickedFile.path);
// //   }
// //
// //   // Crop Image
// //   // static Future<File?> cropImage(File imageFile) async {
// //   //   final cropper.CroppedFile? croppedFile = await cropper.ImageCropper().cropImage(
// //   //     sourcePath: imageFile.path,
// //   //     uiSettings: [
// //   //       cropper.AndroidUiSettings(
// //   //         toolbarTitle: 'Crop Image',
// //   //         toolbarColor: Colors.blue,
// //   //         toolbarWidgetColor: Colors.white,
// //   //         lockAspectRatio: false,
// //   //       ),
// //   //       cropper.IOSUiSettings(title: 'Crop Image'),
// //   //     ],
// //   //   );
// //   //   return croppedFile != null ? File(croppedFile.path) : null;
// //   // }
// //
// //   // Edit Image
// //
// //   static Future<File?> cropImage(File imageFile) async {
// //     final cropper.CroppedFile? croppedFile = await cropper.ImageCropper().cropImage(
// //       sourcePath: imageFile.path,
// //       uiSettings: [
// //         cropper.AndroidUiSettings(
// //           toolbarTitle: 'Crop Image',
// //           toolbarColor: Colors.blue,
// //           toolbarWidgetColor: Colors.white,
// //           lockAspectRatio: false,
// //           statusBarColor: Colors.blue, // Ensure status bar color blends well
// //           showCropGrid: true,
// //         ),
// //         cropper.IOSUiSettings(
// //           title: 'Crop Image',
// //           hidesNavigationBar: false,
// //         ),
// //       ],
// //     );
// //     return croppedFile != null ? File(croppedFile.path) : null;
// //   }
// //
// //
// //   static Future<File?> editImage(BuildContext context, File imageFile) async {
// //     final Uint8List? editedBytes = await Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (context) => ImageEditor(
// //           image: imageFile.readAsBytesSync(), // Convert file to bytes
// //         ),
// //       ),
// //     );
// //
// //     if (editedBytes == null) return null;
// //
// //     // Convert Uint8List to File
// //     final tempDir = await getTemporaryDirectory();
// //     final editedFile = File('${tempDir.path}/${basename(imageFile.path)}');
// //     await editedFile.writeAsBytes(editedBytes);
// //
// //     return editedFile;
// //   }
// //
// //   // Full Flow: Pick -> Crop -> Edit
// //   static Future<File?> pickCropEditImage(BuildContext context, {bool fromCamera = true}) async {
// //     File? imageFile = await pickImage(context, fromCamera: fromCamera);
// //     if (imageFile == null) return null;
// //
// //     imageFile = await cropImage(imageFile);
// //     if (imageFile == null) return null;
// //
// //     imageFile = await editImage(context, imageFile);
// //     return imageFile;
// //   }
// // }
//
// // import 'dart:io';
// // import 'dart:typed_data';
// // import 'package:flutter/material.dart';
// // import 'package:path_provider/path_provider.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:image_editor_plus/image_editor_plus.dart';
// // import 'package:path/path.dart';
// //
// // class GlobalImageEditor {
// //   static final ImagePicker _picker = ImagePicker();
// //
// //   // Get custom directory for saving images
// //   static Future<Directory> getCustomImageDirectory() async {
// //     final Directory appDir = await getApplicationDocumentsDirectory();
// //     final Directory imageDir = Directory('${appDir.path}/EditedImages');
// //
// //     if (!(await imageDir.exists())) {
// //       await imageDir.create(recursive: true); // Create directory if it doesn't exist
// //     }
// //     return imageDir;
// //   }
// //
// //   // Pick Image from Camera or Gallery
// //   static Future<File?> pickImage(BuildContext context, {bool fromCamera = true}) async {
// //     final XFile? pickedFile = await _picker.pickImage(
// //       source: fromCamera ? ImageSource.camera : ImageSource.gallery,
// //     );
// //     if (pickedFile == null) return null;
// //     return File(pickedFile.path);
// //   }
// //
// //   // Save image to custom directory
// //   static Future<File> saveImageToCustomDirectory(File imageFile) async {
// //     final Directory imageDir = await getCustomImageDirectory();
// //     final String fileName = basename(imageFile.path);
// //     final File savedImage = File('${imageDir.path}/$fileName');
// //     await savedImage.writeAsBytes(await imageFile.readAsBytes());
// //     return savedImage;
// //   }
// //
// //   // Edit Image and save to custom directory
// //   static Future<File?> editImage(BuildContext context, File imageFile) async {
// //     final Uint8List? editedBytes = await Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (context) => ImageEditor(
// //           image: imageFile.readAsBytesSync(),
// //         ),
// //       ),
// //     );
// //
// //     if (editedBytes == null) return null;
// //
// //     // Save edited image to custom directory
// //     final Directory imageDir = await getCustomImageDirectory();
// //     final String fileName = basename(imageFile.path);
// //     final File editedFile = File('${imageDir.path}/$fileName');
// //     await editedFile.writeAsBytes(editedBytes);
// //
// //     return editedFile;
// //   }
// //
// //   // Full Flow: Pick -> Edit -> Save to custom directory
// //   static Future<File?> pickAndEditImage(BuildContext context, {bool fromCamera = true}) async {
// //     File? imageFile = await pickImage(context, fromCamera: fromCamera);
// //     if (imageFile == null) return null;
// //
// //     imageFile = await editImage(context, imageFile);
// //     if (imageFile == null) return null;
// //
// //     return imageFile;
// //   }
// //
// //   // Get all saved images from custom directory
// //   static Future<List<File>> getSavedImages() async {
// //     final Directory imageDir = await getCustomImageDirectory();
// //     final List<FileSystemEntity> files = imageDir.listSync();
// //     return files.whereType<File>().toList();
// //   }
// // }
//

/// this is actual previous code

// import 'dart:io';
// import 'dart:typed_data';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:image_editor_plus/image_editor_plus.dart';
// import 'package:intl/intl.dart';
// import 'package:permission_handler/permission_handler.dart';
//
// import '../Utils/GlobalPermissionHandler.dart';
//
// class GlobalImageEditor {
//   static final ImagePicker _picker = ImagePicker();
//
//   // Get Sanchalan directory in phone storage (Pictures/Sanchalan)
//   static Future<Directory> getSanchalanImageDirectory() async {
//     try {
//       final Directory? externalDir = await getExternalStorageDirectory();
//       if (externalDir == null) {
//         throw Exception('Failed to get external storage directory.');
//       }
//
//       // Target: Pictures/Sanchalan
//       final Directory sanchalanDir =
//       Directory('${externalDir.parent.parent.parent.parent.path}/Pictures/Sanchalan');
//
//       if (!(await sanchalanDir.exists())) {
//         await sanchalanDir.create(recursive: true);
//       }
//       return sanchalanDir;
//     } catch (e) {
//       print('Error accessing Sanchalan directory: $e');
//       rethrow;
//     }
//   }
//
//   static Future<bool> requestStoragePermission() async {
//     if (Platform.isAndroid) {
//       final androidVersion = await getAndroidVersion();
//       debugPrint('📱 Detected Android version: $androidVersion');
//
//       PermissionStatus status;
//
//       if (androidVersion >= 11) {
//         status = await Permission.manageExternalStorage.status;
//         if (!status.isGranted) {
//           status = await Permission.manageExternalStorage.request();
//         }
//       } else {
//         status = await Permission.storage.status;
//         if (!status.isGranted) {
//           status = await Permission.storage.request();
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
//   static String generateDateTimeFilename() {
//     final DateTime now = DateTime.now();
//     final DateFormat formatter = DateFormat('yyyyMMddHHmmss');
//     return '${formatter.format(now)}.jpg';
//   }
//
//   // Pick image from camera or gallery
//   static Future<File?> pickImage(BuildContext context, {bool fromCamera = true}) async {
//     try {
//       final XFile? pickedFile = await _picker.pickImage(
//         source: fromCamera ? ImageSource.camera : ImageSource.gallery,
//       );
//       return pickedFile != null ? File(pickedFile.path) : null;
//     } catch (e) {
//       print('Error picking image: $e');
//       return null;
//     }
//   }
//
//   // Save image to Sanchalan directory
//   static Future<File> saveImageToSanchalanDirectory(File imageFile) async {
//     if (!(await requestStoragePermission())) {
//       throw Exception('Storage permission denied');
//     }
//
//     try {
//       final Directory sanchalanDir = await getSanchalanImageDirectory();
//       final String fileName = generateDateTimeFilename();
//       final File savedImage = File('${sanchalanDir.path}/$fileName');
//       await savedImage.writeAsBytes(await imageFile.readAsBytes());
//       print('Image saved to: ${savedImage.path}');
//       return savedImage;
//     } catch (e) {
//       print('Error saving image: $e');
//       rethrow;
//     }
//   }
//
//   // Edit and save image to Sanchalan directory
//   static Future<File?> editImage(BuildContext context, File imageFile) async {
//     try {
//       final Uint8List? editedBytes = await Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => ImageEditor(
//             image: imageFile.readAsBytesSync(),
//           ),
//         ),
//       );
//
//       if (editedBytes == null) return null;
//
//       final Directory sanchalanDir = await getSanchalanImageDirectory();
//       final String fileName = generateDateTimeFilename();
//       final File editedFile = File('${sanchalanDir.path}/$fileName');
//       await editedFile.writeAsBytes(editedBytes);
//
//       print('Image edited and saved to: ${editedFile.path}');
//       return editedFile;
//     } catch (e) {
//       print('Error editing image: $e');
//       return null;
//     }
//   }
//
//
//
//   // Get all images from Sanchalan directory
//   // Full flow: pick -> edit -> save to phone storage
//   static Future<File?> pickAndEditImage(BuildContext context, {bool fromCamera = true}) async {
//     try {
//       debugPrint('📸 Starting pickAndEditImage... (fromCamera: $fromCamera)');
//
//       // Request storage permission
//       bool isPermissionGranted = await GlobalPermissionHandler.requestStoragePermission();
//       debugPrint('📦 Storage permission status: ${isPermissionGranted ? 'granted' : 'denied'}');
//
//       if (!isPermissionGranted) {
//         debugPrint('🚫 Storage permission denied. Cannot proceed.');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Storage permission is required to pick and save images.')),
//         );
//         return null;
//       }
//
//       // Step 1: Pick image (from camera or gallery)
//       File? imageFile = await pickImage(context, fromCamera: fromCamera);
//       if (imageFile == null || !await imageFile.exists()) {
//         debugPrint('❌ No image selected or file does not exist.');
//         return null;
//       }
//       debugPrint('✅ Image picked: ${imageFile.path}');
//
//       // Step 2: Edit the picked image
//       File? editedFile = await editImage(context, imageFile);
//       if (editedFile == null || !await editedFile.exists()) {
//         debugPrint('❌ Image editing canceled or file does not exist.');
//         return null;
//       }
//       debugPrint('✅ Image edited: ${editedFile.path}');
//
//       // Step 3: Save edited image to Sanchalan directory
//       File? savedImage = await saveImageToSanchalanDirectory(editedFile);
//       if (savedImage == null || !await savedImage.exists()) {
//         debugPrint('❌ Failed to save image to Sanchalan directory.');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to save the image. Please try again.')),
//         );
//         return null;
//       }
//       debugPrint('✅ Image successfully saved to: ${savedImage.path}');
//
//       return savedImage;
//     } catch (e, stackTrace) {
//       debugPrint('❌ Error in pickAndEditImage: $e');
//       debugPrint('Stack trace: $stackTrace');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('An error occurred while processing the image: $e')),
//       );
//       return null;
//     }
//
//   }
//
//   static Future<List<File>> getSavedImages() async {
//     try {
//       final Directory sanchalanDir = await getSanchalanImageDirectory();
//       final List<FileSystemEntity> files = sanchalanDir.listSync();
//       return files.whereType<File>().toList();
//     } catch (e) {
//       print('Error fetching saved images: $e');
//       return [];
//     }
//   }
// }

import 'dart:io';
import 'dart:typed_data';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../Utils/GlobalPermissionHandler.dart';
import '../Utils/image_preview_helper.dart';
import '../Utils/image_utils.dart';

Uint8List _readImageBytes(String path) {
  return File(path).readAsBytesSync();
}

class GlobalImageEditor {

  static final ImagePicker _picker = ImagePicker();

  /// Get Sanchalan directory in phone storage (Pictures/Sanchalan)
  /// Uses scoped storage friendly path on Android and app documents dir on iOS
  static Future<Directory> getSanchalanImageDirectory() async {
    try {
      if (Platform.isAndroid) {
        // Get list of external storage directories for Pictures
        final List<Directory>? picturesDirs =
        await getExternalStorageDirectories(type: StorageDirectory.pictures);

        if (picturesDirs == null || picturesDirs.isEmpty) {
          throw Exception('Failed to get external Pictures directory.');
        }

        final Directory picturesDir = picturesDirs.first;

        final Directory sanchalanDir = Directory('${picturesDir.path}/Sanchalan');

        if (!(await sanchalanDir.exists())) {
          await sanchalanDir.create(recursive: true);
        }
        return sanchalanDir;
      } else if (Platform.isIOS) {
        // On iOS, use app documents directory as no shared public pictures folder
        final Directory appDocDir = await getApplicationDocumentsDirectory();
        final Directory sanchalanDir = Directory('${appDocDir.path}/Sanchalan');
        if (!(await sanchalanDir.exists())) {
          await sanchalanDir.create(recursive: true);
        }
        return sanchalanDir;
      } else {
        throw Exception('Unsupported platform');
      }
    } catch (e) {
      debugPrint('Error accessing Sanchalan directory: $e');
      rethrow;
    }
  }

  /// Requests storage/media access permission on Android respecting scoped storage and Google Play policies
  // static Future<bool> requestStoragePermission() async {
  //   if (!Platform.isAndroid) return true;
  //
  //   final int androidVersion = await getAndroidVersion();
  //   PermissionStatus status;
  //
  //   if (androidVersion >= 33) {
  //     // Android 13+: Request media permissions
  //     status = await Permission.photos.status;
  //     if (!status.isGranted) {
  //       status = await Permission.photos.request();
  //     }
  //   } else {
  //     // Android <=12: Request general storage
  //     status = await Permission.storage.status;
  //     if (!status.isGranted) {
  //       status = await Permission.storage.request();
  //     }
  //   }
  //
  //   if (status.isPermanentlyDenied) {
  //     await openAppSettings();
  //   }
  //
  //   return status.isGranted;
  // }


  /// Get raw Android version string, e.g. "15" or complex strings
  // static Future<String> getRawAndroidVersion() async {
  //   final deviceInfo = DeviceInfoPlugin();
  //   final androidInfo = await deviceInfo.androidInfo;
  //   return androidInfo.version.release; // Returns something like "15"
  // }
  //
  // /// Parse Android version as int for easier comparisons
  // static Future<int> getAndroidVersion() async {
  //   if (Platform.isAndroid) {
  //     final rawVersion = await GlobalPermissionHandler.getRawAndroidVersion();
  //     debugPrint('📱 Raw Android version string: $rawVersion');
  //
  //     // 🔹 Get and print SDK version
  //     final deviceInfo = DeviceInfoPlugin();
  //     final androidInfo = await deviceInfo.androidInfo;
  //     debugPrint('📱 Android SDK version (sdkInt): ${androidInfo.version.sdkInt}');
  //
  //
  //     // Try to parse simple integer version
  //     final simpleVersion = int.tryParse(rawVersion);
  //     if (simpleVersion != null) {
  //       debugPrint('📱 Parsed simple Android version: $simpleVersion');
  //       return simpleVersion;
  //     }
  //
  //     // Regex fallback for complex version strings like "CPH2467_15.0.0.400(EX01)"
  //     final match = RegExp(r'_(\d+)(?:\.\d+)*').firstMatch(rawVersion);
  //     final version = match != null ? int.tryParse(match.group(1) ?? '0') ?? 0 : 0;
  //
  //     debugPrint('📱 Parsed complex Android version: $version');
  //     return version;
  //   }
  //   return 0;
  // }

  /// Generate filename based on current datetime (yyyyMMddHHmmss.jpg)
  static String generateDateTimeFilename() {
    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyyMMddHHmmss');
    return '${formatter.format(now)}.jpg';
  }

  /// Pick image from camera or gallery
  static Future<File?> pickImage(BuildContext context, {bool fromCamera = true}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      );
      return pickedFile != null ? File(pickedFile.path) : null;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  /// Save image to Sanchalan directory (requires permission)
  static Future<File> saveImageToSanchalanDirectory(File imageFile) async {
    if (!(await GlobalPermissionHandler.requestStoragePermission())) {
      throw Exception('Storage permission denied');
    }

    try {
      final Directory sanchalanDir = await getSanchalanImageDirectory();
      final String fileName = generateDateTimeFilename();
      final File savedImage = File('${sanchalanDir.path}/$fileName');
      await savedImage.writeAsBytes(await imageFile.readAsBytes());
      debugPrint('Image saved to: ${savedImage.path}');
      return savedImage;
    } catch (e) {
      debugPrint('Error saving image: $e');
      rethrow;
    }
  }

  /// Edit and save image to Sanchalan directory
  static Future<File?> editImage(BuildContext context, File imageFile) async {
    try {
      final Uint8List? editedBytes = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageEditor(
            image: imageFile.readAsBytesSync(),
          ),
        ),
      );

      if (editedBytes == null) return null;

      final Directory sanchalanDir = await getSanchalanImageDirectory();
      final String fileName = generateDateTimeFilename();
      final File editedFile = File('${sanchalanDir.path}/$fileName');
      await editedFile.writeAsBytes(editedBytes);

      debugPrint('Image edited and saved to: ${editedFile.path}');
      return editedFile;
    } catch (e) {
      debugPrint('Error editing image: $e');
      return null;
    }
  }

  /// Full flow: pick -> edit -> save to phone storage
  // static Future<File?> pickAndEditImage(BuildContext context, {bool fromCamera = true}) async {
  //   try {
  //     debugPrint('📸 Starting pickAndEditImage... (fromCamera: $fromCamera)');
  //
  //     // Request storage permission with updated logic
  //     bool isPermissionGranted = await requestStoragePermission();
  //     debugPrint('📦 Storage permission status: ${isPermissionGranted ? 'granted' : 'denied'}');
  //
  //     if (!isPermissionGranted) {
  //       debugPrint('🚫 Storage permission denied. Cannot proceed.');
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Storage permission is required to pick and save images.')),
  //       );
  //       return null;
  //     }
  //
  //     // Step 1: Pick image (from camera or gallery)
  //     File? imageFile = await pickImage(context, fromCamera: fromCamera);
  //     if (imageFile == null || !await imageFile.exists()) {
  //       debugPrint('❌ No image selected or file does not exist.');
  //       return null;
  //     }
  //     debugPrint('✅ Image picked: ${imageFile.path}');
  //
  //     // Step 2: Edit the picked image
  //     File? editedFile = await editImage(context, imageFile);
  //     if (editedFile == null || !await editedFile.exists()) {
  //       debugPrint('❌ Image editing canceled or file does not exist.');
  //       return null;
  //     }
  //     debugPrint('✅ Image edited: ${editedFile.path}');
  //
  //     // Step 3: Save edited image to Sanchalan directory
  //     File? savedImage = await saveImageToSanchalanDirectory(editedFile);
  //     if (savedImage == null || !await savedImage.exists()) {
  //       debugPrint('❌ Failed to save image to Sanchalan directory.');
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Failed to save the image. Please try again.')),
  //       );
  //       return null;
  //     }
  //     debugPrint('✅ Image successfully saved to: ${savedImage.path}');
  //
  //     return savedImage;
  //   } catch (e, stackTrace) {
  //     debugPrint('❌ Error in pickAndEditImage: $e');
  //     debugPrint('Stack trace: $stackTrace');
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('An error occurred while processing the image: $e')),
  //     );
  //     return null;
  //   }
  // }
///running code
  // static Future<File?> pickAndEditImage(BuildContext context, {bool fromCamera = true}) async {
  //   try {
  //     debugPrint('📸 Starting pickAndEditImage... (fromCamera: $fromCamera)');
  //
  //     bool isPermissionGranted = await GlobalPermissionHandler.requestStoragePermission();
  //     debugPrint('📦 Storage permission status: ${isPermissionGranted ? 'granted' : 'denied'}');
  //
  //     if (!isPermissionGranted) {
  //       debugPrint('🚫 Storage permission denied. Cannot proceed.');
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Storage permission is required to pick and save images.')),
  //       );
  //       return null;
  //     }
  //
  //     File? imageFile = await pickImage(context, fromCamera: fromCamera);
  //     if (imageFile == null || !await imageFile.exists()) {
  //       debugPrint('❌ No image selected or file does not exist.');
  //       return null;
  //     }
  //     debugPrint('✅ Image picked: ${imageFile.path}');
  //
  //     File? editedFile = await editImage(context, imageFile);
  //     if (editedFile == null || !await editedFile.exists()) {
  //       debugPrint('❌ Image editing canceled or file does not exist.');
  //       return null;
  //     }
  //     debugPrint('✅ Image edited: ${editedFile.path}');
  //
  //     File? savedImage = await saveImageToSanchalanDirectory(editedFile);
  //     if (savedImage == null || !await savedImage.exists()) {
  //       debugPrint('❌ Failed to save image to Sanchalan directory.');
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Failed to save the image. Please try again.')),
  //       );
  //       return null;
  //     }
  //     debugPrint('✅ Image successfully saved to: ${savedImage.path}');
  //
  //     return savedImage;
  //   } catch (e, stackTrace) {
  //     debugPrint('❌ Error in pickAndEditImage: $e');
  //     debugPrint('Stack trace: $stackTrace');
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('An error occurred while processing the image: $e')),
  //     );
  //     return null;
  //   }
  // }


///littlebit good
//   static Future<Map<String, dynamic>?> pickAndEditImage(BuildContext context, {bool fromCamera = true}) async {
//     try {
//       final isPermissionGranted = await GlobalPermissionHandler.requestStoragePermission();
//       if (!isPermissionGranted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Storage permission is required.')),
//         );
//         return null;
//       }
//
//       final File? pickedImage = await pickImage(context, fromCamera: fromCamera);
//       if (pickedImage == null || !await pickedImage.exists()) {
//         debugPrint('❌ No image selected.');
//         return null;
//       }
//
//       final File? editedImage = await editImage(context, pickedImage);
//       if (editedImage == null || !await editedImage.exists()) {
//         debugPrint('❌ Image editing canceled.');
//         return null;
//       }
//
//       // ✅ Offload byte reading to background isolate
//       final Uint8List imageBytes = await compute(_readImageBytes, editedImage.path);
//
//       return {
//         'file': editedImage,
//         'preview': imageBytes,
//       };
//     } catch (e, stackTrace) {
//       debugPrint('❌ Exception in pickAndEditImage: $e');
//       debugPrint('🧵 StackTrace: $stackTrace');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error during image operation: $e')),
//       );
//       return null;
//     }
//   }
//
// // ✅ Background isolate function
//   static  Uint8List _readImageBytes(String path) {
//     return File(path).readAsBytesSync();
//   }

  ///this is also ok

  // static Future<String?> pickAndEditImage(BuildContext context, {bool fromCamera = true}) async {
  //   try {
  //     final isPermissionGranted = await GlobalPermissionHandler.requestStoragePermission();
  //     if (!isPermissionGranted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Storage permission is required.')),
  //       );
  //       return null;
  //     }
  //
  //     final File? pickedImage = await pickImage(context, fromCamera: fromCamera);
  //     if (pickedImage == null || !await pickedImage.exists()) return null;
  //
  //     final File? editedImage = await editImage(context, pickedImage);
  //     if (editedImage == null || !await editedImage.exists()) return null;
  //
  //     // ✅ Immediately return file path only, no I/O
  //     return editedImage.path;
  //   } catch (e, stack) {
  //     debugPrint('❌ Error in pickAndEditImage: $e\n$stack');
  //     return null;
  //   }
  // }
  //
  // static Future<Uint8List> loadImageBytes(String path) async {
  //   return compute(_readImageBytes, path);
  // }
  //
  // static Uint8List _readImageBytes(String path) {
  //   return File(path).readAsBytesSync();
  // }

  static Future<Map<String, dynamic>?> pickAndEditImageAsync(
      BuildContext context, {
        bool fromCamera = true,
      }) async {
    try {
      final isPermissionGranted = await GlobalPermissionHandler.requestStoragePermission();
      if (!isPermissionGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Storage permission is required.')),
        );
        return null;
      }

      final File? pickedImage = await pickImage(context, fromCamera: fromCamera);
      if (pickedImage == null || !await pickedImage.exists()) return null;

      // ✅ Compress immediately after pick
      final Uint8List compressed = await compute(_compressImage, pickedImage.path);
      final String tempPath = '${pickedImage.parent.path}/${DateTime.now().millisecondsSinceEpoch}_compressed.jpg';
      await File(tempPath).writeAsBytes(compressed);

      // ✅ Edit compressed image
      final File? editedImage = await editImage(context, File(tempPath));
      if (editedImage == null || !await editedImage.exists()) return null;

      // ✅ Return only path
      return {
        'path': editedImage.path,
      };
    } catch (e, stack) {
      debugPrint('❌ Error in pickAndEditImageAsync: $e\n$stack');
      return null;
    }
  }

  static Uint8List _compressImage(String path) {
    final image = img.decodeImage(File(path).readAsBytesSync());
    final resized = img.copyResize(image!, width: 720); // Resize for smaller UI
    return Uint8List.fromList(img.encodeJpg(resized, quality: 70));
  }

  static Future<Uint8List> loadImageBytes(String path) async {
    return compute(_readImageBytes, path);
  }

  static Uint8List _readImageBytes(String path) {
    return File(path).readAsBytesSync();
  }


  /// Get all images from Sanchalan directory
  static Future<List<File>> getSavedImages() async {
    try {
      final Directory sanchalanDir = await getSanchalanImageDirectory();
      final List<FileSystemEntity> files = sanchalanDir.listSync();
      return files.whereType<File>().toList();
    } catch (e) {
      debugPrint('Error fetching saved images: $e');
      return [];
    }
  }
}

