
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../models/Dashboard/Operations_Model/Fueling_Activity_Model/FuelingActivityModel.dart';
import '../../../../services/api_service.dart';

class FuelingActivityViewModel extends ChangeNotifier {
  bool isLoading = false;
  List<VehicleModel> vehicleList = [];
  List<FuelingVendorModel> fuelingVendors = [];
  List<DriverModel> driverList = [];
  List<FuelingBoothModel> fuelingBooths = [];

  Map<String, dynamic> vehicleDetails = {};
// Controllers for text fields.
  final TextEditingController transactionDateController = TextEditingController();
  final TextEditingController startSOCController = TextEditingController();
  final TextEditingController stopSOCController = TextEditingController();
  final TextEditingController startTimeController = TextEditingController();
  final TextEditingController stopTimeController = TextEditingController();
  final TextEditingController electricityConsumedController = TextEditingController();
  final TextEditingController odometerReadingController = TextEditingController();


  // Error messages
  String? startSOCError;
  String? stopSOCError;
  String? quantityError;
  String? odometerError;
  bool isSubmitting = false;
  DriverModel? selectedDriver;
  FuelingVendorModel? selectedVendor;
  FuelingBoothModel? selectedBooths;
  // String? chargingType;
  //String activeDropdown = "";
  //int? selectedGuns;

  String chargingType = "Fast Charging";
  // void setChargingType(String value) {
  //   chargingType = value;
  //   notifyListeners();
  // }


  XFile? upload_fueling_slip;

  //XFile? receiptFile;
// Update vehicle details
  void setVehicleDetails(Map<String, dynamic> details) {
    vehicleDetails = details;
    notifyListeners();
  }

  int _selectedGuns = 2; // Nullable to track selection
  int get selectedGuns => _selectedGuns; // Getter

  void setSelectedGuns(int value) {
    _selectedGuns = value;
    debugPrint("🔄 selectedGuns updated: $_selectedGuns"); // Debugging
    notifyListeners(); // Notify UI of state change
  }

  String _activeDropdown = ""; // Store active dropdown key

  String get activeDropdown => _activeDropdown;

  void setActiveDropdown(String key) {
    if (_activeDropdown == key) {
      _activeDropdown = ""; // Collapse if the same dropdown is tapped
    } else {
      _activeDropdown = key; // Set new active dropdown
    }
    notifyListeners(); // Notify UI to update
  }

  final ImagePicker _picker = ImagePicker();



  FuelingActivityViewModel() {
    _initListeners();
  }

  void _initListeners() {
    startSOCController.addListener(_validateStartSOC);
    stopSOCController.addListener(_validateStopSOC);
    electricityConsumedController.addListener(_validateQuantity);
    // odometerReadingController.addListener(_validateOdometer);
  }

  void _validateStartSOC() {
    final value = startSOCController.text.trim();
    final soc = double.tryParse(value);

    if (soc == null || soc < 0 || soc > 100) {
      startSOCError = 'Start SOC must be between 0 and 100';
    } else {
      startSOCError = null;
    }

    _validateStopSOC(); // Also validate stop SOC again because of dependency
    notifyListeners();
  }

  void _validateStopSOC() {
    final value = stopSOCController.text.trim();
    final stopSoc = double.tryParse(value);
    final startSoc = double.tryParse(startSOCController.text.trim());

    if (stopSoc == null || stopSoc < 0 || stopSoc > 100) {
      stopSOCError = 'Stop SOC must be between 0 and 100';
    } else if (startSoc != null && stopSoc < startSoc) {
      stopSOCError = 'Stop SOC cannot be less than Start SOC';
    } else {
      stopSOCError = null;
    }

    notifyListeners();
  }

  void _validateQuantity() {
    final value = electricityConsumedController.text.trim();
    final qty = double.tryParse(value);

    if (qty == null || qty <= 0) {
      quantityError = 'Enter a valid electricity consumed value';
    } else {
      quantityError = null;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    transactionDateController.dispose();
    startSOCController.dispose();
    stopSOCController.dispose();
    startTimeController.dispose();
    stopTimeController.dispose();
    electricityConsumedController.dispose();
    odometerReadingController.dispose();
    super.dispose();
  }

  /// **New performRefresh method**
  Future<void> performRefresh() async {
    try {
      isLoading = true;
      notifyListeners();

      print("🔄 Refreshing Fueling Activity Data...");

      // Fetch all required data
      await Future.wait([
        fetchVehicleData("vehicle"),
        fetchVehicleData("fueling_vendor"),
        fetchVehicleData("driver"),
        fetchVehicleData("fueling_booth"),
      ]);

      print("✅ Refresh Complete!");
    } catch (e) {
      print("❌ Error refreshing data: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }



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
          print(' Unsupported file format: $extension');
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
      case 'upload_fueling_slip':
      //photoFile = XFile(imageFile.path);
        upload_fueling_slip = XFile(imagePath);
        break;
      // case 'receiptFile':
      //   receiptFile = XFile(imagePath);
      //   break;
      default:
        print('Invalid fieldName: $fieldName');
        return;
    }
    print('Image assigned to $fieldName successfully');
    notifyListeners();
  }

  ///Fetching Fuel vehicle data
///==================== Fueling Activity api fuellist.php endpoint url==================
  Future<void> fetchVehicleData(String type) async {
    if (isLoading) return;
    isLoading = true;
    notifyListeners();

    print("Fetching data for type: $type...");

    try {
      final response = await ApiService().getRequest(
        "fuellist.php",
        queryParams: {"type": type},
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );


      print("Response for type $type: $response");

      if (response is Map<String, dynamic> && response["status"] == "success") {
        List<Map<String, dynamic>> extractedData = response.entries
            .where((entry) =>
        int.tryParse(entry.key) != null) // Extract only numeric keys
            .map((entry) => entry.value as Map<String, dynamic>)
            .toList();

        print("Extracted Data for type $type: $extractedData");

        if (extractedData.isEmpty) {
          print("No data found for type: $type");
        }

        switch (type) {
          case "vehicle":
            vehicleList =
                extractedData.map((e) => VehicleModel.fromJson(e)).toList();
            break;
          case "driver":
            driverList =
                extractedData.map((e) => DriverModel.fromJson(e)).toList();
            break;
          case "fueling_vendor":
            fuelingVendors =
                extractedData.map((e) => FuelingVendorModel.fromJson(e))
                    .toList();
            if (selectedVendor == null && fuelingVendors.isNotEmpty) {
              selectedVendor = fuelingVendors.first; // or use any logic to choose a default
            }
            break;
          case "fueling_booth":
            fuelingBooths =
                extractedData.map((e) => FuelingBoothModel.fromJson(e))
                    .toList();
            break;
          default:
            print("Unknown type: $type");
        }
      } else {
        _clearListByType(type);
      }
    } catch (e) {
      print("Error fetching data for type $type: $e");
      _clearListByType(type);
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchAssignedDriver(String vehicleId) async {
    try {
      final response = await ApiService().getRequest(
        "fuellist.php",
        queryParams: {
          "vehicle_id": vehicleId,
          "type": "vehicle_driver_map",
        },
        includeTokenInQuery: false,
        onSuccess: (data) => data,
      );

      print("Full API Response: $response");

      if (response is Map<String, dynamic> && response["status"] == "success") {
        final driverId = response["driver_id"]?.toString();

        if (driverId != null && driverList.isNotEmpty) {
          selectedDriver = driverList.firstWhere(
                (d) => d.driverId == driverId,
            orElse: () => DriverModel(
              driverId: driverId,
              driverName: response["driver_name"],
              driverDepotCode: response["driver_depot_code"],
              driverCode: response["driver_code"], // ✅ Add this
            ),
          );

          print("Assigned Driver: ${selectedDriver?.driverName}");
        } else {
          print("Driver ID not found in driver list.");
        }
      } else {
        print("API returned error: ${response["message"]}");
      }
    } catch (e) {
      print("Error fetching assigned driver: $e");
    }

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
      print("⚠️ Compression failed. Using original file.");
      return file;
    }
  }

  Future<void> submitFuelingActivity(BuildContext context) async {
    final token = await ApiService().getToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No token available. Please log in again.")),
      );
      return;
    }

    // Trim inputs
    final startSOCText = startSOCController.text.trim();
    final stopSOCText = stopSOCController.text.trim();
    final odometerText = odometerReadingController.text.trim();
    final quantityText = electricityConsumedController.text.trim();

    if (transactionDateController.text.isEmpty ||
        selectedDriver == null ||
        selectedVendor == null ||
        selectedBooths == null ||
        chargingType == null ||
        _selectedGuns == null ||
        startSOCController.text.isEmpty ||
        stopSOCController.text.isEmpty ||
        startTimeController.text.isEmpty ||
        stopTimeController.text.isEmpty ||
        electricityConsumedController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(" Please fill all required fields."), backgroundColor: Colors.red),
      );
      return;
    }

    // Parse numeric values
    final double? startSOC = double.tryParse(startSOCText);
    final double? stopSOC = double.tryParse(stopSOCText);
    final double? odometer = double.tryParse(odometerText);
    final double? quantity = double.tryParse(quantityText);


    // Validate SOC.
    if (startSOC == null || startSOC < 0 || startSOC > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid start SOC (0-100%)"), backgroundColor: Colors.red),
      );
      return;
    }
    if (stopSOC == null || stopSOC < 0 || stopSOC > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid stop SOC (0-100%)"), backgroundColor: Colors.red),
      );
      return;
    }
    if (stopSOC < startSOC) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Stop SOC cannot be greater than Start SOC"), backgroundColor: Colors.red),
      );
      return;
    }

    // Validate quantity
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid quantity"), backgroundColor: Colors.red),
      );
      return;
    }

    Map<String, dynamic> requestBody = {
      "transaction_date": transactionDateController.text,
      "vehicle": vehicleDetails["registration"] ?? "",
      "fueling_type": vehicleDetails["fuel_type"] ?? "",
      //"driver": selectedDriver,
      "driver": selectedDriver?.driverId ?? "",
      //"vendor": selectedVendor,
      "vendor": selectedVendor?.vendorId ?? "",
      "booth": selectedBooths?.boothId ?? "",
      //"booth": selectedBooths?.boothCode ?? "",
      //"gun_type": chargingType,
      "gun_type": chargingType == "Fast Charging" ? "1" : "2",
      "number_of_guns": _selectedGuns,
      "fueling_start_date": startTimeController.text,
      "fueling_stop_date": stopTimeController.text,
      "fueling_start_soc": startSOCController.text,
      "fueling_stop_soc": stopSOCController.text,
      "quantity": electricityConsumedController.text,
      "current_reading": odometerReadingController.text,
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

      if (upload_fueling_slip != null) {
        files.add(MapEntry('upload_fueling_slip', await processXFile(upload_fueling_slip)));
      }

      files = files.where((entry) {
        String ext = entry.value.path.split('.').last.toLowerCase();
        return allowedExtensions.contains(ext);
      }).toList();

      for (var f in files) {
        final size = await f.value.length();
        print("📂 ${f.key} - ${f.value.path} - ${(size / 1024).toStringAsFixed(2)} KB");
      }

      // ✅ isSuccess flag
      bool isSuccess = false;

      await ApiService().sendMultipartDataWithFiles(
        endpoint: 'fueling.php',
        token: token,
        requestBody: requestBody,
        files: files,
        onSuccess: (response) {
          print("✅ Fueling activity submitted successfully.");
          isSuccess = true; // ✅ sirf success pe true
        },
        onError: (error) {
          print("RAW ERROR: $error");
          String displayError;
          if (error.contains("Token is required")) {
            displayError = "Session expired. Please log in again.";
          } else if (error.contains("Invalid token or unauthorized access.")) {
            displayError = "Unauthorized access. Please re-authenticate or Re-login.";
          } else if (error.contains("Missing required fields")) {
            displayError = "Required fields are missing. Please review the form.";
          } else if (error.contains("Invalid file type")) {
            displayError = "Only JPG, PNG, and PDF files are allowed.";
          } else if (error.contains("Upload directory is not writable.")) {
            displayError = "Server issue: Can't upload file at the moment.";
          } else if (error.contains("File upload failed.")) {
            displayError = "Server issue: Can't upload file at the moment try again after sometime";
          } else if (error.contains("Database error")) {
            displayError = "Something went wrong while saving data.";
          } else if (error.contains("Invalid fueling type")) {
            displayError = "Fuel type is not supported.";
          } else if (error.contains("Duplicate charging record")) {
            displayError = "Duplicate entry! This charging record already exists for the same vehicle, date, dispenser and kWh.";
          } else {
            displayError = error;
          }

          //  Error pe loader close + error message
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("$displayError"), backgroundColor: Colors.red),
          );
        },
      );

      // ✅ Sirf success hone par aage badho
      if (isSuccess) {
        Navigator.pop(context); // close loader
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Fueling Activity Submitted Successfully!"), backgroundColor: Colors.green),
        );
        await Provider.of<FuelingActivityViewModel>(context, listen: false).performRefresh();
        Navigator.pop(context, true);
      }

    } catch (e) {
      Navigator.pop(context);
      print("Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error submitting fueling activity: $e"), backgroundColor: Colors.red),
      );
    }

    // try {
    //   Future<File> processXFile(XFile? xfile) async {
    //     if (xfile != null) {
    //       return await _compressFile(File(xfile.path));
    //     }
    //     throw Exception("No file found");
    //   }
    //
    //   Future<File> processURLFile(String url) async {
    //     File downloaded = await ApiService().downloadFile(url);
    //     return await _compressFile(downloaded);
    //   }
    //
    //   // Attach and compress bill and receipt images
    //   if (upload_fueling_slip != null) {
    //     files.add(MapEntry('upload_fueling_slip', await processXFile(upload_fueling_slip)));
    //     // } else if (billFile?.isNotEmpty == true) {
    //     //   files.add(MapEntry('bill_photo', await processURLFile(billFile!)));
    //   }
    //
    //   // if (receiptFile != null) {
    //   //   files.add(MapEntry('receipt_photo', await processXFile(receiptFile)));
    //   // } else if (existingReceiptUrl?.isNotEmpty == true) {
    //   //   files.add(MapEntry('receipt_photo', await processURLFile(existingReceiptUrl!)));
    //   // }
    //
    //   // Filter allowed file types
    //   files = files.where((entry) {
    //     String ext = entry.value.path.split('.').last.toLowerCase();
    //     return allowedExtensions.contains(ext);
    //   }).toList();
    //
    //   for (var f in files) {
    //     final size = await f.value.length();
    //     debugPrint("📂 ${f.key} - ${f.value.path} - ${(size / 1024).toStringAsFixed(2)} KB");
    //   }
    //
    //   //=========================Submits fueling log with slip photo (Multipart) Fueling api end point===================
    //   await ApiService().sendMultipartDataWithFiles(
    //     endpoint: 'fueling.php',
    //     token: token,
    //     requestBody: requestBody,
    //     files: files,
    //     onSuccess: (response) {
    //       print("Fueling activity submitted successfully.");
    //     },
    //     onError: (error) {
    //       // Handle API error
    //       String displayError;
    //       if (error.contains("Token is required")) {
    //         displayError = "Session expired. Please log in again.";
    //       } else if (error.contains("Invalid token or unauthorized access.")) {
    //         displayError = "Unauthorized access. Please re-authenticate or Re-login.";
    //       } else if (error.contains("Missing required fields")) {
    //         displayError = "Required fields are missing. Please review the form.";
    //       } else if (error.contains("Invalid file type")) {
    //         displayError = "Only JPG, PNG, and PDF files are allowed.";
    //       } else if (error.contains("Upload directory is not writable.")) {
    //         displayError = "Server issue: Can't upload file at the moment.";
    //       }
    //       else if (error.contains("File upload failed.")) {
    //         displayError = "Server issue: Can't upload file at the moment try again after sometime";
    //       } else if (error.contains("Database error")) {
    //         displayError = "Something went wrong while saving data.";
    //       } else if (error.contains("Invalid fueling type")) {
    //         displayError = "Fuel type is not supported.";
    //       } else if (error.contains("Duplicate charging record")) {
    //         displayError = "Duplicate entry! This charging record already exists for the same vehicle, date, dispenser and kWh.";
    //       }else {
    //         displayError = error;
    //       }
    //
    //       ScaffoldMessenger.of(context).showSnackBar(
    //         SnackBar(content: Text("Submission failed: $displayError"), backgroundColor: Colors.red),
    //       );
    //       // debugPrint("❌ Submission failed: $error");
    //       // ScaffoldMessenger.of(context).showSnackBar(
    //       //   SnackBar(content: Text("❌ Submission failed: $error"), backgroundColor: Colors.red),
    //       // );
    //     },
    //   );
    //
    //   Navigator.pop(context); // close loader
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Fueling Activity Submitted Successfully!"), backgroundColor: Colors.green),
    //   );
    //
    //   await Provider.of<FuelingActivityViewModel>(context, listen: false).performRefresh();
    //   Navigator.pop(context, true); // pop with result
    //
    // } catch (e) {
    //   Navigator.pop(context);
    //   debugPrint(" Exception: $e");
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text(" Error submitting fueling activity: $e"), backgroundColor: Colors.red),
    //   );
    // }
  }

  void _clearListByType(String type) {
    switch (type) {
      case "vehicle":
        vehicleList = [];
        break;
      case "fueling_vendor":
        fuelingVendors = [];
        break;
      case "driver":
        driverList = [];
        break;
      case "fueling_booth":
        fuelingBooths = [];
        break;
    }
  }
  void clearFormFields() {
    transactionDateController.clear();
    selectedDriver = null;
    selectedVendor = null;
    selectedBooths = null;
    chargingType;
    _selectedGuns;
    startSOCController.clear();
    stopSOCController.clear();
    startTimeController.clear();
    stopTimeController.clear();
    electricityConsumedController.clear();
    odometerReadingController.clear();
    upload_fueling_slip = null;
    //receiptFile = null;
    notifyListeners(); // Notify UI about the changes
  }

}





