// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart';
// import '../../../../models/Dashboard/Masters_Model/DriverModel.dart';
//
// class DriverDetailsPage extends StatefulWidget {
//   @override
//   _DriverDetailsPageState createState() => _DriverDetailsPageState();
// }
//
// class _DriverDetailsPageState extends State<DriverDetailsPage> {
//   bool isEditing = false; // Track edit mode
//   final _formKey = GlobalKey<FormState>();
//   final ImagePicker _picker = ImagePicker();
//
//   // To store picked images
//   XFile? _driverPhoto;
//   XFile? _licensePhoto;
//   XFile? _aadhaarFrontPhoto;
//   XFile? _aadhaarBackPhoto;
//
//   @override
//   Widget build(BuildContext context) {
//     final driver = ModalRoute.of(context)?.settings.arguments as Driver;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Driver Details', style: TextStyle(color: Colors.white)),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildCard('Driver Status', driver.driverVerification, isStatus: true),
//                 _buildCard('Driver Name', driver.name, isEditable: isEditing),
//                 _buildImageCard('Driver Photo', driver.photo, _driverPhoto),
//                 _buildCard('Father\'s Name', driver.fathersName, isEditable: isEditing),
//                 _buildCard('Mobile No', driver.mobileNumber, isEditable: isEditing),
//                 _buildCard('Date of Birth', driver.dateOfBirth, isEditable: isEditing),
//                 _buildCard('Driving License No', driver.licenseNumber, isEditable: isEditing),
//                 _buildCard('DL Validity', driver.licenseValidity, isEditable: isEditing),
//                 _buildCard('Employment Date', driver.employmentDate, isEditable: isEditing),
//                 _buildCard('Driver Depot Code', driver.driverDepotCode, isEditable: isEditing),
//                 _buildImageCard('Driving License Photo', driver.licensePhoto, _licensePhoto),
//                 _buildCard('Aadhaar No', driver.aadhaarNumber, isEditable: isEditing),
//                 _buildImageCard('Aadhaar Front Photo', driver.aadhaarFront, _aadhaarFrontPhoto),
//                 _buildImageCard('Aadhaar Back Photo', driver.aadhaarBack, _aadhaarBackPhoto),
//               ],
//             ),
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           setState(() {
//             isEditing = !isEditing;
//           });
//         },
//         backgroundColor: Color(0xFF00559D),
//         child: Icon(isEditing ? Icons.check : Icons.edit, color: Colors.white),
//       ),
//       bottomNavigationBar: isEditing
//           ? BottomAppBar(
//         child: Container(
//           padding: EdgeInsets.symmetric(horizontal: 16.0),
//           height: 80.0,
//           child: Align(
//             alignment: Alignment.center,
//             child: ElevatedButton(
//               onPressed: _updateDriver,
//               style: ElevatedButton.styleFrom(
//                 fixedSize: Size(300, 50),
//                 backgroundColor: Color(0xFF00559D),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12.0),
//                 ),
//               ),
//               child: Text(
//                 'Update Driver',
//                 style: TextStyle(fontSize: 16, color: Colors.white),
//               ),
//             ),
//           ),
//         ),
//       )
//           : null,
//     );
//   }
//
//   Widget _buildCard(String title, String? value, {bool isEditable = false, bool isStatus = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           '$title${isEditable ? ' *' : ''}',
//           style: TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//             color: isEditable ? Colors.red : Colors.black,
//           ),
//         ),
//         SizedBox(height: 8),
//         Card(
//           elevation: 3,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.0),
//           ),
//           margin: const EdgeInsets.symmetric(vertical: 8.0),
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 isStatus
//                     ? Text(
//                   value == 'Verified' ? 'Verified' : 'Unverified',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: value == 'Verified' ? Colors.green : Colors.red,
//                   ),
//                 )
//                     : Flexible(
//                   child: isEditable
//                       ? TextFormField(
//                     initialValue: value,
//                     decoration: InputDecoration(
//                       hintText: 'Enter $title',
//                       border: InputBorder.none,
//                     ),
//                     validator: (input) => input?.isEmpty ?? true ? '$title cannot be empty' : null,
//                   )
//                       : Text(
//                     value ?? 'N/A',
//                     style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         SizedBox(height: 16),
//       ],
//     );
//   }
//
//   Widget _buildImageCard(String title, String? imagePath, XFile? photo) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('$title', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//         SizedBox(height: 8),
//         Card(
//           elevation: 3,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.0),
//           ),
//           margin: const EdgeInsets.symmetric(vertical: 8.0),
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Container(
//               width: double.infinity,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   imagePath != null && imagePath.isNotEmpty
//                       ? InkWell(
//                     onTap: () {
//                       if (!isEditing) {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => ImageViewer(imagePath: imagePath),
//                           ),
//                         );
//                       }
//                     },
//                     child: Image.network(
//                       imagePath,
//                       height: 100,
//                       width: 100,
//                       fit: BoxFit.cover,
//                     ),
//                   )
//                       : Container(
//                     height: 100,
//                     width: 100,
//                     color: Colors.grey[300],
//                     child: photo != null
//                         ? Image.file(File(photo.path), fit: BoxFit.cover)
//                         : null,
//                   ),
//                   SizedBox(height: 10),
//                   ElevatedButton(
//                     onPressed: isEditing ? _requestPermissionsAndPickImage : null,
//                     child: Text(isEditing ? 'Select or Capture Image' : 'View Image'),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         SizedBox(height: 16),
//       ],
//     );
//   }
//
//   void _requestPermissionsAndPickImage() async {
//     // Request camera and storage permissions
//     final cameraPermission = await Permission.camera.request();
//     final galleryPermission = await Permission.photos.request();
//
//     if (cameraPermission.isGranted && galleryPermission.isGranted) {
//       print("Permissions granted.");
//       final ImageSource source = await _showImageSourceDialog();
//
//       final XFile? pickedFile = await _picker.pickImage(source: source);
//       if (pickedFile != null) {
//         setState(() {
//           _driverPhoto = pickedFile; // Update with the selected image
//         });
//       }
//     } else {
//       // Show error if permissions are not granted
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please grant camera and gallery permissions')),
//       );
//     }
//   }
//
//   Future<ImageSource> _showImageSourceDialog() async {
//     return await showDialog<ImageSource>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Select Image Source'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, ImageSource.camera),
//             child: Text('Camera'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, ImageSource.gallery),
//             child: Text('Gallery'),
//           ),
//         ],
//       ),
//     ) ?? ImageSource.gallery;
//   }
//
//   void _updateDriver() {
//     if (_formKey.currentState!.validate()) {
//       // Perform update logic
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Driver updated successfully')),
//       );
//       setState(() {
//         isEditing = false;
//       });
//     }
//   }
// }
//
// class ImageViewer extends StatelessWidget {
//   final String imagePath;
//   const ImageViewer({required this.imagePath});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Image Viewer'),
//       ),
//       body: Center(
//         child: Image.network(imagePath),
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import 'package:qtloads_sanchalan/view_models/Masters-ViewModel/DriverMaster/DriverDetailsViewModel.dart';
import '../../../../Utils/bottom_sheet_util.dart';
import '../../../../Utils/image_preview_screen.dart';
import '../../../../Utils/image_utils.dart';
import '../../../../models/Dashboard/Masters_Model/DriverModel.dart';
import '../../../../services/ApiErrorHandler.dart';
import '../../../../services/api_service.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';

class DriverDetailsPage extends StatefulWidget {
  @override
  _DriverDetailsPageState createState() => _DriverDetailsPageState();
}

class _DriverDetailsPageState extends State<DriverDetailsPage> {
  bool isEditing = false; // Track edit mode
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  String driverVerification = 'Unverified';
  bool isOtpVerified = false;

  // To store picked images
  XFile? _driverPhoto;
  XFile? _licensePhoto;
  XFile? _aadhaarFrontPhoto;
  XFile? _aadhaarBackPhoto;
  late Driver driver;

  // TextEditingController _driverNameController = TextEditingController();
  // TextEditingController _fatherNameController = TextEditingController();
  // TextEditingController _driverMobileController = TextEditingController();
  // TextEditingController _dobController = TextEditingController();
  // TextEditingController _licenseNumberController = TextEditingController();
  // final TextEditingController _validTillController = TextEditingController();
  // final TextEditingController _employmentDateController = TextEditingController();
  // TextEditingController _driverDepotController = TextEditingController();
  // TextEditingController _aadhaarController = TextEditingController();


  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   // Check if updated driver data is available
  //   final updatedDriver = ModalRoute.of(context)?.settings.arguments as Driver?;
  //
  //   if (updatedDriver != null) {
  //     setState(() {
  //       // Update the local state with the new driver data
  //       // Initialize controllers with the existing data when editing
  //       _driverNameController.text = updatedDriver.driverName ?? '';
  //       _fatherNameController.text = updatedDriver.fatherName ?? '';
  //       _driverMobileController.text = updatedDriver.driverMobile ?? '';
  //       _licenseNumberController.text = updatedDriver.driverLicenseNo ?? '';
  //       _driverDepotController.text = updatedDriver.driverDepotCode ?? '';
  //       _aadhaarController.text = updatedDriver.aadhaarCard ?? '';
  //       _dobController.text = updatedDriver.dob ?? '';
  //       _validTillController.text = updatedDriver.validTill ?? '';
  //       _employmentDateController.text = updatedDriver.employmentDate ?? '';
  //
  //       driver = updatedDriver;
  //
  //     });
  //   }
  // }

  // @override
  // void dispose() {
  //   _driverNameController.dispose();
  //   _fatherNameController.dispose();
  //   _driverMobileController.dispose();
  //   _dobController.dispose();
  //   _licenseNumberController.dispose();
  //   _validTillController.dispose();
  //   _employmentDateController.dispose();
  //   _driverDepotController.dispose();
  //   _aadhaarController.dispose();
  //   super.dispose();
  // }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //
  //   final updatedDriver = ModalRoute.of(context)?.settings.arguments as Driver?;
  //   final viewModel = Provider.of<DriverDetailsViewModel>(context, listen: false);
  //
  //   if (updatedDriver != null) {
  //     // Store driver if needed in local state
  //     setState(() {
  //       driver = updatedDriver;
  //     });
  //
  //     // Populate ViewModel's controllers with driver data
  //     viewModel.populateDriverData(updatedDriver);
  //   }
  // }
  //
  //
  // @override
  // void initState() {
  //   super.initState();
  //   // WidgetsBinding.instance.addPostFrameCallback((_) {
  //   //   Provider.of<NetworkService>(context, listen: false).initialize(context);
  //   // });
  // }

  // Show date picker and update the corresponding driver field
  // Future<void> _selectDate(BuildContext context, String field) async {
  //   DateTime initialDate = DateTime.now();
  //   DateTime firstDate = DateTime(1900);
  //   DateTime lastDate = DateTime.now();
  //
  //   // Check which field is being edited and set the initial date accordingly
  //   if (field == 'dob') {
  //     initialDate = DateTime.parse(driver.dob);  // Assuming dob is a String
  //   } else if (field == 'validTill') {
  //     initialDate = DateTime.parse(driver.validTill); // Assuming validTill is a String
  //   } else if (field == 'employmentDate') {
  //     initialDate = DateTime.parse(driver.employmentDate); // Assuming employmentDate is a String
  //   }
  //
  //   DateTime? pickedDate = await showDatePicker(
  //     context: context,
  //     initialDate: initialDate,
  //     firstDate: firstDate,
  //     lastDate: lastDate,
  //   );
  //
  //   if (pickedDate != null) {
  //     // Format date to a string and update the relevant field
  //     String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
  //     setState(() {
  //       if (field == 'dob') {
  //         driver.dob = formattedDate;
  //       } else if (field == 'validTill') {
  //         driver.validTill = formattedDate;
  //       } else if (field == 'employmentDate') {
  //         driver.employmentDate = formattedDate;
  //       }
  //     });
  //   }
  // }

  bool _isDataInitialized = false; // Add this as a class-level variable

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isDataInitialized) {
      _isDataInitialized = true;

      final updatedDriver = ModalRoute.of(context)?.settings.arguments as Driver?;
      final viewModel = Provider.of<DriverDetailsViewModel>(context, listen: false);

      if (updatedDriver != null) {
        setState(() {
          driver = updatedDriver;
        });

        // Delay population to avoid build-time notifyListeners() issues
        WidgetsBinding.instance.addPostFrameCallback((_) {
          viewModel.populateDriverData(updatedDriver);
        });
      }
    }
  }

  Future<void> _selectDate(BuildContext context, String field) async {
    final viewModel = Provider.of<DriverDetailsViewModel>(context);
    DateTime initialDate = DateTime.now();
    DateTime firstDate = DateTime.now();
    DateTime lastDate = DateTime.now();

    try {
      // Check which field is being edited and set the initial date accordingly
      if (field == 'dob' && driver.dob.isNotEmpty) {
        initialDate = DateTime.tryParse(driver.dob) ?? DateTime.now();
        lastDate = DateTime.now().subtract(Duration(days: 365 * 18));
        firstDate = DateTime(1900);
      } else if (field == 'valid_till' && driver.validTill.isNotEmpty) {
        initialDate = DateTime.tryParse(driver.validTill) ?? DateTime.now();
        firstDate = DateTime.now(); // Today's date (can't pick before today)
        lastDate = DateTime(2100);
      } else if (field == 'employment_date' && driver.employmentDate.isNotEmpty) {
        initialDate = DateTime.tryParse(driver.employmentDate) ?? DateTime.now();
        firstDate = DateTime(1900); // Starting from an early date
        lastDate = DateTime.now();
      }else{
        initialDate = DateTime(1900, 1, 1);
      }
      print("initialDate: $initialDate, firstDate: $firstDate, lastDate: $lastDate");
      // initialDate = DateTime(1900, 1, 1);
    } catch (e) {
      initialDate = DateTime.now();
      firstDate = DateTime(1900);
      lastDate = DateTime.now();
      print("Error in date selection: $e"); // Fallback to the current date in case of error
    }

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (pickedDate != null) {
      //_validTillController.text = dateFormat.format(pickedDate);
      // Format date to a string and update the relevant field
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        if (field == 'dob') {
          driver.dob = formattedDate;
          viewModel.dobController.text = formattedDate;
        } else if (field == 'valid_till') {
          driver.validTill = formattedDate;
          viewModel.validTillController.text = formattedDate;
        } else if (field == 'employment_date') {
          driver.employmentDate = formattedDate;
          viewModel.employmentDateController.text = formattedDate;
        }
      });
    }
  }


  @override
  // Widget build(BuildContext context) {
  //   SizeConfig.init(context);
  //   final driver = ModalRoute.of(context)?.settings.arguments as Driver;
  //
  //   return Scaffold(
  //     appBar: AppBar(
  //       title: Text('Driver Details', style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(20))),
  //       backgroundColor: Color(0xFF00559D),
  //       leading: IconButton(
  //         icon: Icon(Icons.arrow_back_ios, color: Colors.white),
  //         onPressed: () => Navigator.pop(context),
  //       ),
  //     ),
  //     body: Consumer<DriverViewModel>(
  //         builder: (context, driverViewModel, child) {
  //           // Update the driver object based on the current model data
  //           //final updatedDriver = driverViewModel.selectedDriver ?? driver;
  //           return SingleChildScrollView(
  //             child: Padding(
  //               // padding: EdgeInsets.all(16.0),
  //                padding: SizeConfig.adaptivePadding(16.0),
  //               child: Form(
  //                 key: _formKey,
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     _buildCard('Driver verification Status',
  //                         driver.driverVerification, isStatus: true),
  //                     _buildCard('Driver Name', driver.driverName,
  //                         isEditable: isEditing,
  //                         controller: _driverNameController),
  //                     _buildImageCard(
  //                       'Driver Photo', driver.photoFile, _driverPhoto,
  //                       fieldToUpdate: 'photoFile',),
  //                     _buildCard('Father\'s Name', driver.fatherName,
  //                         isEditable: isEditing,
  //                         controller: _fatherNameController),
  //                     _buildCard('Mobile No', driver.driverMobile,
  //                         isEditable: isEditing,
  //                         showBadge: true,
  //                         isotpVerified: driver.isOtpVerified,
  //                         controller: _driverMobileController),
  //                     _buildDateCard('Date of Birth', driver.dob, 'dob',
  //                         isEditable: isEditing, controller: _dobController),
  //                     _buildCard('Driving License No', driver.driverLicenseNo,
  //                       isEditable: isEditing,
  //                       controller: _licenseNumberController,),
  //                     _buildDateCard(
  //                         'DL Validity', driver.validTill, 'valid_till',
  //                         isEditable: isEditing,
  //                         controller: _validTillController),
  //                     _buildDateCard('Employment Date', driver.employmentDate,
  //                         'employment_date', isEditable: isEditing,
  //                         controller: _employmentDateController),
  //                     _buildCard('Driver Depot Code', driver.driverDepotCode,
  //                       isEditable: isEditing,
  //                       controller: _driverDepotController,),
  //                     _buildImageCard(
  //                       'Driving License Photo', driver.licencePhoto,
  //                       _licensePhoto, fieldToUpdate: 'licencePhoto',),
  //                     _buildCard(
  //                       'Aadhaar No', driver.aadhaarCard, isEditable: isEditing,
  //                       showBadge: true,
  //                       isotpVerified: driver.isOtpVerified,
  //                       controller: _aadhaarController,),
  //                     _buildImageCard(
  //                       'Aadhaar Front Photo', driver.aadhaarCardPhoto,
  //                       _aadhaarFrontPhoto, fieldToUpdate: 'aadhaarCardPhoto',),
  //                     _buildImageCard(
  //                       'Aadhaar Back Photo', driver.aadhaarCardPhotoBack,
  //                       _aadhaarBackPhoto,
  //                       fieldToUpdate: 'aadhaarCardPhotoBack',),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         }
  //     ),
  //     floatingActionButton: FloatingActionButton(
  //       onPressed: () {
  //         setState(() {
  //           isEditing = !isEditing;
  //         });
  //       },
  //       backgroundColor: Color(0xFF00559D),
  //       child: Icon(isEditing ? Icons.check : Icons.edit, color: Colors.white),
  //     ),
  //
  //     bottomNavigationBar: isEditing
  //         ? BottomAppBar(
  //       child: Container(
  //         padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(16.0)),
  //         height: SizeConfig.adaptiveHeight(80.0),
  //         child: Align(
  //           alignment: Alignment.center,
  //           child: ElevatedButton(
  //             onPressed: () => _updateDriver(driver),
  //             style: ElevatedButton.styleFrom(
  //               fixedSize: Size(SizeConfig.adaptiveWidth(300), SizeConfig.adaptiveHeight(50)),
  //               backgroundColor: Color(0xFF00559D),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
  //               ),
  //             ),
  //             child: Text(
  //               'Update Driver',
  //               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.white),
  //             ),
  //           ),
  //         ),
  //       ),
  //     )
  //         : (driver.driverVerification != 'Verified' && driver.isOtpVerified == false)
  //         ? BottomAppBar(
  //       child: Container(
  //         padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(16.0)),
  //         height: SizeConfig.adaptiveHeight(80.0),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             ElevatedButton(
  //               onPressed: () => _verifyOtp(driver),
  //               style: ElevatedButton.styleFrom(
  //                 fixedSize: Size(SizeConfig.adaptiveWidth(150), SizeConfig.adaptiveHeight(50)),
  //                 backgroundColor: Color(0xFF00559D),
  //                 shape: RoundedRectangleBorder(
  //                   borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
  //                 ),
  //               ),
  //               child: Text(
  //                 'Verify via OTP',
  //                 style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.white),
  //               ),
  //             ),
  //             SizedBox(width: SizeConfig.adaptiveWidth(10.0)),
  //             ElevatedButton(
  //               onPressed: () => _verifyDriver(driver),
  //               style: ElevatedButton.styleFrom(
  //                 fixedSize: Size(SizeConfig.adaptiveWidth(150), SizeConfig.adaptiveHeight(50)),
  //                 backgroundColor: Color(0xFF00559D),
  //                 shape: RoundedRectangleBorder(
  //                   borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
  //                 ),
  //               ),
  //               child: Text(
  //                 'Verify Driver',
  //                 style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.white),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     )
  //         : (driver.driverVerification != 'Verified' && driver.isOtpVerified == true)
  //         ? BottomAppBar(
  //       child: Container(
  //         padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(16.0)),
  //         height: SizeConfig.adaptiveHeight(80.0),
  //         child: Align(
  //           alignment: Alignment.center,
  //           child: ElevatedButton(
  //             onPressed: () => _verifyDriver(driver),
  //             style: ElevatedButton.styleFrom(
  //               fixedSize: Size(SizeConfig.adaptiveWidth(300), SizeConfig.adaptiveHeight(50)),
  //               backgroundColor: Color(0xFF00559D),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
  //               ),
  //             ),
  //             child: Text(
  //               'Verify Driver',
  //               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.white),
  //             ),
  //           ),
  //         ),
  //       ),
  //     )
  //         : (driver.driverVerification == 'Verified' && driver.isOtpVerified == false)
  //         ? BottomAppBar(
  //       child: Container(
  //         padding: EdgeInsets.symmetric(horizontal: 16.0),
  //         height: 80.0,
  //         child: Align(
  //           alignment: Alignment.center,
  //           child: ElevatedButton(
  //             onPressed: () => _verifyOtp(driver),
  //             style: ElevatedButton.styleFrom(
  //               fixedSize: Size(300, 50),
  //               backgroundColor: Color(0xFF00559D),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(12.0),
  //               ),
  //             ),
  //             child: Text(
  //               'Verify via OTP',
  //               style: TextStyle(fontSize: 16, color: Colors.white),
  //             ),
  //           ),
  //         ),
  //       ),
  //     )
  //         : SizedBox.shrink(), // No buttons when already verified and OTP verified
  //     // : null,
  //   );
  // }
// New helper method for building date picker card

  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final driver = ModalRoute.of(context)?.settings.arguments as Driver;

    final viewModel = Provider.of<DriverDetailsViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Driver Details', style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(20))),
        ),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<DriverViewModel>(
        builder: (context, driverViewModel, child) {
          return SingleChildScrollView(
            child: Padding(
              padding: SizeConfig.adaptivePadding(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCard('Driver verification Status', driver.driverVerification, isStatus: true),
                    _buildCard('Driver Name', driver.driverName, isEditable: isEditing, controller: viewModel.driverNameController),
                    // buildImagePicker(
                    //   context: context,
                    //   label: "Photo File",
                    //   fieldName: "photoFile",
                    //   // Convert String? file path to XFile?
                    //   imageFile: DriverDetailsViewModel().photoFile,
                    //   isMandatory: true,
                    // ),
                    _buildCard('Father\'s Name', driver.fatherName, isEditable: isEditing, controller: viewModel.fatherNameController),
                    _buildCard('Mobile No', driver.driverMobile, isEditable: isEditing, showBadge: true, isotpVerified: driver.isOtpVerified, controller: viewModel.driverMobileController),
                    _buildDateCard('Date of Birth', driver.dob, 'dob', isEditable: isEditing, controller: viewModel.dobController),
                    _buildCard('Driving License No', driver.driverLicenseNo, isEditable: isEditing, controller: viewModel.licenseNumberController),
                    _buildDateCard('DL Validity', driver.validTill, 'valid_till', isEditable: isEditing, controller: viewModel.validTillController),
                    _buildDateCard('Employment Date', driver.employmentDate, 'employment_date', isEditable: isEditing, controller: viewModel.employmentDateController),
                    _buildCard('Driver Depot Code', driver.driverDepotCode, isEditable: isEditing, controller: viewModel.driverDepotController),
                    //_buildImageCard('Driving License Photo', driver.licencePhoto, _licensePhoto, fieldToUpdate: 'licencePhoto'),
                    // buildImagePicker(
                    //   context: context,
                    //   label: "License Photo",
                    //   fieldName: "licencePhoto",
                    //   imageFile: DriverDetailsViewModel().licencePhoto,
                    //   isMandatory: true,
                    // ),
                    _buildCard('Aadhaar No', driver.aadhaarCard, isEditable: isEditing, showBadge: true, isotpVerified: driver.isOtpVerified, controller: viewModel.aadhaarController),
                    //_buildImageCard('Aadhaar Front Photo', driver.aadhaarCardPhoto, _aadhaarFrontPhoto, fieldToUpdate: 'aadhaarCardPhoto'),
                    // buildImagePicker(
                    //   context: context,
                    //   label: "Photo File",
                    //   fieldName: "photoFile",
                    //   imageFile: viewModel.photoFile, // Access the view model via Provider, not a new instance
                    //   existingImageUrl: driver.photoFile,
                    //   isMandatory: true,
                    //   isEditing: isEditing,
                    // ),
                    //
                    // buildImagePicker(
                    //   context: context,
                    //   label: "License Photo",
                    //   fieldName: "licencePhoto",
                    //   imageFile: viewModel.licencePhoto,
                    //   existingImageUrl: driver.licencePhoto,
                    //   isMandatory: true,
                    //   isEditing: isEditing,
                    // ),
                    //
                    // buildImagePicker(
                    //   context: context,
                    //   label: "Aadhaar Card Photo",
                    //   fieldName: "adharCardPhoto",
                    //   imageFile: viewModel.adharCardPhoto,
                    //   existingImageUrl: driver.aadhaarCardPhoto,
                    //   isMandatory: true,
                    //   isEditing: isEditing,
                    // ),
                    //
                    // buildImagePicker(
                    //   context: context,
                    //   label: "Aadhaar Card Photo Back",
                    //   fieldName: "adharCardPhotoBack",
                    //   imageFile: viewModel.adharCardPhotoBack,
                    //   existingImageUrl: driver.aadhaarCardPhotoBack,
                    //   isMandatory: true,
                    //   isEditing: isEditing,
                    // ),

                    Consumer<DriverDetailsViewModel>(
                      builder: (context, viewModel, _) => buildImagePicker(
                        context: context,
                        label: "Photo File",
                        fieldName: "photoFile",
                        imageFile: viewModel.photoFile,
                        existingImageUrl: driver.photoFile,
                        isMandatory: true,
                        isEditing: isEditing,
                      ),
                    ),

                    Consumer<DriverDetailsViewModel>(
                      builder: (context, viewModel, _) => buildImagePicker(
                        context: context,
                        label: "License Photo",
                        fieldName: "licencePhoto",
                        imageFile: viewModel.licencePhoto,
                        existingImageUrl: driver.licencePhoto,
                        isMandatory: true,
                        isEditing: isEditing,
                      ),
                    ),

                    Consumer<DriverDetailsViewModel>(
                      builder: (context, viewModel, _) => buildImagePicker(
                        context: context,
                        label: "Aadhaar Card Photo",
                        fieldName: "adharCardPhoto",
                        imageFile: viewModel.adharCardPhoto,
                        existingImageUrl: driver.aadhaarCardPhoto,
                        isMandatory: true,
                        isEditing: isEditing,
                      ),
                    ),

                    Consumer<DriverDetailsViewModel>(
                      builder: (context, viewModel, _) => buildImagePicker(
                        context: context,
                        label: "Aadhaar Card Photo Back",
                        fieldName: "adharCardPhotoBack",
                        imageFile: viewModel.adharCardPhotoBack,
                        existingImageUrl: driver.aadhaarCardPhotoBack,
                        isMandatory: true,
                        isEditing: isEditing,
                      ),
                    ),


                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            isEditing = !isEditing;
          });
        },
        backgroundColor: Color(0xFF00559D),
        child: Icon(isEditing ? Icons.check : Icons.edit, color: Colors.white),
      ),
      bottomNavigationBar:  (_buildBottomButtons(driver).isEmpty)
          ? null // No bottom bar if no buttons
          : LayoutBuilder(
        builder: (context, constraints) {
          return BottomAppBar(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(8.0)),
              height: SizeConfig.adaptiveHeight(80.0),
              child: Align(
                alignment: Alignment.center,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _buildBottomButtons(driver),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildBottomButtons(Driver driver) {
    if (isEditing) {
      return [
        ElevatedButton(
          onPressed: () {
            debugPrint("🔄 Update Driver button pressed");
            Provider.of<DriverDetailsViewModel>(context, listen: false)
                .updateDriver(context, driver);
          },


          style: ElevatedButton.styleFrom(
            minimumSize: Size(
              SizeConfig.adaptiveWidth(300),
              SizeConfig.adaptiveHeight(50),
            ),
            backgroundColor: const Color(0xFF00559D),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                SizeConfig.adaptiveRadius(12.0),
              ),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Update Driver',
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(16.0),
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )

      ];
    } else if (driver.driverVerification != 'Verified' && driver.isOtpVerified == false) {
      return [
        _buildOtpButton(driver, 'Verify via OTP', _verifyOtp),
        SizedBox(width: SizeConfig.adaptiveWidth(10.0)),
        _buildOtpButton(driver, 'Verify Driver', _verifyDriver),
      ];
    } else if (driver.driverVerification != 'Verified' && driver.isOtpVerified == true) {
      return [
        _buildOtpButton(driver, 'Verify Driver', _verifyDriver),
      ];
    } else if (driver.driverVerification == 'Verified' && driver.isOtpVerified == false) {
      return [
        _buildOtpButton(driver, 'Verify via OTP', _verifyOtp),
      ];
    } else {
      return [];
    }
  }

  Widget _buildOtpButton(Driver driver, String text, Function(Driver) onPressed) {
    return ElevatedButton(
      onPressed: () => onPressed(driver),
      style: ElevatedButton.styleFrom(
        minimumSize: Size(SizeConfig.adaptiveWidth(150), SizeConfig.adaptiveHeight(50)),
        backgroundColor: Color(0xFF00559D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          style: TextStyle(
            fontSize: SizeConfig.adaptiveFontSize(16.0),
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }


  Widget _buildDateCard(String label, String dateValue, String field, {bool isEditable = false,TextEditingController? controller,}) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8.0)),
      child: ListTile(
        title: Text(label),
        subtitle: Text(dateValue.isNotEmpty ? DateFormat('dd-MM-yyyy').format(DateTime.parse(dateValue)) : 'Not set'),
        trailing: isEditable
            ? IconButton(
          icon: Icon(Icons.calendar_today),
          onPressed: () => _selectDate(context, field),
        )
            : null,
      ),
    );
  }

  Widget _buildCard(
      String title,
      String? value, {
        bool isEditable = false,
        bool isStatus = false,
        bool showBadge = false,
        bool isotpVerified = false,
        bool isMandatory = true, // Ensures the asterisk appears
        TextEditingController? controller,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: SizeConfig.adaptiveFontSize(16.0),
                color: Colors.black, // Keep consistent text color
              ),
            ),
            if (isMandatory) // Ensure the asterisk always appears
              Text(
                ' *',
                style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.red),
              ),
            if (showBadge) ...[
              SizedBox(width: SizeConfig.adaptiveWidth(8.0)),
              Icon(
                isotpVerified ? Icons.verified : Icons.cancel,
                color: isotpVerified ? Colors.green : Colors.red,
                //size: 18.0,
                size: SizeConfig.adaptiveSize(18.0),
              ),
            ],
          ],
        ),
        SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
          ),
          margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8.0)),
          child: Padding(
            padding: SizeConfig.adaptivePadding(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isStatus
                    ? Row(
                  children: [
                    Text(
                      value == 'Verified' ? 'Verified' : 'Unverified',
                      style: TextStyle(
                        fontSize: SizeConfig.adaptiveFontSize(16.0),
                        color: value == 'Verified' ? Colors.green : Colors.red,
                      ),
                    ),
                    SizedBox(width:SizeConfig.adaptiveWidth(8.0)),
                    Icon(
                      value == 'Verified' ? Icons.verified : Icons.cancel_rounded,
                      color: value == 'Verified' ? Colors.green : Colors.red,
                      size: SizeConfig.adaptiveSize(20.0),
                    ),
                  ],
                )
                    : Flexible(
                  child: isEditable
                      ? TextFormField(
                    //initialValue: value,
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'Enter $title',
                      border: InputBorder.none,
                    ),
                    validator: (input) =>
                    (input?.isEmpty ?? true) ? '$title cannot be empty' : null,
                  )
                      : Text(
                    value ?? 'N/A',
                    //controller.text,
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
      ],
    );
  }

  // Widget _buildImageCard(String title, String? imagePath, XFile? photo, {String? fieldToUpdate}) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text('$title', style: TextStyle(fontWeight: FontWeight.bold, fontSize: SizeConfig.adaptiveFontSize(16.0))),
  //       SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
  //       Card(
  //         elevation: 3,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
  //         ),
  //         margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8.0)),
  //         child: Padding(
  //           padding: SizeConfig.adaptivePadding(16.0),
  //           child: Container(
  //             width: SizeConfig.adaptiveWidth(MediaQuery.of(context).size.width),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 imagePath != null && imagePath.isNotEmpty
  //                     ? InkWell(
  //                   onTap: () {
  //                     if (!isEditing) {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => ImageViewer(imagePath: imagePath),
  //                         ),
  //                       );
  //                     }
  //                   },
  //                   child: Image.network(
  //                     imagePath,
  //                     height: SizeConfig.adaptiveHeight(100),
  //                     width: SizeConfig.adaptiveWidth(100),
  //                     fit: BoxFit.cover,
  //                   ),
  //                 )
  //                     : Container(
  //                   height: SizeConfig.adaptiveHeight(100),
  //                   width: SizeConfig.adaptiveWidth(100),
  //                   color: Colors.grey[300],
  //                   child: photo != null
  //                       ? Image.file(File(photo.path), fit: BoxFit.cover)
  //                       : null,
  //                 ),
  //                 SizedBox(height: SizeConfig.adaptiveHeight(10)),
  //                 ElevatedButton(
  //                   onPressed: isEditing ? () => _requestPermissionsAndPickImage(fieldToUpdate) : () {
  //                     if (!isEditing && imagePath != null && imagePath.isNotEmpty) {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => ImageViewer(imagePath: imagePath),
  //                         ),
  //                       );
  //                     }
  //                   },
  //                   child: Text(isEditing ? 'Select or Capture Image' : 'View Image'),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //       SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
  //     ],
  //   );
  // }
/// imagepicker, requestpermission, show dialogue
  // Widget _buildImageCard(String title, String? imagePath, XFile? photo, {String? fieldToUpdate}) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         title,
  //         style: TextStyle(
  //           fontWeight: FontWeight.bold,
  //           fontSize: SizeConfig.adaptiveFontSize(16.0),
  //         ),
  //       ),
  //       SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
  //       Card(
  //         elevation: 3,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
  //         ),
  //         margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8.0)),
  //         child: Padding(
  //           padding: SizeConfig.adaptivePadding(16.0),
  //           child: Container(
  //             width: SizeConfig.adaptiveWidth(MediaQuery.of(context).size.width),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 photo != null
  //                     ? Image.file(
  //                   File(photo.path),
  //                   height: SizeConfig.adaptiveHeight(100),
  //                   width: SizeConfig.adaptiveWidth(100),
  //                   fit: BoxFit.cover,
  //                 )
  //                     : imagePath != null && imagePath.isNotEmpty
  //                     ? InkWell(
  //                   onTap: () {
  //                     if (!isEditing) {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => ImageViewer(imagePath: imagePath),
  //                         ),
  //                       );
  //                     }
  //                   },
  //                   child: Image.network(
  //                     imagePath,
  //                     height: SizeConfig.adaptiveHeight(100),
  //                     width: SizeConfig.adaptiveWidth(100),
  //                     fit: BoxFit.cover,
  //                   ),
  //                 )
  //                     : Container(
  //                   height: SizeConfig.adaptiveHeight(100),
  //                   width: SizeConfig.adaptiveWidth(100),
  //                   color: Colors.grey[300],
  //                 ),
  //                 SizedBox(height: SizeConfig.adaptiveHeight(10)),
  //                 ElevatedButton(
  //                   onPressed: isEditing
  //                       ? () => _requestPermissionsAndPickImage(fieldToUpdate)
  //                       : () {
  //                     if (imagePath != null && imagePath.isNotEmpty) {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => ImageViewer(imagePath: imagePath),
  //                         ),
  //                       );
  //                     }
  //                   },
  //                   child: Text(isEditing ? 'Select or Capture Image' : 'View Image'),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //       SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
  //     ],
  //   );
  // }
  //
  //
  // void _requestPermissionsAndPickImage(String? fieldToUpdate) async {
  //   // Request camera and storage permissions
  //   final cameraPermission = await Permission.camera.request();
  //   final galleryPermission = await Permission.photos.request();
  //
  //   if (cameraPermission.isGranted && galleryPermission.isGranted) {
  //     print("Permissions granted.");
  //     final ImageSource source = await _showImageSourceDialog();
  //
  //     final XFile? pickedFile = await _picker.pickImage(source: source);
  //     if (pickedFile != null) {
  //       setState(() {
  //         // Update the specific field based on the parameter passed
  //         if(fieldToUpdate == 'photoFile') {
  //           _driverPhoto = pickedFile;
  //         }
  //         else if (fieldToUpdate == 'aadhaarCardPhotoBack') {
  //           _aadhaarBackPhoto = pickedFile;
  //         }
  //         else if(fieldToUpdate == 'aadhaarCardPhoto'){
  //           _aadhaarFrontPhoto = pickedFile;
  //         }
  //         else if(fieldToUpdate == 'licencePhoto') {
  //           _licensePhoto = pickedFile;
  //         }
  //
  //       });
  //     }
  //   } else {
  //     // Show error if permissions are not granted
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Please grant camera and gallery permissions')),
  //     );
  //   }
  // }
  //
  //
  // // Dialog to select whether to use the camera or gallery
  // Future<ImageSource> _showImageSourceDialog() async {
  //   return await showDialog<ImageSource>(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: Text('Select Image Source'),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, ImageSource.camera),
  //           child: Text('Camera'),
  //         ),
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, ImageSource.gallery),
  //           child: Text('Gallery'),
  //         ),
  //       ],
  //     ),
  //   ) ?? ImageSource.gallery;
  // }


  // void _updateDriver() {
  //   if (_formKey.currentState!.validate()) {
  //
  //
  //     // Perform update logic
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Driver updated successfully')),
  //     );
  //     setState(() {
  //       isEditing = false;
  //     });
  //   }
  // }



  // Method to handle OTP verification

  // void _updateDriver(Driver driver) async {
  //   if (_formKey.currentState!.validate()) {
  //     // Collect updated driver data (including any new image files)
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       throw Exception('No token available. Please log in again.');
  //     }
  //     final updatedDriverData = {
  //       'token': token,
  //       'type':'driver',
  //       'id': driver.driverId,
  //       'driver_name': driver.driverName,
  //       'father_name': driver.fatherName,
  //       'driver_mobile': driver.driverMobile,
  //       'dob': driver.dob,
  //       'driver_licence_no': driver.driverLicenseNo,
  //       'valid_till': driver.validTill,
  //       'employment_date': driver.employmentDate,
  //       'driver_depot_code': driver.driverDepotCode,
  //       'adhar_card': driver.aadhaarCard,
  //       'adhar_card_photo': _aadhaarFrontPhoto?.path,  // Example: updating image fields
  //       'adhar_card_photo_back': _aadhaarBackPhoto?.path,
  //       'licence_photo': _licensePhoto?.path,
  //       'photo_file': _driverPhoto?.path,
  //       // Add any other fields that you may have
  //     };
  //
  //     try {
  //       // Call the API to update the driver data
  //       final apiService = ApiService();
  //       await apiService.postRequest(
  //         'updatedetails', // Endpoint to update driver details
  //         body: updatedDriverData,
  //         onSuccess: (responseData) {
  //           // Assuming responseData has the updated driver details
  //           print(responseData);
  //           print('sending body data : $updatedDriverData');
  //           ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(content: Text('Driver updated successfully')),
  //           );
  //
  //           // After updating, return to the Driver Details page with the updated data
  //           Navigator.pop(context, updatedDriverData);
  //         },
  //       );
  //     } catch (error) {
  //       // Handle errors
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Failed to update driver: $error')),
  //       );
  //     }
  //
  //     // Disable editing mode after the update
  //     setState(() {
  //       isEditing = false;
  //     });
  //   }
  // }

  // void _updateDriver(Driver driver) async {
  //
  //   if (_formKey.currentState!.validate()) {
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       throw Exception('No token available. Please log in again.');
  //     }
  //
  //     final updatedDriverData = {
  //       'token': token,
  //       'type': 'driver',
  //       'id': driver.driverId,
  //       'driver_name': _driverNameController.text,
  //       'father_name': _fatherNameController.text,
  //       'driver_mobile': _driverMobileController.text,
  //       'dob': _dobController.text,
  //       'driver_licence_no': _licenseNumberController.text,
  //       'valid_till': _validTillController.text,
  //       'employment_date': _employmentDateController.text,
  //       'driver_depot_code': _driverDepotController.text,
  //       'adhar_card': _aadhaarController.text,
  //       'adhar_card_photo': _aadhaarFrontPhoto?.path,  // Example: updating image fields
  //       'adhar_card_photo_back': _aadhaarBackPhoto?.path,
  //       'licence_photo': _licensePhoto?.path,
  //       'photo_file': _driverPhoto?.path,
  //     };
  //
  //     // // Handle Image Uploads
  //     // if (_driverPhoto != null) updatedDriverData['photo_file'] = _driverPhoto!.path;
  //     // if (_licensePhoto != null) updatedDriverData['licence_photo'] = _licensePhoto!.path;
  //     // if (_aadhaarFrontPhoto != null) updatedDriverData['adhar_card_photo'] = _aadhaarFrontPhoto!.path;
  //     // if (_aadhaarBackPhoto != null) updatedDriverData['adhar_card_photo_back'] = _aadhaarBackPhoto!.path;
  //
  //     try {
  //       final apiService = ApiService();
  //       await apiService.sendMultipartDataWithFiles(
  //         endpoint:'updatedetails.php',
  //         body: updatedDriverData,
  //         onSuccess: (responseData) {
  //
  //           print('printing body data: $updatedDriverData');
  //           print(responseData);
  //
  //           Future.delayed(const Duration(milliseconds: 300), () async {
  //           ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(content: Text('Driver updated successfully')),
  //           );
  //           final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
  //           await driverViewModel.performRefresh();
  //           });
  //           Navigator.pop(context, updatedDriverData);
  //         },
  //       );
  //     } catch (error) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Failed to update driver: $error')),
  //       );
  //     }
  //
  //     setState(() {
  //       isEditing = false;
  //     });
  //   }
  // }

  // void _updateDriver(Driver driver) async {
  //   if (_formKey.currentState!.validate()) {
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("❌ No token available. Please log in again.")),
  //       );
  //       return;
  //     }
  //
  //     Map<String, dynamic> requestBody = {
  //       'type': 'driver',
  //       'id': driver.driverId.toString(),
  //       'driver_name': _driverNameController.text.trim(),
  //       'father_name': _fatherNameController.text.trim(),
  //       'driver_mobile': _driverMobileController.text.trim(),
  //       'dob': _dobController.text.trim(),
  //       'driver_licence_no': _licenseNumberController.text.trim(),
  //       'valid_till': _validTillController.text.trim(),
  //       'employment_date': _employmentDateController.text.trim(),
  //       'driver_depot_code': _driverDepotController.text.trim(),
  //       'adhar_card': _aadhaarController.text.trim(),
  //     };
  //
  //     List<MapEntry<String, File>> files = [];
  //
  //     if (_driverPhoto != null) files.add(MapEntry('photo_file', File(_driverPhoto!.path)));
  //     if (_aadhaarFrontPhoto != null) files.add(MapEntry('adhar_card_photo', File(_aadhaarFrontPhoto!.path)));
  //     if (_aadhaarBackPhoto != null) files.add(MapEntry('adhar_card_photo_back', File(_aadhaarBackPhoto!.path)));
  //     if (_licensePhoto != null) files.add(MapEntry('licence_photo', File(_licensePhoto!.path)));
  //
  //     List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];
  //     bool allFilesUploaded = true;
  //
  //     // Show loading indicator
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (context) => Center(child: CircularProgressIndicator()),
  //     );
  //
  //     try {
  //       for (var file in files) {
  //         String fileExtension = file.value.path.split('.').last.toLowerCase();
  //         if (!allowedExtensions.contains(fileExtension)) {
  //           debugPrint("⚠️ Skipping unsupported file type: ${file.value.path}");
  //           continue;
  //         }
  //
  //         debugPrint("📂 Uploading File: ${file.key} - ${file.value.path}");
  //
  //         await ApiService().sendMultipartDataWithFiles(
  //           endpoint: 'updatedetails.php',
  //           token: token,
  //           requestBody: requestBody,
  //           files: files,
  //           onSuccess: (response) {
  //             debugPrint("✅ File Uploaded Successfully: ${file.key}");
  //           },
  //           onError: (error) {
  //             debugPrint("❌ Failed to Upload: ${file.key} - $error");
  //             allFilesUploaded = false;
  //           },
  //         );
  //
  //         await Future.delayed(Duration(milliseconds: 800)); // Rate limit
  //       }
  //
  //       Navigator.pop(context); // Dismiss loading
  //
  //       if (allFilesUploaded) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text("✅ Driver updated successfully")),
  //         );
  //
  //         final viewModel = Provider.of<DriverViewModel>(context, listen: false);
  //         await viewModel.performRefresh();
  //
  //         Navigator.pop(context, requestBody); // Return to previous screen
  //       } else {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text("⚠️ Some files failed to upload. Please try again.")),
  //         );
  //       }
  //
  //     } catch (e) {
  //       Navigator.pop(context); // Close dialog
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("❌ Failed to update driver: $e")),
  //       );
  //     }
  //
  //     setState(() {
  //       isEditing = false;
  //     });
  //   }
  // }

  // void _updateDriver(Driver driver) async {
  //   if (_formKey.currentState!.validate()) {
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("❌ No token available. Please log in again.")),
  //       );
  //       return;
  //     }
  //
  //     Map<String, dynamic> requestBody = {
  //       'type': 'driver',
  //       'id': driver.driverId.toString(),
  //       'driver_name': _driverNameController.text.trim(),
  //       'father_name': _fatherNameController.text.trim(),
  //       'driver_mobile': _driverMobileController.text.trim(),
  //       'dob': _dobController.text.trim(),
  //       'driver_licence_no': _licenseNumberController.text.trim(),
  //       'valid_till': _validTillController.text.trim(),
  //       'employment_date': _employmentDateController.text.trim(),
  //       'driver_depot_code': _driverDepotController.text.trim(),
  //       'adhar_card': _aadhaarController.text.trim(),
  //     };
  //
  //     List<MapEntry<String, File>> files = [];
  //     List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];
  //
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (context) => Center(child: CircularProgressIndicator()),
  //     );
  //
  //     try {
  //       // Aadhaar Front
  //       if (_aadhaarFrontPhoto != null) {
  //         files.add(MapEntry('adhar_card_photo', File(_aadhaarFrontPhoto!.path)));
  //       } else if (driver.aadhaarCardPhoto != null) {
  //         final file = await ApiService().downloadFile(driver.aadhaarCardPhoto!);
  //         files.add(MapEntry('adhar_card_photo', file));
  //         debugPrint("🪄 Reattaching existing Aadhaar Front");
  //       }
  //
  //       // Aadhaar Back
  //       if (_aadhaarBackPhoto != null) {
  //         files.add(MapEntry('adhar_card_photo_back', File(_aadhaarBackPhoto!.path)));
  //       } else if (driver.aadhaarCardPhotoBack != null) {
  //         final file = await ApiService().downloadFile(driver.aadhaarCardPhotoBack!);
  //         files.add(MapEntry('adhar_card_photo_back', file));
  //         debugPrint("🪄 Reattaching existing Aadhaar Back");
  //       }
  //
  //       // License Photo
  //       if (_licensePhoto != null) {
  //         files.add(MapEntry('licence_photo', File(_licensePhoto!.path)));
  //       } else if (driver.licencePhoto != null) {
  //         final file = await ApiService().downloadFile(driver.licencePhoto!);
  //         files.add(MapEntry('licence_photo', file));
  //         debugPrint("🪄 Reattaching existing License Photo");
  //       }
  //
  //       // Driver Photo
  //       if (_driverPhoto != null) {
  //         files.add(MapEntry('photo_file', File(_driverPhoto!.path)));
  //       } else if (driver.photoFile != null) {
  //         final file = await ApiService().downloadFile(driver.photoFile!);
  //         files.add(MapEntry('photo_file', file));
  //         debugPrint("🪄 Reattaching existing Driver Photo");
  //       }
  //
  //       // Filter unsupported file types
  //       files = files.where((file) {
  //         String ext = file.value.path.split('.').last.toLowerCase();
  //         return allowedExtensions.contains(ext);
  //       }).toList();
  //
  //       debugPrint("📜 Request Data: $requestBody");
  //       debugPrint("📂 Attached Files: ${files.map((e) => '${e.key}: ${e.value.path}').toList()}");
  //
  //       await ApiService().sendMultipartDataWithFiles(
  //         endpoint: 'updatedetails.php',
  //         token: token,
  //         requestBody: requestBody,
  //         files: files,
  //         onSuccess: (response) {
  //           debugPrint("✅ Driver updated successfully.");
  //         },
  //         onError: (error) {
  //           debugPrint("❌ Failed to update driver: $error");
  //           ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(content: Text("❌ Update failed: $error")),
  //           );
  //         },
  //       );
  //
  //       Navigator.pop(context); // close loader
  //
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("✅ Driver updated successfully")),
  //       );
  //
  //       final viewModel = Provider.of<DriverViewModel>(context, listen: false);
  //       await viewModel.performRefresh();
  //
  //       Navigator.pop(context, requestBody);
  //     } catch (e) {
  //       Navigator.pop(context);
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("❌ Failed to update driver: $e")),
  //       );
  //     }
  //
  //     setState(() {
  //       isEditing = false;
  //     });
  //   }
  // }

  Widget buildImagePicker({
    required BuildContext context,
    required String label,
    required String fieldName,
    required XFile? imageFile,
    String? existingImageUrl,
    bool isMandatory = false,
    bool isEditing = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: const TextStyle(fontSize: 16.0, color: Colors.black),
              ),
              if (isMandatory)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(fontSize: 16.0, color: Colors.red),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        GestureDetector(
          onTap: () {
            if (isEditing) {
              showModalBottomSheet(
                context: context,
                builder: (BuildContext bottomSheetContext) {
                  return Wrap(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.camera_alt, color: Color(0xFF00559D)),
                        title: const Text('Capture from Camera'),
                        onTap: () {
                          Navigator.pop(bottomSheetContext);
                          Provider.of<DriverDetailsViewModel>(context, listen: false)
                              .selectImage(context, fieldName, true);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo, color: Color(0xFF00559D)),
                        title: const Text('Select from Gallery'),
                        onTap: () {
                          Navigator.pop(bottomSheetContext);
                          Provider.of<DriverDetailsViewModel>(context, listen: false)
                              .selectImage(context, fieldName, false);
                        },
                      ),
                    ],
                  );
                },
              );
            } else {
              final String? previewUrl = imageFile?.path ??
                  (existingImageUrl != null && existingImageUrl.isNotEmpty ? existingImageUrl : null);

              if (previewUrl != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ImagePreviewScreen(imageUrl: previewUrl),
                  ),
                );
              }
            }
          },
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Container(
              height: 150.0,
              alignment: Alignment.center,
              child: imageFile != null && File(imageFile.path).existsSync()
                  ? Image.file(File(imageFile.path), fit: BoxFit.cover)
                  : (existingImageUrl != null && existingImageUrl.isNotEmpty)
                  ? Image.network(existingImageUrl, fit: BoxFit.cover)
                  : const Text("Tap to select image"),
            ),
          ),
        ),
        if (isMandatory && imageFile == null && (existingImageUrl == null || existingImageUrl.isEmpty))
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              "This field is mandatory",
              style: TextStyle(color: Colors.red, fontSize: 14.0),
            ),
          ),
      ],
    );
  }



  // Future<XFile> compressXFile(XFile originalXFile) async {
  //   File file = File(originalXFile.path);
  //
  //   final targetPath = '${file.parent.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
  //
  //   File? compressedFile = await FlutterImageCompress.compressAndGetFile(
  //     file.absolute.path,
  //     targetPath,
  //     quality: 50, // You can adjust between 0-100
  //     format: CompressFormat.jpeg,
  //   );
  //
  //   if (compressedFile == null) {
  //     throw Exception("Image compression failed");
  //   }
  //
  //   return XFile(compressedFile.path); // ✅ Returning compressed image as XFile
  // }


  // void _updateDriver(Driver driver) async {
  //   if (_formKey.currentState!.validate()) {
  //     final token = await ApiService().getToken();
  //     if (token == null || token.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("❌ No token available. Please log in again.")),
  //       );
  //       return;
  //     }
  //
  //     Map<String, dynamic> requestBody = {
  //       'type': 'driver',
  //       'id': driver.driverId.toString(),
  //       'driver_name': _driverNameController.text.trim(),
  //       'father_name': _fatherNameController.text.trim(),
  //       'driver_mobile': _driverMobileController.text.trim(),
  //       'dob': _dobController.text.trim(),
  //       'driver_licence_no': _licenseNumberController.text.trim(),
  //       'valid_till': _validTillController.text.trim(),
  //       'employment_date': _employmentDateController.text.trim(),
  //       'driver_depot_code': _driverDepotController.text.trim(),
  //       'adhar_card': _aadhaarController.text.trim(),
  //     };
  //
  //     List<MapEntry<String, File>> files = [];
  //     List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'pdf'];
  //
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (context) => Center(child: CircularProgressIndicator()),
  //     );
  //
  //     try {
  //       Future<File> processXFile(XFile? xfile, String fieldName) async {
  //         if (xfile != null) {
  //           File file = File(xfile.path);
  //           File compressed = await _compressFile(file);
  //           return compressed;
  //         }
  //         throw Exception("No file provided for $fieldName");
  //       }
  //
  //       Future<File> processURLFile(String url, String fieldName) async {
  //         File downloaded = await ApiService().downloadFile(url);
  //         File compressed = await _compressFile(downloaded);
  //         return compressed;
  //       }
  //
  //       // Aadhaar Front
  //       if (_aadhaarFrontPhoto != null) {
  //         files.add(MapEntry('adhar_card_photo', await processXFile(_aadhaarFrontPhoto, 'adhar_card_photo')));
  //       } else if (driver.aadhaarCardPhoto != null) {
  //         files.add(MapEntry('adhar_card_photo', await processURLFile(driver.aadhaarCardPhoto!, 'adhar_card_photo')));
  //         debugPrint("🪄 Reattaching existing Aadhaar Front");
  //       }
  //
  //       // Aadhaar Back
  //       if (_aadhaarBackPhoto != null) {
  //         files.add(MapEntry('adhar_card_photo_back', await processXFile(_aadhaarBackPhoto, 'adhar_card_photo_back')));
  //       } else if (driver.aadhaarCardPhotoBack != null) {
  //         files.add(MapEntry('adhar_card_photo_back', await processURLFile(driver.aadhaarCardPhotoBack!, 'adhar_card_photo_back')));
  //         debugPrint("🪄 Reattaching existing Aadhaar Back");
  //       }
  //
  //       // License Photo
  //       if (_licensePhoto != null) {
  //         files.add(MapEntry('licence_photo', await processXFile(_licensePhoto, 'licence_photo')));
  //       } else if (driver.licencePhoto != null) {
  //         files.add(MapEntry('licence_photo', await processURLFile(driver.licencePhoto!, 'licence_photo')));
  //         debugPrint("🪄 Reattaching existing License Photo");
  //       }
  //
  //       // Driver Photo
  //       if (_driverPhoto != null) {
  //         files.add(MapEntry('photo_file', await processXFile(_driverPhoto, 'photo_file')));
  //       } else if (driver.photoFile != null) {
  //         files.add(MapEntry('photo_file', await processURLFile(driver.photoFile!, 'photo_file')));
  //         debugPrint("🪄 Reattaching existing Driver Photo");
  //       }
  //
  //       // Filter unsupported file types
  //       files = files.where((file) {
  //         String ext = file.value.path.split('.').last.toLowerCase();
  //         return allowedExtensions.contains(ext);
  //       }).toList();
  //
  //       // Log request data
  //       debugPrint("📜 Request Data: $requestBody");
  //
  //       // Log file sizes
  //       for (var fileEntry in files) {
  //         final file = fileEntry.value;
  //         final sizeInBytes = await file.length();
  //         final sizeInKB = (sizeInBytes / 1024).toStringAsFixed(2);
  //         final sizeInMB = (sizeInBytes / (1024 * 1024)).toStringAsFixed(2);
  //         debugPrint("📂 ${fileEntry.key}: ${file.path} - $sizeInKB KB ($sizeInMB MB)");
  //       }
  //
  //       // Send request
  //       await ApiService().sendMultipartDataWithFiles(
  //         endpoint: 'updatedetails.php',
  //         token: token,
  //         requestBody: requestBody,
  //         files: files,
  //         onSuccess: (response) {
  //           debugPrint("✅ Driver updated successfully.");
  //         },
  //         onError: (error) {
  //           debugPrint("❌ Failed to update driver: $error");
  //           ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(content: Text("❌ Update failed: $error")),
  //           );
  //         },
  //       );
  //
  //       Navigator.pop(context); // close loader
  //
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("✅ Driver updated successfully")),
  //       );
  //
  //       final viewModel = Provider.of<DriverViewModel>(context, listen: false);
  //       await viewModel.performRefresh();
  //
  //       Navigator.pop(context, requestBody);
  //     } catch (e) {
  //       Navigator.pop(context);
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("❌ Failed to update driver: $e")),
  //       );
  //     }
  //
  //     setState(() {
  //       isEditing = false;
  //     });
  //   }
  // }




  void _verifyOtp(Driver driver) {
    // Your OTP verification logic here
    List<String> requiredFields = [
      driver.aadhaarCard ?? '',
      driver.driverMobile ?? '',
      driver.driverLicenseNo ?? '',
      driver.driverDepotCode ?? '',
      driver.driverName ?? '',
    ];

    // Check if any field is empty
    bool hasPendingDetails = requiredFields.any((field) => field.isEmpty);

    if(hasPendingDetails){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update details before proceeding'),
          duration: Duration(seconds: 3)),

      );
    }else if(!hasPendingDetails){
      print('OTP verification initiated');
      Navigator.pushNamed(context, '/new-driver-verification',
          arguments: {
            'driverId': driver.driverId,
            'mobile_no' : driver.driverMobile,
            'aadhaar_no': driver.aadhaarCard,
          });
    }

  }

// Method to handle Driver verification
  void _verifyDriver(Driver driver) {

    // Your OTP verification logic here
    List<String> requiredFields = [
      driver.aadhaarCard ?? '',
      driver.driverMobile ?? '',
      driver.driverLicenseNo ?? '',
      driver.driverDepotCode ?? '',
      driver.driverName ?? '',
    ];

    // Check if any field is empty
    bool hasPendingDetails = requiredFields.any((field) => field.isEmpty);

    if (driver.driverVerification != 'Verified' && driver.isOtpVerified == false) {
      // Show a dialog asking the user to verify via OTP first
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Verify via OTP'),
          content: Text(
            'You must verify via OTP before verifying the driver. Please complete OTP verification first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Close dialog
              child: Text('OK'),
            ),
          ],
        ),
      );
    } else if (driver.driverVerification != 'Verified' && driver.isOtpVerified == true){

      String verificationMessage = 'Are you sure! you want to Verify the Driver?';

      showCustomBottomSheet(
        context: context,
        message: verificationMessage,
        onConfirm: () async {
          try {
            Navigator.pop(context); // Close the confirmation dialog.

            final token = await ApiService().getToken();
            if (token == null || token.isEmpty) {
              throw Exception('No token available. Please log in again.');
            }

            // Step 1: Call API to verify driver
            final verificationResponse = await ApiService().postRequest<Map<String, dynamic>>(
              'changeStatus.php', // Assuming the endpoint is 'verifydriver'
              body: {
                'type': 'driver',
                'id': driver.driverId,
                'update': 'driver_verification',
                'token': token,
              },
              onSuccess: (data) => data,
            );
            print(verificationResponse);

            if (verificationResponse['status'] == 'success') {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Driver Verified successfully!')),
              );

              // Refresh driver data after verification
              final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
              await driverViewModel.performRefresh();
            } else {
              handleApiError(context, verificationResponse);
            }
          } catch (error) {
            handleApiError(context, error);
          }
        },
        onCancel: () => Navigator.pop(context),
      );

    }
    else{
      print('Driver verification initiated');
    }
  }

}



// class ImagePreviewScreen extends StatelessWidget {
//   final File image;
//
//   const ImagePreviewScreen({super.key, required this.image});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           Center(
//             child: Image.file(image),
//           ),
//           Positioned(
//             top: 40,
//             right: 20,
//             child: GestureDetector(
//               onTap: () => Navigator.pop(context),
//               child: Container(
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.black.withOpacity(0.5),
//                 ),
//                 padding: const EdgeInsets.all(8),
//                 child: const Icon(
//                   Icons.close,
//                   color: Colors.white,
//                   size: 28,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }