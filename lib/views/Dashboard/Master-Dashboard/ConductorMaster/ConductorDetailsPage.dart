import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

// import 'package:qtloads_bms/view_models/Masters-ViewModel/ConductorMaster/ConductorViewModel.dart';
import '../../../../Utils/bottom_sheet_util.dart';
import '../../../../Utils/image_preview_screen.dart';
import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Masters_Model/ConductorModel.dart';
import '../../../../services/ApiErrorHandler.dart';
import '../../../../services/api_service.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Masters-ViewModel/ConductorMaster/ConductorDetailsViewModel.dart';
import '../../../../view_models/Masters-ViewModel/ConductorMaster/ConductorViewModel.dart';

class ConductorDetailsPage extends StatefulWidget {
  @override
  _ConductorDetailsPageState createState() => _ConductorDetailsPageState();
}

class _ConductorDetailsPageState extends State<ConductorDetailsPage> {
  bool isEditing = false; // Track edit mode
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  String conductorVerification = 'Unverified';
  bool isOtpVerified = false;

  // To store picked images
  // XFile? _conductorPhoto;
  // XFile? _licensePhoto;
  // XFile? _aadhaarFrontPhoto;
  // XFile? _aadhaarBackPhoto;

  late Conductor conductor;



  // @override
  // void initState() {
  //   super.initState();
  //
  //   // WidgetsBinding.instance.addPostFrameCallback((_) {
  //   //   Provider.of<NetworkService>(context, listen: false).initialize(context);
  //   // });
  // }

  bool _isDataInitialized = false; // Add this as a class-level variable
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isDataInitialized) {
      _isDataInitialized = true;

      // Check if updated driver data is available
      final updatedConductor = ModalRoute
          .of(context)
          ?.settings
          .arguments as Conductor?;
      final viewModel = Provider.of<ConductorDetailsViewModel>(
          context, listen: false);

      if (updatedConductor != null) {
        setState(() {
          // Update the local state with the new conductor data
          // Initialize controllers with the existing data when editing
          conductor = updatedConductor;
        });
        // Delay population to avoid build-time notifyListeners() issues
        WidgetsBinding.instance.addPostFrameCallback((_) {
          viewModel.populateConductorData(updatedConductor);
        });
      }
    }
  }

  // @override
  // void dispose() {
  //   _conductorNameController.dispose();
  //   _conductorFatherNameController.dispose();
  //   _conductorMobileController.dispose();
  //   _conductorDobController.dispose();
  //   _conductorLicenseNumberController.dispose();
  //   _conductorValidTillController.dispose();
  //   _conductorEmploymentDateController.dispose();
  //   _conductorTokenController.dispose();
  //   _conductorAadhaarController.dispose();
  //   super.dispose();
  // }



  Future<void> _selectDate(BuildContext context, String field) async {
    final viewModel = Provider.of<ConductorDetailsViewModel>(context);
    DateTime initialDate = DateTime.now();
    DateTime firstDate = DateTime(1900, 1, 1);
    DateTime lastDate = DateTime.now();

    try {
      if (field == 'dob') {
        // If DOB is empty or invalid, use default initial date
        if (conductor.dob.isNotEmpty && DateTime.tryParse(conductor.dob) != null) {
          initialDate = DateTime.parse(conductor.dob);
        } else {
          initialDate = DateTime.now().subtract(Duration(days: 365 * 25)); // Default to 25 years ago
        }
        lastDate = DateTime.now().subtract(Duration(days: 365 * 18)); // Max age limit (18 years ago)
      } else if (field == 'valid_till') {
        if (conductor.validTill.isNotEmpty && DateTime.tryParse(conductor.validTill) != null) {
          initialDate = DateTime.parse(conductor.validTill);
        }
        firstDate = DateTime.now(); // Can’t pick before today
        lastDate = DateTime(2100);
      } else if (field == 'joining_dt') {
        if (conductor.employmentDate.isNotEmpty && DateTime.tryParse(conductor.employmentDate) != null) {
          initialDate = DateTime.parse(conductor.employmentDate);
        }
        firstDate = DateTime(1900);
        lastDate = DateTime.now();
      }
    } catch (e) {
      print("Error parsing date: $e");
    }

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (pickedDate != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        if (field == 'dob') {
          conductor.dob = formattedDate;
          viewModel.conductorDobController.text = formattedDate;
        } else if (field == 'valid_till') {
          conductor.validTill = formattedDate;
          viewModel.conductorValidTillController.text = formattedDate;
        } else if (field == 'joining_dt') {
          conductor.employmentDate = formattedDate;
          viewModel.conductorEmploymentDateController.text = formattedDate;
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final conductor = ModalRoute.of(context)?.settings.arguments as Conductor;
    final viewModel = Provider.of<ConductorDetailsViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Conductor Details', style: TextStyle(color: Colors.white,fontSize: SizeConfig.adaptiveFontSize(20))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<ConductorViewModel>(
        builder: (context, conductorViewModel, child) {
          return SingleChildScrollView(
          child: Padding(
            padding: SizeConfig.adaptivePadding(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCard('Conductor Status', conductor.conductorVerification, isStatus: true),
                    _buildCard('Conductor Name', conductor.conductorName, isEditable: isEditing, controller: viewModel.conductorNameController),
                    _buildCard('Conductor Father Name', conductor.fatherName, isEditable: isEditing, controller: viewModel.conductorFatherNameController),
                    // _buildImageCard('Conductor Photo', conductor.photoFile, _conductorPhoto, fieldToUpdate: 'photoFile'),
                    _buildCard('Token Number', conductor.conductorTokenNumber, isEditable: isEditing, controller: viewModel.conductorTokenController),
                    _buildCard('Mobile No', conductor.conductorMobile, isEditable: isEditing, showBadge: true, isOtpVerified: conductor.isOtpVerified, controller: viewModel.conductorMobileController),
                    _buildDateCard('Date of Birth', conductor.dob, 'dob',context: context, isEditable: isEditing, controller: viewModel.conductorDobController),
                    _buildCard('License No', conductor.conductorLicenseNo, isEditable: isEditing, controller: viewModel.conductorLicenseNumberController),
                    _buildDateCard('DL Validity', conductor.validTill, 'valid_till',context: context, isEditable: isEditing, controller: viewModel.conductorValidTillController),
                    _buildDateCard('Employment Date', conductor.employmentDate, 'joining_dt', context: context, isEditable: isEditing, controller: viewModel.conductorEmploymentDateController),
                    _buildCard('Aadhaar No', conductor.aadhaarCard, isEditable: isEditing, showBadge: true, isOtpVerified: conductor.isOtpVerified, controller: viewModel.conductorAadhaarController),
                    // _buildImageCard('Aadhaar Front Photo', conductor.aadhaarCardPhoto, _aadhaarFrontPhoto, fieldToUpdate: 'aadhaarCardPhoto'),
                    // _buildImageCard('Aadhaar Back Photo', conductor.aadhaarCardPhotoBack, _aadhaarBackPhoto, fieldToUpdate: 'aadhaarCardPhotoBack'),

                    Consumer<ConductorDetailsViewModel>(
                      builder: (context, viewModel, _) => buildImagePicker(
                        context: context,
                        label: "Aadhaar Front Photo",
                        fieldName: "aadhaarFrontPhoto",
                        imageFile: viewModel.aadhaarFrontPhoto,
                        existingImageUrl: conductor.aadhaarCardPhoto,
                        isMandatory: true,
                        isEditing: isEditing,
                      ),
                    ),

                    Consumer<ConductorDetailsViewModel>(
                      builder: (context, viewModel, _) => buildImagePicker(
                        context: context,
                        label: "Aadhaar Back Photo",
                        fieldName: "aadhaarBackPhoto",
                        imageFile: viewModel.aadhaarBackPhoto,
                        existingImageUrl: conductor.aadhaarCardPhotoBack,
                        isMandatory: true,
                        isEditing: isEditing,
                      ),
                    ),

                    Consumer<ConductorDetailsViewModel>(
                      builder: (context, viewModel, _) => buildImagePicker(
                        context: context,
                        label: "License Photo",
                        fieldName: "licencePhoto",
                        imageFile: viewModel.licencePhoto,
                        existingImageUrl: conductor.licensePhoto,
                        isMandatory: true,
                        isEditing: isEditing,
                      ),
                    ),


                    // _buildCard('Conductor Status', conductor.conductorVerification, isStatus: true),
                    // _buildCard('Conductor Name', conductor.conductorName, isEditable: isEditing),
                    // _buildCard('Conductor Father Name', conductor.fatherName, isEditable: isEditing, controller: _conductorFatherNameController),
                    // // _buildImageCard('Conductor Photo', conductor.photoFile, _conductorPhoto),
                    // _buildCard('Token Number', conductor.conductorTokenNumber, isEditable: isEditing),
                    // _buildCard('Mobile No', conductor.conductorMobile, isEditable: isEditing, showBadge: true,isOtpVerified: conductor.isOtpVerified),
                    // _buildCard('License No', conductor.conductorLicenseNo, isEditable: isEditing),
                    // // _buildImageCard('Conductor License Photo', conductor.licensePhoto, _licensePhoto),
                    // _buildDateCard('Date of Birth', conductor.dob,'dob', isEditable: isEditing),
                    // _buildDateCard('DL Validity', conductor.validTill,'validTill', isEditable: isEditing),
                    // _buildDateCard('Employment Date', conductor.employmentDate,'employmentDate', isEditable: isEditing),
                    // _buildCard('Aadhaar No', conductor.aadhaarCard, isEditable: isEditing,showBadge: true, isOtpVerified: conductor.isOtpVerified),
                    // _buildImageCard('Aadhaar Front Photo', conductor.aadhaarCardPhoto, _aadhaarFrontPhoto),
                    // _buildImageCard('Aadhaar Back Photo', conductor.aadhaarCardPhotoBack, _aadhaarBackPhoto),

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
      bottomNavigationBar:  (_buildBottomButtons(conductor).isEmpty)
          ? null // No bottom bar if no buttons
          : LayoutBuilder(
        builder: (context, constraints) {
          return BottomAppBar(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(4.0)),
              height: SizeConfig.adaptiveHeight(80.0),
              child: Align(
                alignment: Alignment.center,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _buildBottomButtons(conductor),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildBottomButtons(Conductor conductor) {
    if (isEditing) {
      return [
        ElevatedButton(
          //onPressed: () => _updateConductor(conductor),
          onPressed: () {
            debugPrint("🔄 Update Conductor button pressed");
            Provider.of<ConductorDetailsViewModel>(context, listen: false)
                .updateConductor(context, conductor);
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
              'Update Conductor', // Fixed the 'text' issue by adding a valid string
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
    } else if (conductor.conductorVerification != 'Verified' && conductor.isOtpVerified == false) {
      return [
        _buildOtpButton(conductor, 'Verify via OTP', _verifyOtp),
        SizedBox(width: SizeConfig.adaptiveWidth(10.0)),
        _buildOtpButton(conductor, 'Verify Conductor', _verifyConductor),
      ];
    } else if (conductor.conductorVerification != 'Verified' && conductor.isOtpVerified == true) {
      return [
        _buildOtpButton(conductor, 'Verify Conductor', _verifyConductor),
      ];
    } else if (conductor.conductorVerification == 'Verified' && conductor.isOtpVerified == false) {
      return [
        _buildOtpButton(conductor, 'Verify via OTP', _verifyOtp),
      ];
    } else {
      return [];
    }
  }
  Widget _buildOtpButton(Conductor conductor, String text, Function(Conductor) onPressed) {
    return ElevatedButton(
      onPressed: () => onPressed(conductor),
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
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
//     bottomNavigationBar: isEditing
//         ? BottomAppBar(
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 16.0),
//         height: 80.0,
//         child: Align(
//           alignment: Alignment.center,
//           child: ElevatedButton(
//             onPressed: () => _updateConductor(conductor),
//             style: ElevatedButton.styleFrom(
//               fixedSize: Size(300, 50),
//               backgroundColor: Color(0xFF00559D),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12.0),
//               ),
//             ),
//             child: Text(
//               'Update Conductor',
//               style: TextStyle(fontSize: 16, color: Colors.white),
//             ),
//           ),
//         ),
//       ),
//     )
//         : (conductor.conductorVerification != 'Verified' && conductor.isOtpVerified == false)
//         ? BottomAppBar(
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 16.0),
//         height: 80.0,
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             ElevatedButton(
//               onPressed: () => _verifyOtp(conductor),
//               style: ElevatedButton.styleFrom(
//                 fixedSize: Size(150, 50),
//                 backgroundColor: Color(0xFF00559D),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12.0),
//                 ),
//               ),
//               child: Text(
//                 'Verify via OTP',
//                 style: TextStyle(fontSize: 16, color: Colors.white),
//               ),
//             ),
//             SizedBox(width: 10),
//             ElevatedButton(
//               onPressed: () => _verifyConductor(conductor),
//               style: ElevatedButton.styleFrom(
//                 fixedSize: Size(150, 50),
//                 backgroundColor: Color(0xFF00559D),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12.0),
//                 ),
//               ),
//               child: Text(
//                 'Verify Conductor',
//                 style: TextStyle(fontSize: 16, color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//       ),
//     )
//         : (conductor.conductorVerification != 'Verified' && conductor.isOtpVerified == true)
//         ? BottomAppBar(
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 16.0),
//         height: 80.0,
//         child: Align(
//           alignment: Alignment.center,
//           child: ElevatedButton(
//             onPressed: () => _verifyConductor(conductor),
//             style: ElevatedButton.styleFrom(
//               fixedSize: Size(300, 50),
//               backgroundColor: Color(0xFF00559D),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12.0),
//               ),
//             ),
//             child: Text(
//               'Verify Conductor',
//               style: TextStyle(fontSize: 16, color: Colors.white),
//             ),
//           ),
//         ),
//       ),
//     )
//         : (conductor.conductorVerification == 'Verified' && conductor.isOtpVerified == false)
//         ? BottomAppBar(
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 16.0),
//         height: 80.0,
//         child: Align(
//           alignment: Alignment.center,
//           child: ElevatedButton(
//             onPressed: () => _verifyOtp(conductor),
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
//     //     : null,
//   );
// }

  // New helper method for building date picker card
  // Widget _buildDateCard(String label, String dateValue, String field, {bool isEditable = false, TextEditingController? controller,}) {
  //   return Card(
  //     margin: EdgeInsets.symmetric(vertical: 8.0),
  //     child: ListTile(
  //       title: Text(label),
  //       subtitle: Text(dateValue.isNotEmpty ? DateFormat('dd-MM-yyyy').format(DateTime.parse(dateValue)) : 'Not set'),
  //       trailing: isEditable
  //           ? IconButton(
  //         icon: Icon(Icons.calendar_today),
  //         onPressed: () => _selectDate(context, field),
  //       )
  //
  //           : null,
  //     ),
  //   );
  // }

  // Widget _buildCard(String title, String? value, {bool isEditable = false, bool isStatus = false}) {
  //   return CardWidget(
  //     title: title,
  //     value: value,
  //     isEditable: isEditable,
  //     isStatus: isStatus,
  //   );
  // }


  Widget _buildDateCard(
      String label,
      String dateValue,
      String field, {
        required BuildContext context, // Pass context explicitly
        bool isEditable = false,
        TextEditingController? controller,
      }) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8.0)),
      child: ListTile(
        title: Text(label),
        subtitle: Text(
          (dateValue.isNotEmpty && DateTime.tryParse(dateValue) != null)
              ? DateFormat('dd-MM-yyyy').format(DateTime.parse(dateValue))
              : 'Not set',
        ),
        trailing: isEditable
            ? IconButton(
          icon: Icon(Icons.calendar_today),
          onPressed: () => _selectDate(context, field), // Always open date picker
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
        bool isOtpVerified = false,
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
                isOtpVerified ? Icons.verified : Icons.cancel,
                color: isOtpVerified ? Colors.green : Colors.red,
                size: SizeConfig.adaptiveSize(18.0),
                // value == 'Yes' ? Icons.verified : Icons.cancel,
                // color: value == 'Yes' ? Colors.green : Colors.red,
              ),
            ],
          ],
        ),
        SizedBox(height:  SizeConfig.adaptiveHeight(8.0)),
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
                    SizedBox(width: SizeConfig.adaptiveWidth(8.0)),
                    Icon(
                      value == 'Verified' ? Icons.verified : Icons.cancel,
                      color: value == 'Verified' ? Colors.green : Colors.red,
                      size: SizeConfig.adaptiveSize(20.0),
                    ),
                  ],
                )
                    : Flexible(
                  child: isEditable
                      ? TextFormField(
                    controller: controller,
                    // initialValue: value,
                    decoration: InputDecoration(
                      hintText: 'Enter $title',
                      border: InputBorder.none,
                    ),
                    validator: (input) =>
                    (input?.isEmpty ?? true) ? '$title cannot be empty' : null,
                  )
                      : Text(
                    value ?? 'N/A',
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

  // Widget _buildImageCard(String title, String? imagePath, XFile? photo) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text('$title', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
  //       SizedBox(height: 8),
  //       Card(
  //         elevation: 3,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(12.0),
  //         ),
  //         margin: const EdgeInsets.symmetric(vertical: 8.0),
  //         child: Padding(
  //           padding: const EdgeInsets.all(16.0),
  //           child: Container(
  //             width: double.infinity,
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
  //                     height: 100,
  //                     width: 100,
  //                     fit: BoxFit.cover,
  //                   ),
  //                 )
  //                     : Container(
  //                   height: 100,
  //                   width: 100,
  //                   color: Colors.grey[300],
  //                   child: photo != null
  //                       ? Image.file(File(photo.path), fit: BoxFit.cover)
  //                       : null,
  //                 ),
  //                 SizedBox(height: 10),
  //                 ElevatedButton(
  //                   onPressed: isEditing ? _requestPermissionsAndPickImage : () {
  //                     if (!isEditing && imagePath != null && imagePath.isNotEmpty) {
  //                       // Navigate to view image screen when not in edit mode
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
  //       SizedBox(height: 16),
  //     ],
  //   );
  // }

  // Widget _buildImageCard(String title, String? imagePath, XFile? photo, {String? fieldToUpdate}) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text('$title', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
  // // void _requestPermissionsAndPickImage() async {
  // //   // Request camera and storage permissions
  // //   final cameraPermission = await Permission.camera.request();
  // //   final galleryPermission = await Permission.photos.request();
  // //
  // //   if (cameraPermission.isGranted && galleryPermission.isGranted) {
  // //     print("Permissions granted.");
  // //     final ImageSource source = await _showImageSourceDialog();
  // //
  // //     final XFile? pickedFile = await _picker.pickImage(source: source);
  // //     if (pickedFile != null) {
  // //       setState(() {
  // //         _conductorPhoto = pickedFile; // Update with the selected image
  // //       });
  // //     }
  // //   } else {
  // //     // Show error if permissions are not granted
  // //     ScaffoldMessenger.of(context).showSnackBar(
  // //       SnackBar(content: Text('Please grant camera and gallery permissions')),
  // //     );
  // //   }
  // // }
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
  //         if (fieldToUpdate == 'aadhaarCardPhotoBack') {
  //           _aadhaarBackPhoto = pickedFile;
  //         }
  //         else if(fieldToUpdate == 'aadhaarCardPhoto'){
  //           _aadhaarFrontPhoto = pickedFile;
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
  //
  // void _updateConductor(Conductor conductor) async {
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
  //       'name': _conductorNameController.text,
  //       'father_name': _conductorFatherNameController.text,  // Assuming you have a 'fatherName' field for conductor
  //       'mobile_no': _conductorMobileController.text,
  //       'dob': _conductorDobController.text,
  //       'conductor_licence_no': _conductorLicenseNumberController.text,
  //       'valid_till': _conductorValidTillController.text,
  //       'joining_dt': _conductorEmploymentDateController.text,
  //       'token_no': _conductorTokenController.text, // Assuming similar field
  //        'adhar_card': _conductorAadhaarController.text,
  //       'aadhaar_file_front': _aadhaarFrontPhoto?.path,  // Example: updating image fields
  //       'aadhaar_file_back': _aadhaarBackPhoto?.path,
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
  //           ScaffoldMessenger.of(context).showSnackBar(
  //             SnackBar(content: Text('Conductor updated successfully')),
  //           );
  //           final conductorViewModel = Provider.of<ConductorViewModel>(context, listen: false);
  //           await conductorViewModel.performRefresh();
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
                          Provider.of<ConductorDetailsViewModel>(context, listen: false)
                              .selectImage(context, fieldName, true);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo, color: Color(0xFF00559D)),
                        title: const Text('Select from Gallery'),
                        onTap: () {
                          Navigator.pop(bottomSheetContext);
                          Provider.of<ConductorDetailsViewModel>(context, listen: false)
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

  void _verifyOtp(Conductor conductor) {
    // Your OTP verification logic here
    List<String> requiredFields = [
      conductor.aadhaarCard ?? '',
      conductor.conductorMobile ?? '',
      conductor.conductorLicenseNo ?? '',
      conductor.conductorTokenNumber ?? '',
      conductor.conductorName ?? '',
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
      Navigator.pushNamed(context, '/new-conductor-verification',
          arguments: {
            'id': conductor.conductorId,
            'mobile_no' : conductor.conductorMobile,
            'aadhaar_no': conductor.aadhaarCard,
          });
    }

  }

// Method to handle Driver verification
  void _verifyConductor(Conductor conductor) {

    // Your OTP verification logic here
    List<String> requiredFields = [
      conductor.aadhaarCard ?? '',
      conductor.conductorMobile ?? '',
      conductor.conductorLicenseNo ?? '',
      conductor.conductorTokenNumber ?? '',
      conductor.conductorName ?? '',
    ];

    // Check if any field is empty
    bool hasPendingDetails = requiredFields.any((field) => field.isEmpty);

    if (conductor.conductorVerification != 'Verified' && conductor.isOtpVerified == false) {
      // Show a dialog asking the user to verify via OTP first
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Verify via OTP'),
          content: Text(
            'You must verify via OTP before verifying the Conductor. Please complete OTP verification first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Close dialog
              child: Text('OK'),
            ),
          ],
        ),
      );
    } else if (conductor.conductorVerification != 'Verified' && conductor.isOtpVerified == true){

      String verificationMessage = 'Are you sure! you want to Verify the conductor?';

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
                'type': 'conductor',
                'id': conductor.conductorId,
                'update': 'conductor_verification',
                'token': token,
              },
              onSuccess: (data) => data,
            );
            print(verificationResponse);

            if (verificationResponse['status'] == 'success') {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Conductor Verified successfully!')),
              );

              // Refresh Conductor data after verification
              final conductorViewmodel = Provider.of<ConductorViewModel>(context, listen: false);
              await conductorViewmodel.performRefresh();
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
      print('Conductor verification initiated');
    }
  }
}



// class ImageViewer extends StatelessWidget {
//   final String imagePath;
//
//   const ImageViewer({required this.imagePath});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Image Viewer'),
//       ),
//       body: Center(
//         child: InteractiveViewer(
//           child: Image.network(imagePath),
//         ),
//       ),
//     );
//   }
// }
