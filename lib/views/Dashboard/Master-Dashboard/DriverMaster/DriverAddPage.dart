import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import '../../../../services/GlobalImageEditor.dart';
import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverAddViewModel.dart';
import '../../../../view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';

class DriverAddPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    final driverAddViewModel = Provider.of<DriverAddViewModel>(context);

    // Fetch arguments passed to this page
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {

      // driverAddViewModel.driverId = args['id'];
      driverAddViewModel.driverMobileController.text = args['mobileNumber']?.toString() ?? '';
      driverAddViewModel.adharCardController.text = args['aadhaarNumber']?.toString() ?? '';

    }

    // print('Driver ID in AddDriver Screen: ${driverAddViewModel.driverId}');

    Widget buildInputField({
      required String label,
      required TextEditingController controller,
      TextInputType inputType = TextInputType.text,
      bool isMandatory = false,
      bool isOTPVerified = false, // Add this flag for verified badge
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: label,
                      style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.black),
                    ),
                    if (isMandatory)
                      TextSpan(
                        text: ' *',
                        style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.red), // Red color for asterisk
                      ),
                  ],
                ),
              ),
              if (isOTPVerified)
                Padding(
                  padding: SizeConfig.adaptivePadding(8.0),
                  child: Icon(
                    Icons.verified,
                    color: Colors.green,
                    size: SizeConfig.adaptiveIconSize(18.0),
                  ),
                ),
            ],
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0))),
            child: TextField(
              controller: controller,
              keyboardType: inputType,
              readOnly: label == "Mobile Number" || label == "Aadhaar Card",
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric( horizontal: SizeConfig.adaptiveWidth(20),
                  vertical: SizeConfig.adaptiveHeight(15)),
                border: InputBorder.none,
                hintText: 'Enter $label',
              ),
            ),
          ),
        ],
      );
    }

    Widget buildDateField({
      required String label,
      required TextEditingController controller,
      bool isMandatory = false,
      DateTime? firstDate,
      DateTime? lastDate,
      bool restrictFutureDates = false,
      bool restrictPastDates = false,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.black),
                ),
                if (isMandatory)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.red), // Red color for asterisk
                  ),
              ],
            ),
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0))),
            child: TextField(
              controller: controller,
              readOnly: true,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.adaptiveWidth(20),
                  vertical: SizeConfig.adaptiveHeight(15)),
                border: InputBorder.none,
                hintText: 'Select $label',
              ),
              onTap: () async {
                DateTime now = DateTime.now();
                DateTime? selectedDate;
                if (label == "Date of Birth") {
                  selectedDate = await showDatePicker(
                    context: context,
                    initialDate: now.subtract(Duration(days: 18 * 365)),
                    firstDate: DateTime(1900),
                    lastDate: now.subtract(Duration(days: 18 * 365)), // Only 18 years ago or earlier
                  );
                } else {
                  // For other date fields like 'Valid Till' and 'Employment Date'
                  selectedDate = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: firstDate ?? DateTime(1900),
                    lastDate: lastDate ?? DateTime(2100),
                  );
                }
                if (selectedDate != null) {
                  controller.text = "${selectedDate.toLocal()}".split(' ')[0];
                }
              },
            ),
          ),
        ],
      );
    }

    // Widget buildImagePicker({
    //   required String label,
    //   required String fieldName,
    //   required XFile? imageFile,
    //   bool isMandatory = false,
    // }) {
    //   return Column(
    //     crossAxisAlignment: CrossAxisAlignment.start,
    //     children: [
    //         Row(
    //           children: [
    //             Text.rich(
    //              TextSpan(
    //                children: [
    //                 TextSpan(
    //                   text: label,
    //                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.black),
    //                 ),
    //                 if (isMandatory)
    //                   TextSpan(
    //                     text: ' *', // Red asterisk for mandatory fields
    //                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.red),
    //                   ),
    //                 ],
    //              ),
    //           ),
    //         ],
    //       ),
    //       SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
    //       GestureDetector(
    //         onTap: () async {
    //           showModalBottomSheet(
    //             context: context,
    //             builder: (BuildContext context) {
    //               return Wrap(
    //                 children: [
    //                   ListTile(
    //                     leading: Icon(Icons.camera_alt, color: Color(0xFF00559D)),
    //                     title: Text('Capture from Camera'),
    //                     onTap: () {
    //                       Navigator.pop(context);
    //                       driverAddViewModel.selectImage(context, fieldName, true);
    //                     },
    //                   ),
    //                   ListTile(
    //                     leading: Icon(Icons.photo, color: Color(0xFF00559D)),
    //                     title: Text('Select from Gallery'),
    //                     onTap: () {
    //                       Navigator.pop(context);
    //                       driverAddViewModel.selectImage(context, fieldName, false);
    //                     },
    //                   ),
    //                 ],
    //               );
    //             },
    //           );
    //         },
    //         child: Card(
    //           elevation: 3,
    //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0))),
    //           child: Container(
    //             height: SizeConfig.adaptiveHeight(150.0),
    //             alignment: Alignment.center,
    //             child: (imageFile != null && File(imageFile.path).existsSync())
    //                 ? Image.file(
    //               File(imageFile.path),
    //               fit: BoxFit.cover,
    //             )
    //                 : Text("Tap to select image"),
    //           ),
    //         ),
    //         // onTap: () async {
    //         //   showModalBottomSheet(
    //         //     context: context,
    //         //     isScrollControlled: true,
    //         //     shape: RoundedRectangleBorder(
    //         //       borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
    //         //     ),
    //         //     builder: (BuildContext context) {
    //         //       return Wrap(
    //         //         children: [
    //         //           ListTile(
    //         //             leading: Icon(Icons.camera_alt, color: Color(0xFF00559D)),
    //         //             title: Text('Capture from Camera'),
    //         //             onTap: () async {
    //         //               Navigator.pop(context); // Close modal before action
    //         //
    //         //               try {
    //         //                 File? editedImage = await GlobalImageEditor.pickAndEditImage(context, fromCamera: true);
    //         //
    //         //                 if (editedImage != null && editedImage.existsSync()) {
    //         //                   driverAddViewModel.updateImage(fieldName, XFile(editedImage.path));
    //         //                   debugPrint('✅ Image captured and updated: ${editedImage.path}');
    //         //                 } else {
    //         //                   debugPrint('❌ Image capture failed or canceled.');
    //         //                 }
    //         //               } catch (e) {
    //         //                 debugPrint('❌ Error capturing image: $e');
    //         //               }
    //         //             },
    //         //           ),
    //         //           ListTile(
    //         //             leading: Icon(Icons.photo, color: Color(0xFF00559D)),
    //         //             title: Text('Select from Gallery'),
    //         //             onTap: () async {
    //         //               Navigator.pop(context); // Close modal before action
    //         //
    //         //               try {
    //         //                 File? editedImage = await GlobalImageEditor.pickAndEditImage(context, fromCamera: false);
    //         //
    //         //                 if (editedImage != null && editedImage.existsSync()) {
    //         //                   driverAddViewModel.updateImage(fieldName, XFile(editedImage.path));
    //         //                   debugPrint('✅ Image selected and updated: ${editedImage.path}');
    //         //                 } else {
    //         //                   debugPrint('❌ Image selection failed or canceled.');
    //         //                 }
    //         //               } catch (e) {
    //         //                 debugPrint('❌ Error selecting image: $e');
    //         //               }
    //         //             },
    //         //           ),
    //         //         ],
    //         //       );
    //         //     },
    //         //   );
    //         // },
    //         //
    //         // child: Card(
    //         //   elevation: 3,
    //         //   shape: RoundedRectangleBorder(
    //         //     borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
    //         //   ),
    //         //   child: Container(
    //         //     height: SizeConfig.adaptiveHeight(150.0),
    //         //     width: double.infinity,
    //         //     decoration: BoxDecoration(
    //         //       borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
    //         //       border: Border.all(color: Colors.grey.shade300),
    //         //     ),
    //         //     alignment: Alignment.center,
    //         //     child: (imageFile != null && File(imageFile.path).existsSync())
    //         //         ? ClipRRect(
    //         //       borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
    //         //       child: Image.file(
    //         //         File(imageFile.path),
    //         //         width: double.infinity,
    //         //         height: SizeConfig.adaptiveHeight(150.0),
    //         //         fit: BoxFit.cover,
    //         //       ),
    //         //     )
    //         //         : Column(
    //         //       mainAxisAlignment: MainAxisAlignment.center,
    //         //       children: [
    //         //         Icon(Icons.image, size: 40, color: Colors.grey),
    //         //         SizedBox(height: 8),
    //         //         Text("Tap to select image", style: TextStyle(color: Colors.grey)),
    //         //       ],
    //         //     ),
    //         //   ),
    //         // ),
    //
    //           // onTap: () async {
    //           //   // Ensure context is still valid
    //           //   if (context.mounted) {
    //           //     showModalBottomSheet(
    //           //       context: context,
    //           //       builder: (BuildContext context) {
    //           //         return Consumer<DriverAddViewModel>(
    //           //           builder: (context, driverAddViewModel, child) {
    //           //             return Wrap(
    //           //               children: [
    //           //                 ListTile(
    //           //                   leading: Icon(Icons.camera_alt, color: Color(0xFF00559D)),
    //           //                   title: Text('Capture from Camera'),
    //           //                   onTap: () {
    //           //                     Navigator.pop(context);
    //           //                     driverAddViewModel.selectImage(context, fieldName, true); // Method call
    //           //                   },
    //           //                 ),
    //           //                 ListTile(
    //           //                   leading: Icon(Icons.photo, color: Color(0xFF00559D)),
    //           //                   title: Text('Select from Gallery'),
    //           //                   onTap: () {
    //           //                     Navigator.pop(context);
    //           //                     driverAddViewModel.selectImage(context, fieldName, false); // Method call
    //           //                   },
    //           //                 ),
    //           //               ],
    //           //             );
    //           //           },
    //           //         );
    //           //       },
    //           //     );
    //           //   } else {
    //           //     debugPrint("❌ Context is no longer mounted, cannot show modal.");
    //           //   }
    //           // },
    //           // child: Consumer<DriverAddViewModel>(  // Ensure Consumer is wrapping your widget
    //           //   builder: (context, driverAddViewModel, child) {
    //           //     String? imagePath;
    //           //     switch (fieldName) {
    //           //       case 'photoFile':
    //           //         imagePath = driverAddViewModel.photoFile;
    //           //         break;
    //           //       case 'adharCardPhoto':
    //           //         imagePath = driverAddViewModel.adharCardPhoto;
    //           //         break;
    //           //       case 'adharCardPhotoBack':
    //           //         imagePath = driverAddViewModel.adharCardPhotoBack;
    //           //         break;
    //           //       case 'licencePhoto':
    //           //         imagePath = driverAddViewModel.licencePhoto;
    //           //         break;
    //           //     }
    //           //
    //           //     return Card(
    //           //       elevation: 3,
    //           //       shape: RoundedRectangleBorder(
    //           //         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
    //           //       ),
    //           //       child: Container(
    //           //         height: SizeConfig.adaptiveHeight(150.0),
    //           //         alignment: Alignment.center,
    //           //         child: (imagePath != null && File(imagePath).existsSync())
    //           //             ? Image.file(
    //           //           File(imagePath),
    //           //           fit: BoxFit.cover,
    //           //         )
    //           //             : Text("Tap to select image"),
    //           //       ),
    //           //     );
    //           //   },
    //           // )
    //
    //
    //
    //       ),
    //       // Show a mandatory indicator if the field is required and no image is selected
    //       if (isMandatory && (imageFile == null || !File(imageFile.path).existsSync()))
    //         Padding(
    //           padding: EdgeInsets.only(top: SizeConfig.adaptiveHeight(8.0)),
    //           child: Text(
    //             "This field is mandatory",
    //             style: TextStyle(color: Colors.red, fontSize: SizeConfig.adaptiveFontSize(14.0)),
    //           ),
    //         ),
    //     ],
    //   );
    Widget buildImagePicker({
      required BuildContext context,
      required String label,
      required String fieldName,
      required XFile? imageFile,
      bool isMandatory = false,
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
                          Provider.of<DriverAddViewModel>(context, listen: false)
                              .selectImage(context, fieldName, true);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo, color: Color(0xFF00559D)),
                        title: const Text('Select from Gallery'),
                        onTap: () {
                          Navigator.pop(bottomSheetContext);
                          Provider.of<DriverAddViewModel>(context, listen: false)
                              .selectImage(context, fieldName, false);
                        },
                      ),
                    ],
                  );
                },
              );
            },
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Container(
                height: 150.0,
                alignment: Alignment.center,
                child: (imageFile != null && File(imageFile.path).existsSync())
                    ? Image.file(File(imageFile.path), fit: BoxFit.cover)
                    : const Text("Tap to select image"),
              ),
            ),
          ),
          if (isMandatory && (imageFile == null || !File(imageFile.path).existsSync()))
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


    return Scaffold(
      appBar: AppBar(
        title: Text("Add Driver", style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(SizeConfig.adaptiveHeight(25.0)),
        child: ListView(
          children: [
            buildInputField(
              label: "Driver Name",
              controller: driverAddViewModel.driverNameController,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Father Name",
              controller: driverAddViewModel.fatherNameController,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Mobile Number",
              controller: driverAddViewModel.driverMobileController,
              inputType: TextInputType.phone,
              isMandatory: true,
              isOTPVerified: args?['mobileNumber'] != null,

            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Aadhaar Card",
              controller: driverAddViewModel.adharCardController,
              inputType: TextInputType.number,
              isMandatory: true,
              isOTPVerified: args?['aadhaarNumber'] != null,

            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildDateField(
              label: "Date of Birth",
              controller: driverAddViewModel.dobController,
              // Set the first date to be 18 years ago
              firstDate: DateTime(1900),
              lastDate: DateTime.now().subtract(Duration(days: 18 * 365)),
                isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Driver License No.",
              controller: driverAddViewModel.licenceNoController,
                isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildDateField(
              label: "Valid Till",
              controller: driverAddViewModel.validTillController,
              firstDate: DateTime.now(),
              restrictPastDates: true,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildDateField(
              label: "Employment Date",
              controller: driverAddViewModel.employmentDateController,
              // Don't allow future dates for Employment Date
              lastDate: DateTime.now(),
              restrictFutureDates: true,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Driver Depot Code",
              controller: driverAddViewModel.driverDepotCodeController,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildImagePicker(
              context: context,
              label: "Photo File",
              fieldName: "photoFile",
              // Convert String? file path to XFile?
              imageFile: driverAddViewModel.photoFile,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildImagePicker(
              context: context,
              label: "Aadhaar Card Photo",
              fieldName: "adharCardPhoto",
              imageFile: driverAddViewModel.adharCardPhoto ,
              isMandatory: true,

            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildImagePicker(
              context: context,
              label: "Aadhaar Card Photo Back",
              fieldName: "adharCardPhotoBack",
              imageFile: driverAddViewModel.adharCardPhotoBack ,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildImagePicker(
              context: context,
              label: "License Photo",
              fieldName: "licencePhoto",
              imageFile: driverAddViewModel.licencePhoto,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: SizeConfig.adaptivePadding(4.0),
          child: ElevatedButton(
            onPressed: () {
              driverAddViewModel.saveDriverData(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF00559D),
              minimumSize: Size(double.infinity, SizeConfig.adaptiveHeight(10)), // Adaptive button height
              padding: EdgeInsets.symmetric(
                horizontal: SizeConfig.adaptiveWidth(12),
                vertical: SizeConfig.adaptiveHeight(8),
              ), // Adaptive padding
            ),
            child: Text(
              "Save Driver",
              style: TextStyle(color: Colors.white,fontSize: SizeConfig.adaptiveFontSize(16.0)),
            ),
          ),
        ),
      ),
    );
  }
}
