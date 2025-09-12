import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_editor_plus/image_editor_plus.dart';

class CustomImageEditor {
  static final ImagePicker _picker = ImagePicker();

  // Pick Image from Camera or Gallery
  static Future<File?> pickImage(BuildContext context, {required bool fromCamera}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      );

      if (image == null) {
        print('No image selected');
        return null;
      }
      print('Image picked: ${image.path}');
      return File(image.path);
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  // Edit Image using ImageEditorPlus
  static Future<File?> editImage(BuildContext context, File image) async {
    try {
      // Check context before navigation
      if (!context.mounted) {
        print('Error: Context is not mounted before editing the image.');
        return null;
      }

      print('Starting image editing: ${image.path}');

      // Launch ImageEditorPlus and wait for result
      final File? editedImage = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageEditor(
            image: image.readAsBytesSync(),
          ),
        ),
      );

      if (editedImage == null) {
        print('Image editing cancelled or failed.');
        return null;
      }

      print('Image edited: ${editedImage.path}');
      return editedImage;
    } catch (e) {
      print('Error during image editing: $e');
      return null;
    }
  }
}
