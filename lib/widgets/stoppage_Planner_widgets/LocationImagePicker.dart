import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import 'dart:typed_data';

import '../../models/Dashboard/Operations_Model/Stoppage Classification/stoppage_model.dart';
import '../../services/globalImageEditorplus.dart';

class LocationImagePicker extends StatefulWidget {
  final Function(List<LocationImage>) onImagesUpdated;

  const LocationImagePicker({Key? key, required this.onImagesUpdated})
      : super(key: key);

  @override
  State<LocationImagePicker> createState() => _LocationImagePickerState();
}

class _LocationImagePickerState extends State<LocationImagePicker> {
  List<LocationImage> _images = [];

  // Future<void> _pickAndEditImage({required bool fromCamera}) async {
  //   if (_images.length >= 4) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Maximum 4 images allowed")),
  //     );
  //     return;
  //   }
  //
  //   final Map<String, dynamic>? result = await GlobalImageEditorPlus.pickAndEditImageAsync(
  //       context, fromCamera: fromCamera);
  //
  //   if (result == null || result['path'] == null) return;
  //
  //   final Position position =
  //   await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  //
  //   final String locationDetails =
  //   await _fetchLocationDetails(position.latitude, position.longitude);
  //
  //   final LocationImage locImage = LocationImage(
  //     path: result['path'],
  //     latitude: position.latitude,
  //     longitude: position.longitude,
  //     locationDetails: locationDetails,
  //   );
  //
  //   setState(() {
  //     _images.add(locImage);
  //     widget.onImagesUpdated(_images);
  //   });
  // }
///perfect code
  // Future<void> _pickAndEditImage({required bool fromCamera}) async {
  //   if (_images.length >= 4) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Maximum 4 images allowed")),
  //     );
  //     return;
  //   }
  //
  //
  //
  //   // Pick and edit image
  //   final Map<String, dynamic>? result =
  //   await GlobalImageEditorPlus.pickAndEditImageAsync(
  //     context,
  //     fromCamera: fromCamera,
  //   );
  //
  //   if (result == null || result['path'] == null) return;
  //
  //   // Convert picked path to File safely
  //   final dynamic picked = result['path'];
  //   File originalFile;
  //   if (picked is XFile) {
  //     originalFile = File(picked.path);
  //   } else if (picked is String) {
  //     originalFile = File(picked);
  //   } else {
  //     return; // unsupported type
  //   }
  //
  //   // Compress image safely
  //   final File? compressedFile = await _compressImage(originalFile);
  //   if (compressedFile == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Image compression failed")),
  //     );
  //     return;
  //   }
  //
  //   // Get current location
  //   final Position position = await Geolocator.getCurrentPosition(
  //     desiredAccuracy: LocationAccuracy.high,
  //   );
  //
  //   // Fetch human-readable address
  //   final String locationDetails =
  //   await _fetchLocationDetails(position.latitude, position.longitude);
  //
  //   // Create LocationImage using compressed file
  //   final LocationImage locImage = LocationImage(
  //     path: compressedFile.path, // compressed image path
  //     latitude: position.latitude,
  //     longitude: position.longitude,
  //     locationDetails: locationDetails,
  //   );
  //
  //   // Update UI
  //   setState(() {
  //     _images.add(locImage);
  //     widget.onImagesUpdated(_images);
  //   });
  // }

  Future<void> _pickAndEditImage({required bool fromCamera}) async {
    if (_images.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Maximum 4 images allowed")),
      );
      return;
    }

    // Pick and edit image using existing GlobalImageEditorPlus
    final Map<String, dynamic>? result =
    await GlobalImageEditorPlus.pickAndEditImageAsync(
      context,
      fromCamera: fromCamera,
    );

    if (result == null || result['path'] == null) return;

    // Convert picked path to File safely
    final dynamic picked = result['path'];
    File imageFile;
    if (picked is XFile) {
      imageFile = File(picked.path);
    } else if (picked is String) {
      imageFile = File(picked);
    } else {
      return; // unsupported type
    }

    // Get current location
    final Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Fetch human-readable address
    final String locationDetails =
    await _fetchLocationDetails(position.latitude, position.longitude);

    // Prepare text to stamp (lat/lng + address + timestamp)
    final String stampText =
        'Lat:${position.latitude.toStringAsFixed(5)}, Lng:${position.longitude.toStringAsFixed(5)}\n'
        '$locationDetails\n'
        '${DateTime.now().toLocal()}';

    // Stamp the text on the image
    final File stampedFile = await _stampTextOnImage(imageFile, stampText);

    // Compress the stamped image
    final File? compressedFile = await _compressImage(stampedFile);
    if (compressedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image compression failed")),
      );
      return;
    }

    // Create LocationImage using compressed & stamped file
    final LocationImage locImage = LocationImage(
      path: compressedFile.path,
      latitude: position.latitude,
      longitude: position.longitude,
      locationDetails: locationDetails,
    );

    // Update UI
    setState(() {
      _images.add(locImage);
      widget.onImagesUpdated(_images);
    });
  }




  /// Stamps multi-line text (location + timestamp) at the bottom of an image

// Stamp the image—location, timestamp, etc.—onto the image file

  Future<File> _stampTextOnImage(File file, String text) async {
    final bytes = await file.readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception('Image decoding failed');
    }
    img.Image image = decoded;

    final img.BitmapFont font = img.arial24;
    final img.Color white = img.ColorRgb8(255, 255, 255);

    const int padding = 10;
    int x = padding;
    int y = image.height - font.lineHeight - padding;

    image = img.drawString(
      image,
      text,
      font: font,
      x: x,
      y: y,
      color: white,
    );

    final stampedPath = '${file.parent.path}/${DateTime.now().millisecondsSinceEpoch}_stamped.jpg';
    final stampedFile = File(stampedPath);
    await stampedFile.writeAsBytes(img.encodeJpg(image, quality: 85));

    return stampedFile;
  }











  /// Compress a File and return a File? safely
  Future<File?> _compressImage(File file) async {
    final dir = file.parent;
    final targetPath =
        "${dir.path}/${DateTime.now().millisecondsSinceEpoch}_compressed.jpg";

    // compressAndGetFile may return XFile? depending on flutter_image_compress version
    final XFile? xfile = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
    );

    if (xfile == null) return null;

    // Convert XFile to File
    final File compressedFile = File(xfile.path);

    // Get compressed file size in KB
    final int fileSizeBytes = compressedFile.lengthSync();
    final double fileSizeKB = fileSizeBytes / 1024;
    debugPrint("Compressed file size: ${fileSizeKB.toStringAsFixed(1)} KB");

    return compressedFile;
  }


  Future<String> _fetchLocationDetails(double lat, double lng) async {
    try {
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey');

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          return data['results'][0]['formatted_address'] ?? '';
        }
      }
    } catch (e) {
      debugPrint("Error fetching location details: $e");
    }
    return '';
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
      widget.onImagesUpdated(_images);
    });
  }

  void _showSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              "Select Image Source",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSourceOption(
                  icon: Icons.camera_alt,
                  label: "Camera",
                  color: Colors.pinkAccent,
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndEditImage(fromCamera: true);
                  },
                ),
                _buildSourceOption(
                  icon: Icons.photo_library,
                  label: "Gallery",
                  color: Colors.indigoAccent,
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndEditImage(fromCamera: false);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 36),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: _images.isEmpty
          ? GestureDetector(
        onTap: _showSourceSheet,
        child: SizedBox(
          height: 140,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                SizedBox(height: 8),
                Text("Tap to add images", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      )
          : GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1,
        ),
        itemCount: _images.length < 4 ? _images.length + 1 : _images.length,
        itemBuilder: (context, index) {
          if (index == _images.length && _images.length < 4) {
            // Add image button
            return GestureDetector(
              onTap: _showSourceSheet,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: const Center(
                  child: Icon(Icons.add_a_photo, size: 36, color: Colors.grey),
                ),
              ),
            );
          }

          final img = _images[index];
          return Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(img.path),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.black54,
                  padding:
                  const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Text(
                    'Lat:${img.latitude.toStringAsFixed(5)}, Lng:${img.longitude.toStringAsFixed(5)}\n${img.locationDetails}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => _removeImage(index),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(2),
                    child:
                    const Icon(Icons.close, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

