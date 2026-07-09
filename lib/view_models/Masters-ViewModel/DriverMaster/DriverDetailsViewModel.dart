
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../services/api_service.dart';
import '../../../models/Dashboard/Masters_Model/DriverModel.dart';
import 'DriverViewModel.dart';

class DriverDetailsViewModel extends ChangeNotifier {

  // XFile? _driverPhoto;
  // XFile? _licensePhoto;
  // XFile? _aadhaarFrontPhoto;
  // XFile? _aadhaarBackPhoto;
  final _formKey = GlobalKey<FormState>();
  late Driver driver;
  TextEditingController driverNameController = TextEditingController();
  TextEditingController fatherNameController = TextEditingController();
  TextEditingController driverMobileController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController licenseNumberController = TextEditingController();
  final TextEditingController validTillController = TextEditingController();
  final TextEditingController employmentDateController = TextEditingController();
  TextEditingController driverDepotController = TextEditingController();
  TextEditingController aadhaarController = TextEditingController();

  XFile? photoFile;
  XFile? adharCardPhoto;
  XFile? adharCardPhotoBack;
  XFile? licencePhoto;

  // Optionally: add dispose method
  void disposeControllers() {
    driverNameController.dispose();
    fatherNameController.dispose();
    driverMobileController.dispose();
    dobController.dispose();
    licenseNumberController.dispose();
    validTillController.dispose();
    employmentDateController.dispose();
    aadhaarController.dispose();
    driverDepotController.dispose();
  }

  // Optional: clear method if needed
  void clearControllers() {
    driverNameController.clear();
    fatherNameController.clear();
    driverMobileController.clear();
    dobController.clear();
    licenseNumberController.clear();
    validTillController.clear();
    employmentDateController.clear();
    aadhaarController.clear();
    driverDepotController.clear();
  }

  void populateDriverData(Driver driver) {
    driverNameController.text = driver.driverName ?? '';
    fatherNameController.text = driver.fatherName ?? '';
    driverMobileController.text = driver.driverMobile ?? '';
    dobController.text = driver.dob ?? '';
    licenseNumberController.text = driver.driverLicenseNo ?? '';
    validTillController.text = driver.validTill ?? '';
    employmentDateController.text = driver.employmentDate ?? '';
    aadhaarController.text = driver.aadhaarCard ?? '';
    driverDepotController.text = driver.driverDepotCode ?? '';

    // Reset picked files
    photoFile = null;
    licencePhoto = null;
    adharCardPhoto = null;
    adharCardPhotoBack = null;

    notifyListeners();
  }



  final ImagePicker _picker = ImagePicker();

  Future<void> selectImage(BuildContext context, String fieldName,
      bool fromCamera) async {
    try {
      print('Selecting image for $fieldName using ${fromCamera
          ? 'Camera'
          : 'Gallery'}');

      final XFile? pickedImage = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      );

      if (pickedImage == null) {
        print('No image selected for $fieldName');
        return;
      }

      print('Image picked: ${pickedImage.path}');
      if (!context.mounted) {
        print('Error: Context is not mounted before editing the image.');
        return;
      }

      final Uint8List imageBytes = await File(pickedImage.path).readAsBytes();

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ImageEditor(
                image: imageBytes,
              ),
        ),
      );

      if (result == null) {
        print('Image editing cancelled for $fieldName');
        return;
      }

      File editedFile;

      // if (result is Uint8List) {
      //   print('Received Uint8List result from ImageEditor');
      //   editedFile = await _saveUint8ListToFile(result);
      // } else if (result is File) {
      //   print('Received File result from ImageEditor');
      //   editedFile = result;
      // } else {
      //   print('Unexpected result from ImageEditor');
      //   return;
      // }

      if (result is Uint8List) {
        print('Received Uint8List result from ImageEditor');

        // Determine file type (modify this based on how you detect file types)
        String fileType = 'image/png'; // Default type

        // Example: You may need to pass fileType along with the result from the editor
        editedFile = await _saveUint8ListToFile(result, fileType);
      } else if (result is File) {
        print('Received File result from ImageEditor');

        // Extract file extension
        String extension = result.path
            .split('.')
            .last
            .toLowerCase();
        List<String> allowedExtensions = ['jpeg', 'jpg', 'png', 'pdf'];

        if (allowedExtensions.contains(extension)) {
          editedFile = result;
        } else {
          print('❌ Unsupported file format: $extension');
          return;
        }
      } else {
        print('Unexpected result from ImageEditor');
        return;
      }


      // Assign the image to the correct field
      _assignImageToField(fieldName, editedFile);
    } catch (e, stackTrace) {
      print('Error during image processing for $fieldName: $e');
      print(stackTrace);
    }
  }

  Future<File> _saveUint8ListToFile(Uint8List data, String fileType) async {
    final directory = await getTemporaryDirectory();

    // Determine the correct file extension
    String extension = 'png'; // Default
    if (fileType == 'image/jpeg' || fileType == 'image/jpg') {
      extension = 'jpg';
    } else if (fileType == 'application/pdf') {
      extension = 'pdf';
    }

    final filePath = '${directory.path}/edited_file_${DateTime
        .now()
        .millisecondsSinceEpoch}.$extension';
    final file = File(filePath);

    await file.writeAsBytes(data);
    return file;
  }


  void _assignImageToField(String fieldName, File imageFile) {
    final imagePath = imageFile.path;
    switch (fieldName) {
      case 'id_proof_file':
      //photoFile = XFile(imageFile.path);
        photoFile = XFile(imagePath);
        break;
      case 'adharCardPhoto':
        adharCardPhoto = XFile(imagePath);
        break;
      case 'adharCardPhotoBack':
        adharCardPhotoBack = XFile(imagePath);
        break;
      case 'licencePhoto':
        licencePhoto = XFile(imagePath);
        break;
      default:
        print('Invalid fieldName: $fieldName');
        return;
    }
    print('Image assigned to $fieldName successfully');
    notifyListeners();
  }


  Future<File> _compressFile(File file) async {
    final targetPath = '${file.parent.path}/temp_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
    );

    if (result != null) {
      return File(result.path); // 🔁 Convert XFile to File
    } else {
      debugPrint("⚠️ Compression failed. Using original file.");
      return file;
    }
  }


//====================Driver api end point and Creates a new driver record (Multipart)
  Future<void> updateDriver(BuildContext context, Driver driver) async {
    //if (_formKey.currentState?.validate() != true) return;

    final token = await ApiService().getToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ No token available. Please log in again.")),
      );
      return;
    }

    Map<String, dynamic> requestBody = {
      'type': 'driver',
      'id': driver.driverId.toString(),
      'driver_name': driverNameController.text.trim(),
      'father_name': fatherNameController.text.trim(),
      'driver_mobile': driverMobileController.text.trim(),
      'dob': dobController.text.trim(),
      'driver_licence_no': licenseNumberController.text.trim(),
      'valid_till': validTillController.text.trim(),
      'employment_date': employmentDateController.text.trim(),
      'adhar_card': aadhaarController.text.trim(),
      'driver_depot_code': driverDepotController.text.trim(),
    };

    List<MapEntry<String, File>> files = [];
    List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      Future<File> processXFile(XFile? xfile) async {
        if (xfile != null) {
          return await _compressFile(File(xfile.path));
        }
        throw Exception("No file found");
      }

      Future<File> processURLFile(String url) async {
        File downloaded = await ApiService().downloadFile(url);
        return await _compressFile(downloaded);
      }

      // Attach and compress images
      if (adharCardPhoto != null) {
        files.add(MapEntry('adhar_card_photo', await processXFile(adharCardPhoto)));
      } else if (driver.aadhaarCardPhoto?.isNotEmpty == true) {
        files.add(MapEntry('adhar_card_photo', await processURLFile(driver.aadhaarCardPhoto!)));
      }

      if (adharCardPhotoBack != null) {
        files.add(MapEntry('adhar_card_photo_back', await processXFile(adharCardPhotoBack)));
      } else if (driver.aadhaarCardPhotoBack?.isNotEmpty == true) {
        files.add(MapEntry('adhar_card_photo_back', await processURLFile(driver.aadhaarCardPhotoBack!)));
      }

      if (licencePhoto != null) {
        files.add(MapEntry('licence_photo', await processXFile(licencePhoto)));
      } else if (driver.licencePhoto?.isNotEmpty == true) {
        files.add(MapEntry('licence_photo', await processURLFile(driver.licencePhoto!)));
      }

      if (photoFile != null) {
        files.add(MapEntry('id_proof_file', await processXFile(photoFile)));
      } else if (driver.photoFile?.isNotEmpty == true) {
        files.add(MapEntry('id_proof_file', await processURLFile(driver.photoFile!)));
      }

      // Filter allowed file types
      files = files.where((entry) {
        String ext = entry.value.path.split('.').last.toLowerCase();
        return allowedExtensions.contains(ext);
      }).toList();

      for (var f in files) {
        final size = await f.value.length();
        debugPrint("📂 ${f.key} - ${f.value.path} - ${(size / 1024).toStringAsFixed(2)} KB");
      }
///====================Driver details api end point Updates driver profile and documents========================
      await ApiService().sendMultipartDataWithFiles(
        endpoint: 'updatedetails.php',
        token: token,
        requestBody: requestBody,
        files: files,
        onSuccess: (response) {
          debugPrint("✅ Driver updated successfully.");
        },
        onError: (error) {
          debugPrint("❌ Update failed: $error");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ Update failed: $error")),
          );
        },
      );

      Navigator.pop(context); // close loader
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Driver updated successfully")),
      );

      await Provider.of<DriverViewModel>(context, listen: false).performRefresh();
      Navigator.pop(context); // pop back to previous screen

    } catch (e) {
      Navigator.pop(context); // close loader
      debugPrint("❌ Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error updating driver: $e")),
      );
    }
  }




}