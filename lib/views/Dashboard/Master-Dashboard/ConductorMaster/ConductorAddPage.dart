import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:provider/provider.dart';
import '../../../../Utils/size_config.dart';
import '../../../../view_models/Masters-ViewModel/ConductorMaster/ConductorAddViewModel.dart';
import '../../../../widgets/buildDropdownField.dart';

class ConductorAddPage extends StatelessWidget {

  // String? selectedOption = 'Temporary';
  // final ValueNotifier<String?> selectedOptionNotifier = ValueNotifier<String?>(null);


  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final conductorAddViewModel = Provider.of<ConductorAddViewModel>(context);

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      // conductorAddViewModel.conductorId = args['id'];
      conductorAddViewModel.conductorMobileController.text = args['mobileNumber']?.toString() ?? '';
      conductorAddViewModel.adharCardController.text = args['aadhaarNumber']?.toString() ?? '';
    }

    // print('onductor ID in AddConductor Screen: ${conductorAddViewModel.conductorId}');

    Widget buildInputField({
      required String label,
      required TextEditingController controller,
      TextInputType inputType = TextInputType.text,
      bool isMandatory = false,
      bool isOTPVerified = false,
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
                        style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.red),
                      ),
                  ],
                ),
              ),
              if (isOTPVerified)
                Padding(
                  padding: EdgeInsets.only(left: SizeConfig.adaptiveWidth(8.0)),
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
                    vertical: SizeConfig.adaptiveHeight(15)),                border: InputBorder.none,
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
    //       Row(
    //         children: [
    //           Text.rich(
    //             TextSpan(
    //               children: [
    //                 TextSpan(
    //                   text: label,
    //                   style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.black),
    //                 ),
    //                 if (isMandatory)
    //                   TextSpan(
    //                     text: ' *', // Red asterisk for mandatory fields
    //                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.red),
    //                   ),
    //               ],
    //             ),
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
    //                       conductorAddViewModel.selectImage(context, fieldName, true);
    //                     },
    //                   ),
    //                   ListTile(
    //                     leading: Icon(Icons.photo, color: Color(0xFF00559D)),
    //                     title: Text('Select from Gallery'),
    //                     onTap: () {
    //                       Navigator.pop(context);
    //                       conductorAddViewModel.selectImage(context, fieldName, false);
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
    // }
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
                          Provider.of<ConductorAddViewModel>(context, listen: false)
                              .selectImage(context, fieldName, true);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo, color: Color(0xFF00559D)),
                        title: const Text('Select from Gallery'),
                        onTap: () {
                          Navigator.pop(bottomSheetContext);
                          Provider.of<ConductorAddViewModel>(context, listen: false)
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
        title: Text("Add Conductor", style: TextStyle(color: Colors.white)),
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
              label: "Token No",
              controller: conductorAddViewModel.conductorTokenNumberController,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Conductor Name",
              controller: conductorAddViewModel.conductorNameController,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Father Name",
              controller: conductorAddViewModel.fatherNameController,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Mobile Number",
              controller: conductorAddViewModel.conductorMobileController,
              inputType: TextInputType.phone,
              isMandatory: true,
              isOTPVerified: args?['mobileNumber'] != null,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Aadhaar Card",
              controller: conductorAddViewModel.adharCardController,
              inputType: TextInputType.number,
              isMandatory: true,
              isOTPVerified: args?['aadhaarNumber'] != null,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildInputField(
              label: "Conductor License No.",
              controller: conductorAddViewModel.conductorLicenseNoController,
              isMandatory: true,
            ),

            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildDateField(
              label: "Date of Birth",
              controller: conductorAddViewModel.dobController,
              firstDate: DateTime.now(),
              restrictPastDates: true,
              isMandatory: true,
            ),

            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildDateField(
              label: "Valid Till",
              controller: conductorAddViewModel.validTillController,
              firstDate: DateTime.now(),
              restrictPastDates: true,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildDateField(
              label: "Employment Date",
              controller: conductorAddViewModel.employmentDateController,
              // Don't allow future dates for Employment Date
              lastDate: DateTime.now(),
              restrictFutureDates: true,
              isMandatory: true,
            ),

            // SizedBox(height: 20),
            // buildDropdownField(
            //   label: "Employment Type",
            //   selectedOption: selectedOption, // Store the selected option
            //   onChanged: (String? newValue) {
            //     setState(() {
            //       selectedOption = newValue;
            //     });
            //   },
            //   options: ['Temporary', 'Permanent'], // Options for the dropdown
            // ),

            // SizedBox(height: 20),
            // ValueListenableBuilder<String?>(
            //   valueListenable: selectedOptionNotifier,
            //   builder: (context, selectedOption, _) {
            //     return buildDropdownField(
            //       label: "Employment Type",
            //       selectedOption: selectedOption, // Use the selected option from ValueNotifier
            //       onChanged: (String? newValue) {
            //         selectedOptionNotifier.value = newValue; // Update the selected option
            //       },
            //       options: ['Temporary', 'Permanent'], // Options for the dropdown
            //     );
            //   },
            // ),

            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            // Adding the mandatory '*' symbol next to the title
            Row(
              children: [
                Text(
                  "Select Working Type",
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(16.0),
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  " *",
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: SizeConfig.adaptiveFontSize(16.0),
                      fontWeight: FontWeight.bold
                  ),
                ),
              ],
            ),

            SizedBox(height: SizeConfig.adaptiveHeight(8.0)), // Spacing between title and card

            // Card(
            //   elevation: 3, // Shadow effect
            //   shape: RoundedRectangleBorder(
            //     borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
            //   ),
            //   child: Padding(
            //     padding: SizeConfig.adaptivePadding(12.0),
            //     child: ValueListenableBuilder<String?>(
            //       valueListenable: selectedOptionNotifier,
            //       builder: (context, selectedOption, _) {
            //         return DropdownButtonFormField<String>(
            //           value: selectedOption,
            //           decoration: InputDecoration(
            //             border: InputBorder.none, // Removed border
            //             contentPadding: EdgeInsets.symmetric( horizontal: SizeConfig.adaptiveWidth(12),
            //                 vertical: SizeConfig.adaptiveHeight(10)),
            //           ),
            //           onChanged: (String? newValue) {
            //             selectedOptionNotifier.value = newValue;
            //           },
            //           items: ['Temporary', 'Permanent']
            //               .map((String option) => DropdownMenuItem<String>(
            //             value: option,
            //             child: Text(option),
            //           ))
            //               .toList(),
            //         );
            //       },
            //     ),
            //   ),
            // ),

          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10.0)),
            ),
            child: Padding(
              padding: SizeConfig.adaptivePadding(12.0),
              child: ValueListenableBuilder<String?>(
                valueListenable: conductorAddViewModel.selectedOptionNotifier,
                builder: (context, selectedOption, _) {
                  return DropdownButtonFormField<String>(
                    value: selectedOption,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.adaptiveWidth(12),
                        vertical: SizeConfig.adaptiveHeight(10),
                      ),
                    ),
                    onChanged: conductorAddViewModel.setSelectedOption,
                    items: const ['Temporary', 'Permanent']
                        .map(
                          (option) => DropdownMenuItem<String>(
                        value: option,
                        child: Text(option),
                      ),
                    )
                        .toList(),
                  );
                },
              ),
            ),
          ),

          SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildImagePicker(
              context: context,
              label: "Aadhaar Card Photo",
              fieldName: "adharCardPhoto",
              imageFile: conductorAddViewModel.adharCardPhoto,
              isMandatory: true,

            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildImagePicker(
              context: context,
              label: "Aadhaar Card Photo Back",
              fieldName: "adharCardPhotoBack",
              imageFile: conductorAddViewModel.adharCardPhotoBack,
              isMandatory: true,
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
            buildImagePicker(
              context: context,
              label: "Profile Pic",
              fieldName: "photoFile",
              imageFile: conductorAddViewModel.photoFile,
              isMandatory: false,

            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Builder(
          builder: (context) => Padding(
            padding: SizeConfig.adaptivePadding(4.0),
            child: GestureDetector(
              onTap: () {
                Future.microtask(() {
                  conductorAddViewModel.saveConductorData(context);
                });
              },
              child: Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  color: Color(0xFF00559D),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.adaptiveWidth(12.0),
                  vertical: SizeConfig.adaptiveHeight(8.0),
                ),
                child: Text(
                  "Save Conductor",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: SizeConfig.adaptiveFontSize(16.0),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),


    );
  }
}
