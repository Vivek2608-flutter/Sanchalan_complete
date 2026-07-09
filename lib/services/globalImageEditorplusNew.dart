
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../Utils/GlobalPermissionHandler.dart';

class GlobalImageEditorPlusNew {

  static Future<Map<String, dynamic>?> pickAndEditImageAsync(
      BuildContext context,
      {bool fromCamera = true}) async {
    try {
      final isPermissionGranted =
      await GlobalPermissionHandler.requestStoragePermission();

      if (!isPermissionGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Storage permission is required.')),
        );
        return null;
      }

      final File? pickedImage =
      await _pickImage(fromCamera: fromCamera);

      if (pickedImage == null || !await pickedImage.exists()) {
        return null;
      }

      // 🔥 Resize BEFORE opening editor
      final File compressedImage =
      await _compressImage(pickedImage);

      final File? editedImage =
      await _editImage(context, compressedImage);

      if (editedImage == null || !await editedImage.exists()) {
        return null;
      }

      return {'path': editedImage.path};
    } catch (e, stack) {
      debugPrint('❌ Error: $e\n$stack');
      return null;
    }
  }

  static Future<File?> _pickImage({bool fromCamera = true}) async {
    final picker = ImagePicker();

    final XFile? picked = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 100, // keep original quality
    );

    return picked != null ? File(picked.path) : null;
  }

  // 🔥 CRITICAL FUNCTION
  static Future<File> _compressImage(File file) async {
    final String targetPath =
        "${file.parent.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg";

    final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
      minWidth: 1000,
      minHeight: 1000,
    );

    return compressed != null ? File(compressed.path) : file;
  }

  static Future<File?> _editImage(
      BuildContext context,
      File file) async {
    try {
      final Uint8List bytes = await file.readAsBytes();

      final editedBytes = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageEditor(image: bytes),
        ),
      );

      if (editedBytes == null) return null;

      return await _saveEditedFile(editedBytes);
    } catch (e, stack) {
      debugPrint("❌ Editor crash: $e\n$stack");
      return null;
    }
  }

  static Future<File> _saveEditedFile(Uint8List bytes) async {
    final String tempPath =
        '${Directory.systemTemp.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    final File file = File(tempPath);
    return await file.writeAsBytes(bytes);
  }
}