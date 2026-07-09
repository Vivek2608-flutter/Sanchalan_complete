import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/views/Dashboard/Master-Dashboard/DriverMaster/DriversPage.dart';
import '../../../services/api_service.dart';
import 'DriverViewModel.dart';

class DriverAddViewModel extends ChangeNotifier {
  // int? driverId;
  TextEditingController driverNameController = TextEditingController();
  TextEditingController fatherNameController = TextEditingController();
  TextEditingController driverMobileController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController licenceNoController = TextEditingController();
  TextEditingController validTillController = TextEditingController();
  TextEditingController employmentDateController = TextEditingController();
  TextEditingController adharCardController = TextEditingController();
  TextEditingController driverDepotCodeController = TextEditingController();

  XFile? photoFile;
  XFile? adharCardPhoto;
  XFile? adharCardPhotoBack;
  XFile? licencePhoto;
  // String? photoFile;
  // String? adharCardPhoto;
  // String? adharCardPhotoBack;
  // String? licencePhoto;

  // void setDriverId(int id) {
  //   driverId = id;
  //   notifyListeners();
  // }
  // DriverAddViewModel({this.driverId});

  final ImagePicker _picker = ImagePicker();


  Future<void> selectImage(BuildContext context, String fieldName, bool fromCamera) async {
    try {
      print('Selecting image for $fieldName using ${fromCamera ? 'Camera' : 'Gallery'}');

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
          builder: (context) => ImageEditor(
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
        String extension = result.path.split('.').last.toLowerCase();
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

  // Future<File> _saveUint8ListToFile(Uint8List data) async {
  //   final directory = await getTemporaryDirectory();
  //   final filePath = '${directory.path}/edited_image_${DateTime.now().millisecondsSinceEpoch}.png';
  //   final file = File(filePath);
  //   await file.writeAsBytes(data);
  //   return file;
  // }
  Future<File> _saveUint8ListToFile(Uint8List data, String fileType) async {
    final directory = await getTemporaryDirectory();

    // Determine the correct file extension
    String extension = 'png'; // Default
    if (fileType == 'image/jpeg' || fileType == 'image/jpg') {
      extension = 'jpg';
    } else if (fileType == 'application/pdf') {
      extension = 'pdf';
    }

    final filePath = '${directory.path}/edited_file_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final file = File(filePath);

    await file.writeAsBytes(data);
    return file;
  }



  void _assignImageToField(String fieldName, File imageFile) {
    final imagePath = imageFile.path;
    switch (fieldName) {
      case 'photoFile':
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


  void disposeControllers() {
    driverNameController.dispose();
    fatherNameController.dispose();
    driverMobileController.dispose();
    dobController.dispose();
    licenceNoController.dispose();
    validTillController.dispose();
    employmentDateController.dispose();
    adharCardController.dispose();
    driverDepotCodeController.dispose();
  }



//   Future<void> saveDriverData(BuildContext context) async {
//     try {
//       final token = await ApiService().getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('No token available. Please log in again.');
//       }
//
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse('${ApiService.baseUrl}updatedetails.php'),
//       );
//
//       // Add text fields
//       request.fields['token'] = token;
//       request.fields['type'] = 'driver';
//       request.fields['id'] = driverId.toString();
//       request.fields['driver_name'] = driverNameController.text;
//       request.fields['father_name'] = fatherNameController.text;
//       request.fields['driver_mobile'] = driverMobileController.text;
//       request.fields['dob'] = dobController.text;
//       request.fields['driver_licence_no'] = licenceNoController.text;
//       request.fields['valid_till'] = validTillController.text;
//       request.fields['employment_date'] = employmentDateController.text;
//       request.fields['adhar_card'] = adharCardController.text;
//       request.fields['driver_depot_code'] = driverDepotCodeController.text;
//
//       // Function to add a file to the request
//       Future<void> addFile(String fieldName, XFile? xFile) async {
//         if (xFile != null) {
//           request.files.add(await http.MultipartFile.fromPath(
//             fieldName,
//             xFile.path,
//             filename: basename(xFile.path),
//           ));
//         }
//       }
//
// // Attach images using the actual files
//       await addFile('photo_file', photoFile);
//       await addFile('adhar_card_photo', adharCardPhoto);
//       await addFile('adhar_card_photo_back', adharCardPhotoBack);
//       await addFile('licence_photo', licencePhoto);
//
//
//       // // Add image paths instead of actual images
//       // if (photoFile != null) request.fields['photo_file'] = photoFile!.path;
//       // if (adharCardPhoto != null) request.fields['adhar_card_photo'] = adharCardPhoto!.path;
//       // if (adharCardPhotoBack != null) request.fields['adhar_card_photo_back'] = adharCardPhotoBack!.path;
//       // if (licencePhoto != null) request.fields['licence_photo'] = licencePhoto!.path;
//
//       // Print the data before sending
//       print('--- Sending Data ---');
//       request.fields.forEach((key, value) {
//         print('$key: $value');
//       });
//
//       // Send request
//       var response = await request.send();
//
//       if (response.statusCode == 200) {
//         String responseBody = await response.stream.bytesToString();
//         print('Response: $responseBody');
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Driver data saved successfully!")),
//         );
//
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => DriversPage()),
//         );
//
//         final driverViewmodel = Provider.of<DriverViewModel>(context, listen: false);
//         await driverViewmodel.performRefresh();
//       } else {
//         print("Failed to save driver data. Status Code: ${response.statusCode}");
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to save driver data. Try again!")),
//         );
//       }
//     } catch (e) {
//       print("Error saving driver data: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Failed to save driver data: $e")),
//       );
//     }
//   }

  // Future<void> saveDriverData(BuildContext context) async {
  //   try {
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       throw Exception('No token available. Please log in again.');
  //     }
  //
  //     var url = Uri.parse('${ApiService.baseUrl}updatedetails.php');
  //     var request = http.MultipartRequest('POST', url);
  //
  //     // Headers with token
  //     request.headers['Authorization'] = 'Bearer $token';
  //     request.headers['Content-Type'] = 'multipart/form-data';
  //
  //     // Add Form Data Fields
  //     request.fields.addAll({
  //       'type': 'driver',
  //       'id': driverId.toString(),
  //       'driver_name': driverNameController.text,
  //       'father_name': fatherNameController.text,
  //       'driver_mobile': driverMobileController.text,
  //       'dob': dobController.text,
  //       'driver_licence_no': licenceNoController.text,
  //       'valid_till': validTillController.text,
  //       'employment_date': employmentDateController.text,
  //       'adhar_card': adharCardController.text,
  //       'driver_depot_code': driverDepotCodeController.text,
  //     });
  //
  //     // Attach Files
  //     Future<void> addFile(String fieldName, XFile? xFile) async {
  //       if (xFile != null) {
  //         request.files.add(await http.MultipartFile.fromPath(
  //           fieldName,
  //           xFile.path,
  //           filename: basename(xFile.path),
  //         ));
  //         print('File Added: $fieldName');
  //       }
  //     }
  //
  //     await addFile('photo_file', photoFile);
  //     await addFile('adhar_card_photo', adharCardPhoto);
  //     await addFile('adhar_card_photo_back', adharCardPhotoBack);
  //     await addFile('licence_photo', licencePhoto);
  //
  //     // Send Request
  //     var response = await request.send();
  //     String responseBody = await response.stream.bytesToString();
  //
  //     if (response.statusCode == 200) {
  //       print('Success: $responseBody');
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("Driver data saved successfully!")),
  //       );
  //     } else {
  //       print("Failed: Status Code: ${response.statusCode}, Response: $responseBody");
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("Failed to save driver data. Try again!")),
  //       );
  //     }
  //   } catch (e) {
  //     print("Error: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Failed to save driver data: $e")),
  //     );
  //   }
  // }

  // bool _isSubmitting = false;
  //
  // Future<void> saveDriverData(BuildContext context) async {
  //   if (_isSubmitting) {
  //     print("Already submitting. Skipping request.");
  //     return;
  //   }
  //   _isSubmitting = true;
  //
  //   try {
  //     final token = await ApiService().getToken();
  //     if (token == null) {
  //       throw Exception('Authentication failed. Please log in again.');
  //     }
  //     print("printing Token: $token");
  //
  //     // Prepare form-data fields
  //     final fields = {
  //       'type': 'driver',
  //       'id': driverId.toString(),
  //       'driver_name': driverNameController.text,
  //       'father_name': fatherNameController.text,
  //       'driver_mobile': driverMobileController.text,
  //       'dob': dobController.text,
  //       'driver_licence_no': licenceNoController.text,
  //       'valid_till': validTillController.text,
  //       'employment_date': employmentDateController.text,
  //       'adhar_card': adharCardController.text,
  //       'driver_depot_code': driverDepotCodeController.text,
  //     };
  //
  //     List<http.MultipartFile> files = [];
  //
  //     Future<void> addFile(String fieldName, XFile? xFile) async {
  //       if (xFile != null) {
  //         files.add(await http.MultipartFile.fromPath(fieldName, xFile.path));
  //         print("File Added: $fieldName");
  //       } else {
  //         print("File not found: $fieldName");
  //       }
  //     }
  //
  //     await addFile('photo_file', photoFile);
  //     await addFile('adhar_card_photo', adharCardPhoto);
  //     await addFile('adhar_card_photo_back', adharCardPhotoBack);
  //     await addFile('licence_photo', licencePhoto);
  //
  //     print('Fields are: $fields');
  //     print('Files are: $files');
  //
  //     // Call API using multipart request
  //     await ApiService().multipartRequest(
  //       'updatedetails.php',
  //       fields: fields,
  //       files: files,
  //       onSuccess: (responseData) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text("Driver data saved successfully!")),
  //         );
  //       },
  //       includeTokenInBody: true,
  //     );
  //
  //
  //
  //
  //   } catch (e) {
  //     print("Error saving driver data: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Failed to save driver data: $e")),
  //     );
  //   } finally {
  //     _isSubmitting = false; // Reset flag
  //   }
  // }

  /// Form-data files
  // Future<void> saveDriverData(BuildContext context) async {
  //   final token = await ApiService().getToken();
  //   if (token == null || token.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("❌ No token available. Please log in again.")),
  //     );
  //     return;
  //   }
  //
  //   Map<String, dynamic> requestBody = {
  //     'type': 'driver',
  //     'id': driverId.toString(),
  //     'driver_name': driverNameController.text.trim(),
  //     'father_name': fatherNameController.text.trim(),
  //     'driver_mobile': driverMobileController.text.trim(),
  //     'dob': dobController.text.trim(),
  //     'driver_licence_no': licenceNoController.text.trim(),
  //     'valid_till': validTillController.text.trim(),
  //     'employment_date': employmentDateController.text.trim(),
  //     'adhar_card': adharCardController.text.trim(),
  //     'driver_depot_code': driverDepotCodeController.text.trim(),
  //   };
  //
  //   List<MapEntry<String, File>> files = [];
  //
  //   // Try adding only one file at a time and test
  //   if (photoFile != null) {
  //     files.add(MapEntry('photo_file', File(photoFile!.path)));
  //   }
  //   if (adharCardPhoto != null) {
  //     files.add(MapEntry('adhar_card_photo', File(adharCardPhoto!.path)));
  //   }
  //   if (adharCardPhotoBack != null) {
  //     files.add(MapEntry('adhar_card_photo_back', File(adharCardPhotoBack!.path)));
  //   }
  //   if (licencePhoto != null) {
  //     files.add(MapEntry('licence_photo', File(licencePhoto!.path)));
  //   }
  //
  //   // Try sending 1 file at a time
  //   for (var file in files) {
  //     debugPrint("📂 Testing Upload: ${file.key} - ${file.value.path}");
  //     await ApiService().sendDriverDataWithFiles(
  //       endpoint: 'updatedetails.php',
  //       token: token,
  //       requestBody: requestBody,
  //       files: [file], // Sending only one file at a time
  //       onSuccess: (response) {
  //         debugPrint("✅ File Uploaded Successfully: ${file.key}");
  //       },
  //       onError: (error) {
  //         debugPrint("❌ Failed to Upload: ${file.key} - $error");
  //       },
  //     );
  //     await Future.delayed(Duration(seconds: 2)); // Add small delay to prevent overload
  //   }
  // }

  // Future<void> saveDriverData(BuildContext context) async {
  //   final token = await ApiService().getToken();
  //   if (token == null || token.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("❌ No token available. Please log in again.")),
  //     );
  //     return;
  //   }
  //
  //   Map<String, dynamic> requestBody = {
  //     'type': 'driver',
  //     'id': driverId.toString(),
  //     'driver_name': driverNameController.text.trim(),
  //     'father_name': fatherNameController.text.trim(),
  //     'driver_mobile': driverMobileController.text.trim(),
  //     'dob': dobController.text.trim(),
  //     'driver_licence_no': licenceNoController.text.trim(),
  //     'valid_till': validTillController.text.trim(),
  //     'employment_date': employmentDateController.text.trim(),
  //     'adhar_card': adharCardController.text.trim(),
  //     'driver_depot_code': driverDepotCodeController.text.trim(),
  //   };
  //
  //   List<MapEntry<String, File>> files = [];
  //
  //   if (photoFile != null) files.add(MapEntry('photo_file', File(photoFile!.path)));
  //   if (adharCardPhoto != null) files.add(MapEntry('adhar_card_photo', File(adharCardPhoto!.path)));
  //   if (adharCardPhotoBack != null) files.add(MapEntry('adhar_card_photo_back', File(adharCardPhotoBack!.path)));
  //   if (licencePhoto != null) files.add(MapEntry('licence_photo', File(licencePhoto!.path)));
  //
  //   List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];
  //   // Show loading indicator
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (context) {
  //         return Center(child: CircularProgressIndicator());
  //       },
  //     );
  //   try{
  //     for (var file in files) {
  //       String fileExtension = file.value.path.split('.').last.toLowerCase();
  //       if (!allowedExtensions.contains(fileExtension)) {
  //         debugPrint("⚠️ Skipping unsupported file type: ${file.value.path}");
  //         continue;
  //       }
  //
  //       debugPrint("📂 Uploading File: ${file.key} - ${file.value.path}");
  //       await ApiService().sendMultipartDataWithFiles(
  //         endpoint: 'updatedetails.php',
  //         token: token,
  //         requestBody: requestBody,
  //         files: [file], // Uploading one file at a time
  //         onSuccess: (response) {
  //           debugPrint("✅ File Uploaded Successfully: ${file.key}");
  //         },
  //         onError: (error) {
  //           debugPrint("❌ Failed to Upload: ${file.key} - $error");
  //         },
  //       );
  //       await Future.delayed(Duration(seconds: 1)); // Delay to prevent API overload
  //     }
  //     // Close loading dialog
  //     Navigator.pop(context);
  //
  //     // Show success message
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("🎉 Driver added successfully!")),
  //     );
  //
  //     // Navigate to Driver List Page & refresh list
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(builder: (context) => DriversPage()),
  //     );
  //     final viewModel = Provider.of<DriverViewModel>(context, listen: false);
  //     await viewModel.performRefresh();
  //
  //   } catch (e) {
  //     // Close loading dialog if error occurs
  //     Navigator.pop(context);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("❌ Failed to save driver data: $e")),
  //     );
  //   }
  // }

  Future<void> saveDriverData(BuildContext context) async {
    final token = await ApiService().getToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ No token available. Please log in again.")),
      );
      return;
    }

    Map<String, dynamic> requestBody = {
      'type': 'driver',
      'driver_name': driverNameController.text.trim(),
      'father_name': fatherNameController.text.trim(),
      'driver_mobile': driverMobileController.text.trim(),
      'dob': dobController.text.trim(),
      'driver_licence_no': licenceNoController.text.trim(),
      'valid_till': validTillController.text.trim(),
      'employment_date': employmentDateController.text.trim(),
      'adhar_card': adharCardController.text.trim(),
      'driver_depot_code': driverDepotCodeController.text.trim(),
    };

    List<MapEntry<String, File>> files = [];

    if (photoFile != null) files.add(MapEntry('id_proof_file', File(photoFile!.path)));
    if (adharCardPhoto != null) files.add(MapEntry('adhar_card_photo', File(adharCardPhoto!.path)));
    if (adharCardPhotoBack != null) files.add(MapEntry('adhar_card_photo_back', File(adharCardPhotoBack!.path)));
    if (licencePhoto != null) files.add(MapEntry('licence_photo', File(licencePhoto!.path)));

    List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];
    // bool allFilesUploaded = true;

    List<MapEntry<String, File>> validFiles = [];
    for (var file in files) {
      String fileExtension = file.value.path.split('.').last.toLowerCase();
      if (!allowedExtensions.contains(fileExtension)) {
        debugPrint("⚠️ Skipping unsupported file type: ${file.value.path}");
        continue;
      }
      validFiles.add(file);
    }

    bool allFilesUploaded = true;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Center(child: CircularProgressIndicator());
      },
    );

    try {
      // for (var file in files) {
      //   String fileExtension = file.value.path.split('.').last.toLowerCase();
      //   if (!allowedExtensions.contains(fileExtension)) {
      //     debugPrint("⚠️ Skipping unsupported file type: ${file.value.path}");
      //     continue;
      //   }

        // debugPrint("📂 Uploading File: ${file.key} - ${file.value.path}");
      debugPrint("📂 Uploading Files: ${validFiles.map((e) => e.key).toList()}");

        await ApiService().sendMultipartDataWithFiles(
          endpoint: 'updatedetails.php',
          token: token,
          requestBody: requestBody,
          //files: [file],
          files: validFiles,
          onSuccess: (response) {
            // debugPrint("✅ File Uploaded Successfully: ${file.key}");
            debugPrint("✅ File Uploaded Successfully: ${validFiles.map((e) => e.key).toList()}");
          },
          onError: (error) {
            // debugPrint("❌ Failed to Upload: ${file.key} - $error");
            debugPrint("❌ Failed to Upload: ${validFiles.map((e) => e.key).toList()}");
            allFilesUploaded = false;
          },
        );

        await Future.delayed(Duration(seconds: 1)); // Prevent API overload
      // }

      // Close loading dialog
      Navigator.pop(context);

      if (allFilesUploaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("🎉 Driver added successfully!")),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DriversPage()),
        );

        final viewModel = Provider.of<DriverViewModel>(context, listen: false);
        await viewModel.performRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ Some files failed to upload. Please try again.")),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to save driver data: $e")),
      );
    }
  }




/// base64 encoded files method
  // bool _isSubmitting = false;
  //
  // Future<void> saveDriverData(BuildContext context) async {
  //   if (_isSubmitting) {
  //     print("Already submitting. Skipping request.");
  //     return;
  //   }
  //   _isSubmitting = true;
  //
  //   try {
  //     final token = await ApiService().getToken();
  //     if (token == null) {
  //       throw Exception('Authentication failed. Please log in again.');
  //     }
  //     print("Printing Token: $token");
  //
  //     // Prepare form-data fields
  //     final fields = {
  //       'type': 'driver',
  //       'id': driverId.toString(),
  //       'driver_name': driverNameController.text,
  //       'father_name': fatherNameController.text,
  //       'driver_mobile': driverMobileController.text,
  //       'dob': dobController.text,
  //       'driver_licence_no': licenceNoController.text,
  //       'valid_till': validTillController.text,
  //       'employment_date': employmentDateController.text,
  //       'adhar_card': adharCardController.text,
  //       'driver_depot_code': driverDepotCodeController.text,
  //     };
  //
  //     List<http.MultipartFile> files = [];
  //
  //     // Function to convert a file to base64
  //     Future<String> encodeFileToBase64(XFile? xFile) async {
  //       if (xFile != null) {
  //         final file = File(xFile.path);
  //         if (await file.exists()) {
  //           final bytes = await file.readAsBytes();
  //           return base64Encode(bytes);
  //         } else {
  //           print("File Not Found: ${xFile.path}");
  //           return '';
  //         }
  //       } else {
  //         print("No File Selected");
  //         return '';
  //       }
  //     }
  //
  //     // Convert files to base64 and add to fields and files list
  //     String photoBase64 = await encodeFileToBase64(photoFile);
  //     String adharCardBase64 = await encodeFileToBase64(adharCardPhoto);
  //     String adharCardBackBase64 = await encodeFileToBase64(adharCardPhotoBack);
  //     String licencePhotoBase64 = await encodeFileToBase64(licencePhoto);
  //
  //     if (photoBase64.isNotEmpty) {
  //       fields['photo_file'] = photoBase64;
  //       // Create an empty file for the multipart (to fulfill the 'files' argument)
  //       files.add(await http.MultipartFile.fromBytes('photo_file', base64Decode(photoBase64), filename: 'photo_file'));
  //     }
  //
  //     if (adharCardBase64.isNotEmpty) {
  //       fields['adhar_card_photo'] = adharCardBase64;
  //       files.add(await http.MultipartFile.fromBytes('adhar_card_photo', base64Decode(adharCardBase64), filename: 'adhar_card_photo'));
  //     }
  //
  //     if (adharCardBackBase64.isNotEmpty) {
  //       fields['adhar_card_photo_back'] = adharCardBackBase64;
  //       files.add(await http.MultipartFile.fromBytes('adhar_card_photo_back', base64Decode(adharCardBackBase64), filename: 'adhar_card_photo_back'));
  //     }
  //
  //     if (licencePhotoBase64.isNotEmpty) {
  //       fields['licence_photo'] = licencePhotoBase64;
  //       files.add(await http.MultipartFile.fromBytes('licence_photo', base64Decode(licencePhotoBase64), filename: 'licence_photo'));
  //     }
  //
  //     print('Fields: $fields');
  //     print('Total Files Attached: ${files.length}');
  //
  //     // Call API using multipart request (include both fields and files)
  //     await ApiService().multipartRequest(
  //       'updatedetails.php',
  //       fields: fields,
  //       files: files, // Passing both fields and files
  //       onSuccess: (responseData) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text("Driver data saved successfully!")),
  //         );
  //       },
  //       includeTokenInBody: true,
  //     );
  //
  //   } catch (e) {
  //     print("Error saving driver data: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Failed to save driver data: $e")),
  //     );
  //   } finally {
  //     _isSubmitting = false; // Reset flag
  //   }
  // }

}
