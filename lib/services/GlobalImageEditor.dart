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

