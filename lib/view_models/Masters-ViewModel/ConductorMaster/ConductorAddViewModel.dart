import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../services/api_service.dart';
import '../../../views/Dashboard/Master-Dashboard/ConductorMaster/ConductorsPage.dart';
import 'ConductorViewModel.dart';

class ConductorAddViewModel extends ChangeNotifier {
  int? conductorId;
  TextEditingController conductorNameController = TextEditingController();
  TextEditingController fatherNameController = TextEditingController();
  TextEditingController conductorMobileController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController employmentDateController = TextEditingController();
  TextEditingController adharCardController = TextEditingController();
  TextEditingController conductorTokenNumberController = TextEditingController();
  TextEditingController conductorLicenseNoController = TextEditingController();
  TextEditingController validTillController = TextEditingController();
  TextEditingController workingTypeController = TextEditingController();

  XFile? photoFile;
  XFile? adharCardPhoto;
  XFile? adharCardPhotoBack;
  XFile? licensePhoto;

  void setConductorId(int id) {
    conductorId = id;
    notifyListeners();
  }
  ConductorAddViewModel({this.conductorId});

  final ValueNotifier<String?> selectedOptionNotifier = ValueNotifier<String?>(null); // ValueNotifier for employment type

  // Existing constructor
  //ConductorAddViewModel({this.conductorId});

  // Other methods remain the same

  // Update the selected employment type
  void setSelectedOption(String? value) {
    selectedOptionNotifier.value = value;
    notifyListeners();
  }

  final ImagePicker _picker = ImagePicker();

  // Future<void> selectImage(BuildContext context, String fieldName, bool fromCamera) async {
  //   try {
  //     final XFile? image = await _picker.pickImage(
  //       source: fromCamera ? ImageSource.camera : ImageSource.gallery,
  //
  //     );
  //
  //     if (image != null) {
  //       CroppedFile? croppedImage = await ImageCropper().cropImage(
  //         sourcePath: image.path,
  //         uiSettings: [
  //           AndroidUiSettings(
  //             toolbarTitle: 'Crop Image',
  //             toolbarColor: Color(0xFF00559D),
  //             toolbarWidgetColor: Colors.white,
  //             hideBottomControls: false,
  //             lockAspectRatio: false,
  //           ),
  //           IOSUiSettings(
  //             title: 'Crop Image',
  //           ),
  //         ],
  //       );
  //
  //       if (croppedImage != null) {
  //         final file = File(croppedImage.path);
  //         if (file.existsSync()) {
  //           switch (fieldName) {
  //             case 'photoFile':
  //               photoFile = XFile(croppedImage.path);
  //               break;
  //             case 'adharCardPhoto':
  //               adharCardPhoto = XFile(croppedImage.path);
  //               break;
  //             case 'adharCardPhotoBack':
  //               adharCardPhotoBack = XFile(croppedImage.path);
  //               break;
  //           }
  //           notifyListeners();
  //         } else {
  //           throw Exception("File not found after cropping");
  //         }
  //       }
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Failed to select image: $e")),
  //     );
  //   }
  // }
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
      case 'licensePhoto':
        licensePhoto = XFile(imagePath);
        break;
      default:
        print('Invalid fieldName: $fieldName');
        return;
    }
    print('Image assigned to $fieldName successfully');
    notifyListeners();
  }


  void disposeControllers() {
    conductorTokenNumberController.dispose();
    conductorNameController.dispose();
    fatherNameController.dispose();
    conductorMobileController.dispose();
    dobController.dispose();
    employmentDateController.dispose();
    adharCardController.dispose();

  }

  // Future<void> saveConductorData(BuildContext context) async {
  //   try {
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       throw Exception('No token available. Please log in again.');
  //     }
  //
  //     print('Conductor ID being assigned: $conductorId');
  //
  //     final conductorData = {
  //       'token': token,
  //       'type': 'conductor',
  //       'id':conductorId,
  //       'name': conductorNameController.text,
  //       'father_name': fatherNameController.text,
  //       'mobile_no': conductorMobileController.text,
  //       'dob': dobController.text,
  //       'conductor_licence_no': conductorLicenseNoController.text,
  //       'valid_till': validTillController.text,
  //       'joining_dt': employmentDateController.text,
  //       'token_no' : conductorTokenNumberController.text,
  //       'conductor_type': selectedOptionNotifier.value,
  //       'adhar_card': adharCardController.text,
  //       'aadhaar_file_front': adharCardPhoto?.path,
  //       'aadhaar_file_back': adharCardPhotoBack?.path,
  //     };
  //
  //     await ApiService().postRequest(
  //       'updatedetails.php',
  //       body: conductorData,
  //       onSuccess: (responseData) async {
  //
  //         print('printing body: $conductorData');
  //         print(responseData);
  //
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text("Conductor data saved successfully!")),
  //         );
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => ConductorsPage()),
  //         );
  //         final conductorViewmodel = Provider.of<ConductorViewModel>(context, listen: false);
  //         await conductorViewmodel.performRefresh();
  //       },
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Failed to save conductor data: $e")),
  //     );
  //   }
  // }

  // bool isSaving = false;
  //
  // Future<void> saveConductorData(BuildContext context) async {
  //   if (isSaving) return; // Prevent duplicate clicks
  //   isSaving = true;
  //
  //   final token = await ApiService().getToken();
  //   if (token == null || token.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("❌ No token available. Please log in again.")),
  //     );
  //     return;
  //   }
  //
  //   print('Conductor ID being assigned: $conductorId');
  //
  //   Map<String, dynamic> requestBody = {
  //     'type': 'conductor',
  //     'id':conductorId.toString(),
  //     'name': conductorNameController.text.trim(),
  //     'father_name': fatherNameController.text.trim(),
  //     'mobile_no': conductorMobileController.text.trim(),
  //     'dob': dobController.text.trim(),
  //     'conductor_licence_no': conductorLicenseNoController.text.trim(),
  //     'valid_till': validTillController.text.trim(),
  //     'joining_dt': employmentDateController.text.trim(),
  //     'token_no' : conductorTokenNumberController.text.trim(),
  //     'conductor_type': selectedOptionNotifier.value,
  //     'adhar_card': adharCardController.text.trim(),
  //     // 'aadhaar_file_front': adharCardPhoto?.path.trim(),
  //     // 'aadhaar_file_back': adharCardPhotoBack?.path.trim(),
  //   };
  //
  //   List<MapEntry<String, File>> files = [];
  //   if (photoFile != null) files.add(MapEntry('photo_file', File(photoFile!.path)));
  //   if (adharCardPhoto != null) files.add(MapEntry('adhar_card_photo', File(adharCardPhoto!.path)));
  //   if (adharCardPhotoBack != null) files.add(MapEntry('adhar_card_photo_back', File(adharCardPhotoBack!.path)));
  //
  //   List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];
  //   // Show loading indicator
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) {
  //       return Center(child: CircularProgressIndicator());
  //     },
  //   );
  //   try {
  //     for (var file in files) {
  //       String fileExtension = file.value.path
  //           .split('.')
  //           .last
  //           .toLowerCase();
  //       if (!allowedExtensions.contains(fileExtension)) {
  //         debugPrint("⚠️ Skipping unsupported file type: ${file.value.path}");
  //         continue;
  //       }
  //       debugPrint("📂 Uploading File: ${file.key} - ${file.value.path}");
  //       await ApiService().sendMultipartDataWithFiles(
  //         endpoint: 'updatedetails.php',
  //         token: token,
  //         requestBody: requestBody,
  //         // files: [file],
  //         files: files,
  //         // Uploading one file at a time
  //         onSuccess: (response) {
  //           debugPrint("✅ File Uploaded Successfully: ${file.key}");
  //         },
  //         onError: (error) {
  //           debugPrint("❌ Failed to Upload: ${file.key} - $error");
  //         },
  //       );
  //       await Future.delayed(Duration(seconds: 2)); // Delay to prevent API overload
  //     }
  //     // Close loading dialog
  //     Navigator.pop(context);
  //     isSaving = false;
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Conductor data saved successfully!")),
  //     );
  //     // Navigate to Driver List Page & refresh list
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(builder: (context) => ConductorsPage()),
  //     );
  //     final viewModel = Provider.of<ConductorViewModel>(context, listen: false);
  //     await viewModel.performRefresh();
  //
  //   } catch (e) {
  //     // Close loading dialog if error occurs
  //     Navigator.pop(context);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("❌ Failed to save Conductor data: $e")),
  //     );
  //   }
  // }

  bool isSaving = false;
  Future<void> saveConductorData(BuildContext context) async {
    if (isSaving) return; // Prevent duplicate clicks
    isSaving = true;

    final token = await ApiService().getToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ No token available. Please log in again.")),
      );
      isSaving = false;
      return;
    }

    print('Conductor ID being assigned: $conductorId');

    Map<String, dynamic> requestBody = {
      'type': 'conductor',
      'id': conductorId.toString(),
      'name': conductorNameController.text.trim(),
      'father_name': fatherNameController.text.trim(),
      'mobile_no': conductorMobileController.text.trim(),
      'dob': dobController.text.trim(),
      'conductor_licence_no': conductorLicenseNoController.text.trim(),
      'valid_till': validTillController.text.trim(),
      'joining_dt': employmentDateController.text.trim(),
      'token_no': conductorTokenNumberController.text.trim(),
      'conductor_type': selectedOptionNotifier.value,
      'adhar_card': adharCardController.text.trim(),
    };

    List<MapEntry<String, File>> files = [];

    if (photoFile != null) files.add(MapEntry('photo_file', File(photoFile!.path)));
    if (adharCardPhoto != null) files.add(MapEntry('aadhaar_file_front', File(adharCardPhoto!.path)));
    if (adharCardPhotoBack != null) files.add(MapEntry('aadhaar_file_back', File(adharCardPhotoBack!.path)));
    if (licensePhoto != null) files.add(MapEntry('conductor_license', File(licensePhoto!.path)));

    List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];
    bool allFilesUploaded = true;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      for (var file in files) {
        String fileExtension = file.value.path.split('.').last.toLowerCase();
        if (!allowedExtensions.contains(fileExtension)) {
          debugPrint("⚠️ Skipping unsupported file type: ${file.value.path}");
          continue;
        }

        debugPrint("📂 Uploading File: ${file.key} - ${file.value.path}");

        await ApiService().sendMultipartDataWithFiles(
          endpoint: 'updatedetails.php',
          token: token,
          requestBody: requestBody,
          files: files,
          onSuccess: (response) {
            debugPrint("✅ File Uploaded Successfully: ${file.key}");
          },
          onError: (error) {
            debugPrint("❌ Failed to Upload: ${file.key} - $error");
            allFilesUploaded = false;
          },
        );

        await Future.delayed(Duration(seconds: 1)); // Prevent API overload
      }

      // Close loading dialog
      Navigator.pop(context);

      if (allFilesUploaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("🎉 Conductor added successfully!")),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ConductorsPage()),
        );

        final viewModel = Provider.of<ConductorViewModel>(context, listen: false);
        await viewModel.performRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ Some files failed to upload. Please try again.")),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to save conductor data: $e")),
      );
    } finally {
      isSaving = false;
    }
  }

}
