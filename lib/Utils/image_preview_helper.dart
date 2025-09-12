import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Resizes image in a background isolate to avoid UI thread jank
Future<Uint8List> decodeImageInIsolate(Uint8List data) async {
  return compute(_resizeImage, data);
}

Uint8List _resizeImage(Uint8List data) {
  final decoded = img.decodeImage(data);
  if (decoded == null) return data;

  // Resize image to reduce memory and UI pressure (adjust size as needed)
  final resized = img.copyResize(decoded, width: 512); // Resize for preview
  return Uint8List.fromList(img.encodeJpg(resized, quality: 80));
}
