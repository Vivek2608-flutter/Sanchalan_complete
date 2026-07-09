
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
import '../../../models/Dashboard/Masters_Model/ConductorModel.dart';
import '../../../models/Dashboard/Masters_Model/DriverModel.dart';
import 'ConductorViewModel.dart';


class ConductorDetailsViewModel extends ChangeNotifier {

  // XFile? _driverPhoto;
  // XFile? _licensePhoto;
  // XFile? _aadhaarFrontPhoto;
  // XFile? _aadhaarBackPhoto;
  final _formKey = GlobalKey<FormState>();
  late Conductor conductor;

  TextEditingController conductorNameController = TextEditingController();
  TextEditingController conductorFatherNameController = TextEditingController();
  TextEditingController conductorMobileController = TextEditingController();
  TextEditingController conductorDobController = TextEditingController();
  TextEditingController conductorLicenseNumberController = TextEditingController();
  final TextEditingController conductorValidTillController = TextEditingController();
  final TextEditingController conductorEmploymentDateController = TextEditingController();
  TextEditingController conductorTokenController = TextEditingController();
  TextEditingController conductorAadhaarController = TextEditingController();

  XFile? aadhaarFrontPhoto;
  XFile? aadhaarBackPhoto;
  XFile? licencePhoto;

  // Optionally: add dispose method
  void disposeControllers() {
    conductorNameController.dispose();
    conductorFatherNameController.dispose();
    conductorMobileController.dispose();
    conductorDobController.dispose();
    conductorLicenseNumberController.dispose();
    conductorValidTillController.dispose();
    conductorEmploymentDateController.dispose();
    conductorTokenController.dispose();
    conductorAadhaarController.dispose();
  }

  // Optional: clear method if needed
  void clearControllers() {
    conductorNameController.clear();
    conductorFatherNameController.clear();
    conductorMobileController.clear();
    conductorDobController.clear();
    conductorLicenseNumberController.clear();
    conductorValidTillController.clear();
    conductorEmploymentDateController.clear();
    conductorTokenController.clear();
    conductorAadhaarController.clear();
  }

  void populateConductorData(Conductor conductor) {
    conductorNameController.text = conductor.conductorName ?? '';
    conductorFatherNameController.text = conductor.fatherName ?? '';
    conductorMobileController.text = conductor.conductorMobile ?? '';
    conductorDobController.text = conductor.dob ?? '';
    conductorLicenseNumberController.text = conductor.conductorLicenseNo ?? '';
    conductorValidTillController.text = conductor.validTill ?? '';
    conductorEmploymentDateController.text = conductor.employmentDate ?? '';
    conductorAadhaarController.text = conductor.aadhaarCard ?? '';
    conductorTokenController.text = conductor.conductorTokenNumber ?? '';

    /// Reset picked files
    // photoFile = null;
    // licencePhoto = null;
    // adharCardPhoto = null;
    // adharCardPhotoBack = null;
    aadhaarFrontPhoto = null;
    aadhaarBackPhoto = null;
    licencePhoto = null;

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
      // case 'photoFile':
      // //photoFile = XFile(imageFile.path);
      //   photoFile = XFile(imagePath);
      //   break;
      case 'aadhaarFrontPhoto':
        aadhaarFrontPhoto = XFile(imagePath);
        break;
      case 'aadhaarBackPhoto':
        aadhaarBackPhoto = XFile(imagePath);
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


  ///=============================Conductors details api endpoind url Creates a new conductor record (Multipart)===================
  Future<void> updateConductor(BuildContext context, Conductor conductor) async {
    //if (_formKey.currentState?.validate() != true) return;

    final token = await ApiService().getToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ No token available. Please log in again.")),
      );
      return;
    }

    Map<String, dynamic> requestBody = {
      'type': 'conductor',
      'id': conductor.conductorId.toString(),
      'name': conductorNameController.text.trim(),
      'father_name': conductorFatherNameController.text.trim(),  // Assuming you have a 'fatherName' field for conductor
      'mobile_no': conductorMobileController.text.trim(),
      'dob': conductorDobController.text.trim(),
      'conductor_licence_no': conductorLicenseNumberController.text.trim(),
      'valid_till': conductorValidTillController.text.trim(),
      'joining_dt': conductorEmploymentDateController.text.trim(),
      'token_no': conductorTokenController.text.trim(), // Assuming similar field
      'adhar_card': conductorAadhaarController.text.trim(),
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
      if (aadhaarFrontPhoto != null) {
        files.add(MapEntry('aadhaar_file_front', await processXFile(aadhaarFrontPhoto)));
      } else if (conductor.aadhaarCardPhoto?.isNotEmpty == true) {
        files.add(MapEntry('aadhaar_file_front', await processURLFile(conductor.aadhaarCardPhoto!)));
      }

      if (aadhaarBackPhoto != null) {
        files.add(MapEntry('aadhaar_file_back', await processXFile(aadhaarBackPhoto)));
      } else if (conductor.aadhaarCardPhotoBack?.isNotEmpty == true) {
        files.add(MapEntry('aadhaar_file_back', await processURLFile(conductor.aadhaarCardPhotoBack!)));
      }

      if (licencePhoto != null) {
        files.add(MapEntry('conductor_license', await processXFile(licencePhoto)));
      } else if (conductor.licensePhoto?.isNotEmpty == true) {
        files.add(MapEntry('conductor_license', await processURLFile(conductor.licensePhoto!)));
      }

      // if (licencePhoto != null) {
      //   files.add(MapEntry('licence_photo', await processXFile(licencePhoto)));
      // } else if (driver.licencePhoto?.isNotEmpty == true) {
      //   files.add(MapEntry('licence_photo', await processURLFile(driver.licencePhoto!)));
      // }

      // if (photoFile != null) {
      //   files.add(MapEntry('photo_file', await processXFile(photoFile)));
      // } else if (driver.photoFile?.isNotEmpty == true) {
      //   files.add(MapEntry('photo_file', await processURLFile(driver.photoFile!)));
      // }

      // Filter allowed file types
      files = files.where((entry) {
        String ext = entry.value.path.split('.').last.toLowerCase();
        return allowedExtensions.contains(ext);
      }).toList();

      for (var f in files) {
        final size = await f.value.length();
        debugPrint("📂 ${f.key} - ${f.value.path} - ${(size / 1024).toStringAsFixed(2)} KB");
      }

      await ApiService().sendMultipartDataWithFiles(
        endpoint: 'updatedetails.php',
        token: token,
        requestBody: requestBody,
        files: files,
        onSuccess: (response) {
          debugPrint("✅ Conductor updated successfully.");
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
        const SnackBar(content: Text("✅ Conductor updated successfully")),
      );

      await Provider.of<ConductorViewModel>(context, listen: false).performRefresh();
      Navigator.pop(context); // pop back to previous screen

    } catch (e) {
      Navigator.pop(context); // close loader
      debugPrint("❌ Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error updating driver: $e")),
      );
    }
  }

  // void updateConductor(Conductor conductor) async {
  //   if (_formKey.currentState!.validate()) {
  //
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       throw Exception('No token available. Please log in again.');
  //     }
  //     final updatedConductorData = {
  //       'token': token,
  //       'type': 'conductor',
  //       'id': conductor.conductorId,
  //       'name': conductorNameController.text,
  //       'father_name': conductorFatherNameController.text,  // Assuming you have a 'fatherName' field for conductor
  //       'mobile_no': conductorMobileController.text,
  //       'dob': conductorDobController.text,
  //       'conductor_licence_no': conductorLicenseNumberController.text,
  //       'valid_till': conductorValidTillController.text,
  //       'joining_dt': conductorEmploymentDateController.text,
  //       'token_no': conductorTokenController.text, // Assuming similar field
  //       'adhar_card': conductorAadhaarController.text,
  //
  //       // 'license_photo': _conductorLicensePhoto?.path,  // Assuming you have a field for conductor license photo
  //       // 'photo_file': _conductorPhoto?.path,  // Assuming photo file for conductor
  //     };
  //
  //     try {
  //       final apiService = ApiService();
  //       await apiService.postRequest(
  //         'updatedetails.php',
  //         body: updatedConductorData,
  //         onSuccess: (responseData) {
  //
  //           print('printing body data: $updatedConductorData');
  //           print(responseData);
  //
  //           Future.delayed(const Duration(milliseconds: 300), () async {
  //             ScaffoldMessenger.of(context).showSnackBar(
  //               SnackBar(content: Text('Conductor updated successfully')),
  //             );
  //             final conductorViewModel = Provider.of<ConductorViewModel>(context, listen: false);
  //             await conductorViewModel.performRefresh();
  //           });
  //           Navigator.pop(context, updatedConductorData);
  //
  //         },
  //
  //       );
  //     } catch (error) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Failed to update Conductor: $error')),
  //
  //       );
  //
  //     }
  //
  //     // ScaffoldMessenger.of(context).showSnackBar(
  //     //   SnackBar(content: Text('Conductor updated successfully')),
  //     // );
  //     setState(() {
  //       isEditing = false;
  //     });
  //   }
  // }




}