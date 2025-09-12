import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../Utils/GlobalPermissionHandler.dart';

class GlobalImageEditorPlus {
  static Future<Map<String, dynamic>?> pickAndEditImageAsync(BuildContext context, {bool fromCamera = true}) async {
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

      final File? editedImage = await editImage(context, pickedImage);
      if (editedImage == null || !await editedImage.exists()) return null;

      return {'path': editedImage.path};
    } catch (e, stack) {
      debugPrint('❌ Error in pickAndEditImageAsync: $e\n$stack');
      return null;
    }
  }

  static Future<File?> pickImage(BuildContext context, {bool fromCamera = true}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1080,
    );

    return picked != null ? File(picked.path) : null;
  }

  static Future<File?> editImage(BuildContext context, File file) async {
    final Uint8List inputBytes = await file.readAsBytes();
    final editedBytes = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ImageEditor(image: inputBytes)),
    );

    if (editedBytes == null) return null;

    final editedFile = await _saveEditedFile(editedBytes);
    return editedFile;
  }

  static Future<File> _saveEditedFile(Uint8List bytes) async {
    final String tempPath = '${Directory.systemTemp.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    final File file = File(tempPath);
    return await file.writeAsBytes(bytes);
  }

  static Future<Uint8List> loadImageBytes(String path) async {
    return compute(_readImageBytes, path);
  }

  static Uint8List _readImageBytes(String path) {
    return File(path).readAsBytesSync();
  }
}
