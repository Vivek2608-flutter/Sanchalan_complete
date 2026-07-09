import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../Utils/size_config.dart';
import '../../models/SignUp_Model/depotModel.dart';
// import '../../view_models/Authentication/signup_viewmodel.dart';
import '../../view_models/Authentication/signup_viewmodel_new.dart';
import 'package:path/path.dart' as path;

class SignUpView extends StatefulWidget {
  @override
  _SignUpViewState createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final TextEditingController userCodeController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController fatherNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController aadharController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ================= ID PROOF SECTION =================
  String? selectedIdProofType;

  final List<String> idProofList = [
    'PAN',
    'Driving Licence No',
    'Aadhaar Number',
  ];

  final TextEditingController idProofController = TextEditingController();

  // ================= ID VALIDATION =================
  String? validateIdProof(String type, String value) {
    value = value.trim();

    if (value.isEmpty) {
      return 'Please enter $type';
    }

    switch (type) {
      case 'PAN':
        final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
        if (!panRegex.hasMatch(value)) {
          return 'Invalid PAN format (e.g., ABCDE1234F)';
        }
        break;

      case 'Aadhaar Number':
        final aadhaarRegex = RegExp(r'^[0-9]{12}$');
        if (!aadhaarRegex.hasMatch(value)) {
          return 'Aadhaar must be 12 digits';
        }
        break;

      case 'Driving Licence No':
        final licenceRegex = RegExp(r'^[A-Za-z0-9]{6,20}$');
        if (!licenceRegex.hasMatch(value)) {
          return 'Invalid Licence Number';
        }
        break;
    }

    return null;
  }

// ====================================================

  bool isPasswordVisible = false;
  bool isMobileVerified = false;


  bool isEmailVerified  = false;


  Agency? selectedAgency;
  Depot? selectedDepot;
  String? selectedCompany;
  String? selectedType;
  String? selectedGender;

  String? selectedStatus;

  XFile? pickedImage;


  // final List<String> TypeList = ['User', 'Admin', 'Power Admin'];
  final List<String> TypeList = ['User'];

  void showSnackBar(BuildContext context, String message,
      {bool isError = true}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }


  // @override
  // void initState() {
  //   super.initState();
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) async {
  //     final viewModel = Provider.of<SignUpViewModel>(context, listen: false);
  //     viewModel.fetchDepots(context);
  //
  //     if (viewModel.agencies.isNotEmpty && selectedAgency == null) {
  //       setState(() {
  //         selectedAgency = viewModel.agencies.first;
  //       });
  //     }
  //
  //     if (TypeList.isNotEmpty) {
  //       setState(() {
  //         selectedType = TypeList.first;
  //       });
  //     }
  //   });
  // }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {

      final viewModel =
      Provider.of<SignUpViewModel>(context, listen: false);

      await viewModel.fetchDepots(context);

      /// Auto select first agency AFTER API loads
      if (viewModel.agencies.isNotEmpty) {
        setState(() {
          selectedAgency = viewModel.agencies.first;
        });
      }

      if (TypeList.isNotEmpty) {
        selectedType = TypeList.first;
      }

    });
  }

  void showOtpBottomSheet(
      BuildContext context,
      SignUpViewModel viewModel, {
        bool isReverify = false,
      }) {
    final otpController = TextEditingController();
    final ValueNotifier<int> countdown = ValueNotifier(30);
    Timer? timer;

    void startTimer() {
      countdown.value = 30;
      timer?.cancel();
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (countdown.value == 0) {
          t.cancel();
        } else {
          countdown.value--;
        }
      });
    }

    if (!isReverify) {
      startTimer();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        SizeConfig.init(context);

        return PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              timer?.cancel();
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(SizeConfig.adaptiveRadius(28)),
              ),
            ),
            padding: EdgeInsets.only(
              left: SizeConfig.adaptiveWidth(24),
              right: SizeConfig.adaptiveWidth(24),
              top: SizeConfig.adaptiveHeight(20),
              bottom: MediaQuery.of(context).viewInsets.bottom +
                  SizeConfig.adaptiveHeight(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Drag Handle
                Container(
                  width: SizeConfig.adaptiveWidth(50),
                  height: SizeConfig.adaptiveHeight(5),
                  margin: EdgeInsets.only(
                      bottom: SizeConfig.adaptiveHeight(20)),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                /// Title
                Text(
                  isReverify ? "Re-Verify Mobile" : "Verify Mobile",
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(22),
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(6)),

                Text(
                  "Enter the 4-digit code sent to your mobile",
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(14),
                    color: Colors.grey.shade600,
                  ),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(28)),

                /// OTP FIELD (AUTO SUBMIT)
                PinCodeTextField(
                  appContext: context,
                  controller: otpController,
                  length: 4,
                  autoFocus: true,
                  animationType: AnimationType.fade,
                  keyboardType: TextInputType.number,
                  enableActiveFill: true,
                  onChanged: (value) async {
                    if (value.length == 4) {
                      final verified = await viewModel.verifyOtp(
                        mobileNumber:
                        mobileController.text.trim(),
                        otp: value,
                        context: context,
                      );

                      if (verified) {
                        timer?.cancel();
                        Navigator.pop(context);
                        setState(
                                () => isMobileVerified = true);
                        showSnackBar(
                          context,
                          "✅ Mobile Verified",
                          isError: false,
                        );
                      }
                    }
                  },
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(14),
                    fieldHeight:
                    SizeConfig.adaptiveHeight(60),
                    fieldWidth:
                    SizeConfig.adaptiveWidth(52),
                    activeFillColor:
                    Colors.blue.shade50,
                    inactiveFillColor:
                    Colors.grey.shade100,
                    selectedFillColor:
                    Colors.white,
                    activeColor: Colors.blue,
                    selectedColor:
                    Colors.blueAccent,
                    inactiveColor:
                    Colors.grey.shade300,
                  ),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(28)),

                /// RESEND SECTION
                if (!isReverify)
                  ValueListenableBuilder<int>(
                    valueListenable: countdown,
                    builder: (context, value, _) {
                      return TextButton(
                        onPressed: value == 0
                            ? () {
                          viewModel.generateOtp(
                            mobileNumber:
                            mobileController.text
                                .trim(),
                            context: context,
                          );
                          startTimer();
                        }
                            : null,
                        child: Text(
                          value == 0
                              ? "Resend OTP"
                              : "Resend in ${value}s",
                          style: TextStyle(
                            fontSize:
                            SizeConfig.adaptiveFontSize(
                                14),
                            color: value == 0
                                ? Colors.blue
                                : Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),

                SizedBox(height: SizeConfig.adaptiveHeight(8)),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      timer?.cancel();
    });
  }

  void showEmailOtpBottomSheet(
      BuildContext context,
      SignUpViewModel viewModel, {
        bool isReverify = false,
      }) {
    final otpController = TextEditingController();
    final ValueNotifier<bool> isOtpComplete = ValueNotifier(false);
    final ValueNotifier<int> countdown = ValueNotifier(30);
    Timer? timer;

    void startTimer() {
      countdown.value = 30;
      timer?.cancel();
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (countdown.value == 0) {
          t.cancel();
        } else {
          countdown.value--;
        }
      });
    }

    if (!isReverify) {
      startTimer();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        SizeConfig.init(context);

        return PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              timer?.cancel();
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(SizeConfig.adaptiveRadius(28)),
              ),
            ),
            padding: EdgeInsets.only(
              left: SizeConfig.adaptiveWidth(24),
              right: SizeConfig.adaptiveWidth(24),
              top: SizeConfig.adaptiveHeight(20),
              bottom: MediaQuery.of(context).viewInsets.bottom +
                  SizeConfig.adaptiveHeight(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Drag Handle
                Container(
                  width: SizeConfig.adaptiveWidth(50),
                  height: SizeConfig.adaptiveHeight(5),
                  margin: EdgeInsets.only(
                      bottom: SizeConfig.adaptiveHeight(20)),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                /// Title
                Text(
                  isReverify ? "Re-Verify Email" : "Verify Email",
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(22),
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(6)),

                Text(
                  "Enter the 4-digit code sent to your email",
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(14),
                    color: Colors.grey.shade600,
                  ),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(28)),

                /// OTP FIELD WITH AUTO SUBMIT
                PinCodeTextField(
                  appContext: context,
                  controller: otpController,
                  length: 4,
                  autoFocus: true,
                  animationType: AnimationType.fade,
                  keyboardType: TextInputType.number,
                  enableActiveFill: true,
                  onChanged: (value) async {
                    isOtpComplete.value = value.length == 4;

                    // 🔥 Auto submit
                    if (value.length == 4) {
                      final verified =
                      await viewModel.verifyEmailOtp(
                        email: emailController.text.trim(),
                        otp: value,
                        context: context,
                      );

                      if (verified) {
                        timer?.cancel();
                        Navigator.pop(context);
                        setState(() => isEmailVerified = true);
                        showSnackBar(
                          context,
                          "✅ Email Verified",
                          isError: false,
                        );
                      }
                    }
                  },
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(14),
                    fieldHeight: SizeConfig.adaptiveHeight(60),
                    fieldWidth: SizeConfig.adaptiveWidth(52),
                    activeFillColor: Colors.blue.shade50,
                    inactiveFillColor: Colors.grey.shade100,
                    selectedFillColor: Colors.white,
                    activeColor: Colors.blue,
                    selectedColor: Colors.blueAccent,
                    inactiveColor: Colors.grey.shade300,
                  ),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(28)),

                /// RESEND SECTION
                if (!isReverify)
                  ValueListenableBuilder<int>(
                    valueListenable: countdown,
                    builder: (context, value, _) {
                      return TextButton(
                        onPressed: value == 0
                            ? () {
                          viewModel.generateEmailOtp(
                            email:
                            emailController.text.trim(),
                            context: context,
                          );
                          startTimer();
                        }
                            : null,
                        child: Text(
                          value == 0
                              ? "Resend OTP"
                              : "Resend in ${value}s",
                          style: TextStyle(
                            fontSize:
                            SizeConfig.adaptiveFontSize(14),
                            color: value == 0
                                ? Colors.blue
                                : Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),

                SizedBox(height: SizeConfig.adaptiveHeight(8)),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      timer?.cancel();
    });
  }

  Widget buildDropdown<T>({
    required BuildContext context,
    required String label,
    required List<T> items,
    required T? selectedValue,
    required ValueChanged<T?>? onChanged,
    required String Function(T) display,
  }) {
    final isDisabled = onChanged == null;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
      child: GestureDetector(
        onTap: isDisabled
            ? null
            : () async {
          final itemHeight = 64.0;
          final padding = 32.0;
          final maxHeight = MediaQuery.of(context).size.height * 0.6;
          final contentHeight = (items.length * itemHeight) + padding;
          final sheetHeight = contentHeight.clamp(200.0, maxHeight);

          final result = await showModalBottomSheet<T>(
            context: context,
            isScrollControlled: false,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(24))),
            ),
            // builder: (_) {
            //   return AnimatedContainer(
            //     duration: Duration(milliseconds: 300),
            //     curve: Curves.easeInOut,
            //     padding: EdgeInsets.all(16),
            //     height: sheetHeight,
            //     child: items.isEmpty
            //         ? const Center(child: Text('No options available.'))
            //         : ListView.separated(
            //       itemCount: items.length,
            //       separatorBuilder: (_, __) => Divider(
            //         color: Colors.grey.shade200,
            //         thickness: 1,
            //       ),
            //       itemBuilder: (_, index) {
            //         final item = items[index];
            //         final isSelected = selectedValue != null && selectedValue == item;
            //
            //         return InkWell(
            //           onTap: () => Navigator.pop(context, item),
            //           borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            //           splashColor: Colors.indigo.withOpacity(0.1),
            //           child: AnimatedContainer(
            //             duration: Duration(milliseconds: 250),
            //             padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(14), horizontal: SizeConfig.adaptiveWidth(12)),
            //             decoration: BoxDecoration(
            //               color: isSelected ? Colors.indigo.shade50 : Colors.white,
            //               borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            //               border: Border.all(
            //                 color: isSelected ? Colors.indigo : Colors.transparent,
            //                 width: 1.5,
            //               ),
            //               boxShadow: [
            //                 if (isSelected)
            //                   BoxShadow(
            //                     color: Colors.indigo.withOpacity(0.08),
            //                     blurRadius: 6,
            //                     offset: Offset(0, 2),
            //                   ),
            //               ],
            //             ),
            //             child: Row(
            //               children: [
            //                 Icon(Icons.label_important_rounded,
            //                     color: isSelected ? Colors.indigo : Colors.grey),
            //                 SizedBox(width: SizeConfig.adaptiveWidth(12)),
            //                 Expanded(
            //                   child: Text(
            //                     display(item),
            //                     style: TextStyle(
            //                       fontSize: SizeConfig.adaptiveFontSize(16),
            //                       fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            //                       color: isSelected ? Colors.indigo : Colors.grey.shade800,
            //                     ),
            //                   ),
            //                 ),
            //                 if (isSelected)
            //                   Icon(Icons.check_circle, color: Colors.indigo, size: SizeConfig.adaptiveIconSize(20)),
            //               ],
            //             ),
            //           ),
            //         );
            //       },
            //     ),
            //   );
            // },

            builder: (_) {

                List<T> filteredItems = List.from(items);

                return StatefulBuilder(
                  builder: (context, setStateModal) {

                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      padding: EdgeInsets.all(16),
                      height: sheetHeight,
                      child: items.isEmpty
                          ? const Center(child: Text('No options available.'))
                          : Column(
                        children: [

                          /// 🔍 SEARCH FIELD (NOW FIXED)
                          Padding(
                            padding: EdgeInsets.only(
                                bottom: SizeConfig.adaptiveHeight(10)),
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: "Search depot...",
                                prefixIcon: Icon(Icons.search),
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                      SizeConfig.adaptiveRadius(12)),
                                ),
                              ),
                              onChanged: (value) {
                                setStateModal(() {
                                  filteredItems = items
                                      .where((item) => display(item)
                                      .toLowerCase()
                                      .contains(value.toLowerCase()))
                                      .toList();
                                });
                              },
                            ),
                          ),

                          /// 📋 LIST
                          Expanded(
                            child: ListView.separated(
                              itemCount: filteredItems.length,
                              separatorBuilder: (_, __) => Divider(
                                color: Colors.grey.shade200,
                                thickness: 1,
                              ),
                              itemBuilder: (_, index) {
                                final item = filteredItems[index];
                                final isSelected =
                                    selectedValue != null && selectedValue == item;

                                return InkWell(
                                  onTap: () => Navigator.pop(context, item),
                                  borderRadius: BorderRadius.circular(
                                      SizeConfig.adaptiveRadius(12)),
                                  splashColor: Colors.indigo.withOpacity(0.1),
                                  child: AnimatedContainer(
                                    duration: Duration(milliseconds: 250),
                                    padding: EdgeInsets.symmetric(
                                        vertical:
                                        SizeConfig.adaptiveHeight(14),
                                        horizontal:
                                        SizeConfig.adaptiveWidth(12)),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.indigo.shade50
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(
                                          SizeConfig.adaptiveRadius(12)),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.indigo
                                            : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.label_important_rounded,
                                            color: isSelected
                                                ? Colors.indigo
                                                : Colors.grey),
                                        SizedBox(
                                            width:
                                            SizeConfig.adaptiveWidth(12)),
                                        Expanded(
                                          child: Text(
                                            display(item),
                                            style: TextStyle(
                                              fontSize: SizeConfig
                                                  .adaptiveFontSize(16),
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: isSelected
                                                  ? Colors.indigo
                                                  : Colors.grey.shade800,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(Icons.check_circle,
                                              color: Colors.indigo,
                                              size: SizeConfig
                                                  .adaptiveIconSize(20)),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }
          );

          if (result != null && result != selectedValue) {
            onChanged(result);
          }
        },
        child: AbsorbPointer(
          child: TextFormField(
            enabled: !isDisabled,
            readOnly: true,
            style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
            controller: TextEditingController(
              text: selectedValue != null
                  ? display(selectedValue)
                  : (isDisabled ? 'Please select an option first' : ''),
            ),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w500),
              prefixIcon: Icon(Icons.arrow_drop_down, color: Colors.indigo),
              filled: true,
              fillColor: Colors.grey[100],
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                borderSide: BorderSide(color: Colors.indigo, width: SizeConfig.adaptiveWidth(2)),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
              ),
            ),
          ),
        ),
      ),
    );
  }







  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<SignUpViewModel>(context);

    return Scaffold(
      // appBar: AppBar(title: Text("Sign Up")),
      appBar: AppBar(
        title: Text("Sign Up", style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(20))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: SizeConfig.adaptivePadding(16),
        child: SafeArea(
          child: viewModel.isLoading
              ? Center(child: CircularProgressIndicator())
              : ElevatedButton(
            onPressed: () async {
              if (!isMobileVerified || !isEmailVerified) {
                showSnackBar(context, 'Please verify your mobile number and Email');
                return;
              }

              final requestBody = {
                'emp_code': userCodeController.text.trim(),
                'user_name': usernameController.text.trim(),
                'father_name': fatherNameController.text.trim(),
                'dob': dobController.text.trim(),
                'gender': selectedGender ?? '',
                'user_email': emailController.text.trim(),
                'mob_no': mobileController.text.trim(),
                // 'aadhaar_no': aadharController.text.trim(),
                // 🔥 NEW ID PROOF FIELDS
                'id_proof_type': selectedIdProofType ?? '',
                'id_proof_number': idProofController.text.trim(),
                'agency': selectedAgency?.code ?? '',
                'branch': selectedDepot?.code ?? '',
                'company': selectedDepot?.clientId ?? '',
                'user_type': selectedType ?? '',
                // 'status': selectedStatus ?? '',
                'hash_password': passwordController.text.trim(),
              };

              final file = pickedImage != null ? File(pickedImage!.path) : null;

              await viewModel.registerUser(
                context: context,
                requestBody: requestBody,
                profilePhoto: file,
              );

              // showSnackBar(context, 'Submitted for verification', isError: false);

            },
            style: ElevatedButton.styleFrom(
              minimumSize: Size.fromHeight(50),
              // backgroundColor: Color(0xFF4A90E2), // Modern blue palette
              backgroundColor: Color(0xFF00559D), // Modern blue palette
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_add_alt_1),
                SizedBox(width: 8),
                Text(
                  'Sign Up',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),

          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: SizeConfig.adaptivePadding(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildTextField(
                userCodeController, 'Emp Code', Icons.account_circle),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildTextField(usernameController, 'User Name', Icons.person),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildTextField(
                fatherNameController, 'Father Name', Icons.person_outline),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildDateField(),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildDropdown(
              context: context,
              label: 'Gender',
              items: ['Male', 'Female', 'Others'],
              selectedValue: selectedGender,
              onChanged: (val) => setState(() => selectedGender = val),
              display: (item) => item.toString(),
            ),
            // SizedBox(height: 10),
            // buildTextField(emailController, 'Email', Icons.email,
            //     inputType: TextInputType.emailAddress),

            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildEmailField(context, viewModel),

            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildMobileField(context, viewModel),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            // buildTextField(aadharController, 'Aadhaar Number', Icons.credit_card,
            //     inputType: TextInputType.number),

            // ================= ID PROOF DROPDOWN =================
            buildDropdown<String>(
              context: context,
              label: 'Select ID Proof',
              items: idProofList,
              selectedValue: selectedIdProofType,
              onChanged: (val) {
                setState(() {
                  selectedIdProofType = val;
                  idProofController.clear();
                });
              },
              display: (item) => item,
            ),

            SizedBox(height: SizeConfig.adaptiveHeight(8)),

// ================= ID PROOF TEXT FIELD =================
            if (selectedIdProofType != null)
              buildIdProofTextField(
                idProofController,
                selectedIdProofType!,
                idType: selectedIdProofType!,
              ),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildDropdown<Agency>(
              context: context,
              label: 'Select Agency',
              // items: viewModel.agencies,
              items: viewModel.agencies,
              selectedValue: selectedAgency,
              onChanged: (val) {
                setState(() {
                  selectedAgency = val;
                  selectedDepot = null; // Reset depot when agency changes
                });
              },
              display: (item) => '${item.name} (${item.code})',
            ),


            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildDropdown<Depot>(
              context: context,
              label: 'Select Depot/Branch',
              items: selectedAgency?.depots ?? [],
              selectedValue: selectedDepot,
              onChanged: selectedAgency != null
                  ? (val) {
                setState(() {
                  selectedDepot = val;
                  selectedCompany = val?.clientId.toString();
                });
              }
                  : null, // disables the field when agency is not selected
              display: (item) => '${item.name} (${item.code})',
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),

            buildDropdown(
              context: context,
              label: 'Select Type',
              items: TypeList,
              selectedValue: selectedType,
              onChanged: (val) => setState(() => selectedType = val),
              display: (item) =>
                  item.toString(), // Ensures display works for non-String types
            ),


            // SizedBox(height: SizeConfig.adaptiveHeight(8)),
            // buildDropdown(
            //   context: context,
            //   label: 'Status',
            //   items: ['Active', 'Inactive'],
            //   selectedValue: selectedStatus,
            //   onChanged: (val) => setState(() => selectedStatus = val),
            //   display: (item) => item.toString(),
            // ),


            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildPhotoPicker(context, () => setState(() {})),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
            buildPasswordField(),
            SizedBox(height: SizeConfig.adaptiveHeight(8)),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(
      TextEditingController controller,
      String label,
      IconData icon, {
        TextInputType inputType = TextInputType.text,
      }) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w500),
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          filled: true,
          fillColor: Colors.grey[100],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            borderSide: BorderSide(color: Colors.blueAccent, width: SizeConfig.adaptiveWidth(2)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
          ),
        ),
      ),
    );
  }


  Widget buildPasswordField() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
      child: TextField(
        controller: passwordController,
        obscureText: !isPasswordVisible,
        style: TextStyle(fontSize: SizeConfig.adaptiveHeight(16)),
        decoration: InputDecoration(
          labelText: 'Password',
          labelStyle: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w500),
          prefixIcon: Icon(Icons.lock, color: Colors.blueAccent),
          suffixIcon: IconButton(
            icon: Icon(
              isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              color: Colors.blueAccent,
            ),
            onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
          ),
          filled: true,
          fillColor: Colors.grey[100],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            borderSide: BorderSide(color: Colors.blueAccent, width: SizeConfig.adaptiveWidth(2)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
          ),
        ),
      ),
    );
  }


  Widget buildDateField() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
      child: TextField(
        controller: dobController,
        readOnly: true,
        style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
        decoration: InputDecoration(
          labelText: 'Date of Birth',
          labelStyle: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w500),
          prefixIcon: Icon(Icons.calendar_today, color: Colors.blueAccent),
          filled: true,
          fillColor: Colors.grey[100],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            borderSide: BorderSide(color: Colors.blueAccent, width: SizeConfig.adaptiveWidth(2)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
          ),
        ),
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime(2000),
            firstDate: DateTime(1950),
            lastDate: DateTime.now(),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: Colors.blueAccent,
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                  dialogBackgroundColor: Colors.white,
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            setState(() {
              dobController.text = picked.toLocal().toString().split(' ')[0];
            });
          }
        },
      ),
    );
  }




  // Widget buildMobileField(BuildContext context, SignUpViewModel viewModel) {
  //   return AnimatedContainer(
  //     duration: Duration(milliseconds: 300),
  //     curve: Curves.easeInOut,
  //     padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
  //     child: Row(
  //       children: [
  //         Expanded(
  //           child: TextField(
  //             controller: mobileController,
  //             keyboardType: TextInputType.phone,
  //             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
  //             decoration: InputDecoration(
  //               labelText: 'Mobile Number',
  //               labelStyle: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w500),
  //               prefixIcon: Icon(Icons.phone_android, color: Colors.deepPurple),
  //               filled: true,
  //               fillColor: Colors.grey[100],
  //               enabledBorder: OutlineInputBorder(
  //                 borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
  //                 borderSide: BorderSide(color: Colors.grey.shade300),
  //               ),
  //               focusedBorder: OutlineInputBorder(
  //                 borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
  //                 borderSide: BorderSide(color: Colors.deepPurple, width: SizeConfig.adaptiveWidth(2)),
  //               ),
  //               border: OutlineInputBorder(
  //                 borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
  //               ),
  //             ),
  //           ),
  //         ),
  //         IconButton(
  //           icon: Icon(
  //             isMobileVerified ? Icons.verified : Icons.verified_outlined,
  //             color: isMobileVerified ? Colors.green : Colors.grey,
  //           ),
  //           onPressed: () async {
  //             final mobile = mobileController.text.trim();
  //             // final sent = await viewModel.generateOtp(
  //             //   mobileNumber: mobileController.text.trim(),
  //             //   context: context,
  //             // );
  //
  //
  //             // if (sent) showOtpBottomSheet(context, viewModel);
  //             if (mobile.isEmpty) {
  //               ScaffoldMessenger.of(context).showSnackBar(
  //                 const SnackBar(content: Text("Enter mobile number first")),
  //               );
  //               return;
  //             }
  //
  //             // 🔥 If already verified → run verify OTP again
  //             if (isMobileVerified) {
  //               showOtpBottomSheet(
  //                 context,
  //                 viewModel,
  //                 isReverify: true,   // optional flag if you want
  //               );
  //             } else {
  //               // 🔥 If not verified → generate OTP
  //               final sent = await viewModel.generateOtp(
  //                 mobileNumber: mobile,
  //                 context: context,
  //               );
  //
  //               if (sent) {
  //                 showOtpBottomSheet(context, viewModel);
  //               }
  //             }
  //           },
  //         )
  //       ],
  //     ),
  //   );
  // }

  Widget buildMobileField(BuildContext context, SignUpViewModel viewModel) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: mobileController,
              keyboardType: TextInputType.phone,
              enabled: !isMobileVerified, // 🔒 Disable after verify (optional)
              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
              decoration: InputDecoration(
                labelText: 'Mobile Number',
                labelStyle: TextStyle(
                    color: Colors.grey[800], fontWeight: FontWeight.w500),
                prefixIcon:
                const Icon(Icons.phone_android, color: Colors.deepPurple),
                filled: true,
                fillColor: Colors.grey[100],
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                  borderSide: BorderSide(
                      color: Colors.deepPurple,
                      width: SizeConfig.adaptiveWidth(2)),
                ),
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          /// 🔥 BEFORE VERIFIED → SHOW VERIFY BUTTON
          if (!isMobileVerified)
            ElevatedButton(
              onPressed: () async {
                final mobile = mobileController.text.trim();

                if (mobile.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Enter mobile number first")),
                  );
                  return;
                }

                final sent = await viewModel.generateOtp(
                  mobileNumber: mobile,
                  context: context,
                );

                if (sent) {
                  showOtpBottomSheet(context, viewModel);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Verify",
                style: TextStyle(color: Colors.white),
              ),
            )

          /// ✅ AFTER VERIFIED → SHOW GREEN BADGE
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.verified,
                color: Colors.green,
                size: 28,
              ),
            ),
        ],
      ),
    );
  }

  Widget buildEmailField(BuildContext context, SignUpViewModel viewModel) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              enabled: !isEmailVerified,
              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: TextStyle(
                    color: Colors.grey[800], fontWeight: FontWeight.w500),
                prefixIcon: const Icon(Icons.alternate_email_rounded,
                    color: Colors.indigo),
                filled: true,
                // fillColor: Colors.grey[100],
                fillColor:
                isEmailVerified ? Colors.grey[200] : Colors.grey[100],
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                  borderSide: BorderSide(
                      color: Colors.indigo,
                      width: SizeConfig.adaptiveWidth(2)),
                ),
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          /// 🔥 BEFORE VERIFIED → SHOW VERIFY BUTTON
          if (!isEmailVerified)
            ElevatedButton(
              onPressed: () async {
                final email = emailController.text.trim();

                if (email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Enter Email Address")),
                  );
                  return;
                }

                final sent = await viewModel.generateEmailOtp(
                  email: email,
                  context: context,
                );

                if (sent) {
                  showEmailOtpBottomSheet(context, viewModel);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Verify",
                style: TextStyle(color: Colors.white),
              ),
            )

          /// ✅ AFTER VERIFIED → SHOW GREEN BADGE
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.verified,
                color: Colors.green,
                size: 28,
              ),
            ),
        ],
      ),
    );
  }


  Future<XFile?> compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = path.join(dir.path, 'compressed_${path.basename(file.path)}');

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70, // 0 - 100
      minWidth: 800,
      minHeight: 800,
    );

    return result;
  }



  Widget buildPhotoPicker(BuildContext context, VoidCallback refresh) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pickedImage != null)
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: EdgeInsets.only(bottom: 12),
            height: SizeConfig.adaptiveHeight(150),
            width: SizeConfig.adaptiveWidth(150),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: SizeConfig.adaptiveRadius(10),
                  offset: Offset(0, 4),
                ),
              ],
              image: DecorationImage(
                image: FileImage(File(pickedImage!.path)),
                fit: BoxFit.cover,
              ),
            ),
          ),
        SizedBox(height: SizeConfig.adaptiveHeight(8)),
        ElevatedButton.icon(
          onPressed: () async {
            showModalBottomSheet(
              context: context,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(SizeConfig.adaptiveRadius(24)),
                ),
              ),
              backgroundColor: Colors.white,
              builder: (_) {
                return SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: SizeConfig.adaptiveHeight(12)),
                      Text(
                        'Select Photo',
                        style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(18),
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                      Divider(thickness: 1, color: Colors.grey[200]),
                      ListTile(
                        leading: Icon(Icons.photo_library, color: Colors.indigo),
                        title: Text('Choose from Gallery'),
                        onTap: () async {
                          Navigator.pop(context);
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(source: ImageSource.gallery);
                          if (picked != null) {
                            final compressed = await compressImage(File(picked.path));
                            if (compressed != null) {
                              pickedImage = XFile(compressed.path);
                              refresh();
                            }
                          }
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.camera_alt, color: Colors.indigo),
                        title: Text('Take a Photo'),
                        onTap: () async {
                          Navigator.pop(context);
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(source: ImageSource.camera);
                          if (picked != null) {
                            final compressed = await compressImage(File(picked.path));
                            if (compressed != null) {
                              pickedImage = XFile(compressed.path);
                              refresh();
                            }
                          }
                        },
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(8)),
                    ],
                  ),
                );
              },
            );
          },
          style: ElevatedButton.styleFrom(
            minimumSize: Size.fromHeight(50),
            backgroundColor: Colors.indigo,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
            ),
            shadowColor: Colors.indigoAccent.withOpacity(0.3),
            elevation: 5,
          ),
          icon: Icon(Icons.photo_camera, color: Colors.white),
          label: Text(
            pickedImage != null ? 'Change Photo' : 'Upload Photo',
            style: TextStyle(color: Colors.white, fontSize: SizeConfig.adaptiveFontSize(16)),
          ),
        ),
      ],
    );
  }

  // ================= ID PROOF TEXT FIELD =================
  Widget buildIdProofTextField(
      TextEditingController controller,
      String label, {
        required String idType,
      }) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(
        vertical: SizeConfig.adaptiveHeight(8),
      ),
      child: TextField(
        controller: controller,
        keyboardType: idType == 'Aadhaar Number'
            ? TextInputType.number
            : TextInputType.text,
        style: TextStyle(
          fontSize: SizeConfig.adaptiveFontSize(16),
        ),

        // 🔥 PAN auto-uppercase
        onChanged: (value) {
          if (idType == 'PAN') {
            controller.value = controller.value.copyWith(
              text: value.toUpperCase(),
              selection:
              TextSelection.collapsed(offset: value.length),
            );
          }
        },

        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey[800],
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(
            Icons.credit_card,
            color: Colors.blueAccent,
          ),
          filled: true,
          fillColor: Colors.grey[100],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
                SizeConfig.adaptiveRadius(12)),
            borderSide:
            BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
                SizeConfig.adaptiveRadius(12)),
            borderSide: BorderSide(
              color: Colors.blueAccent,
              width: SizeConfig.adaptiveWidth(2),
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
                SizeConfig.adaptiveRadius(12)),
          ),
        ),
      ),
    );
  }
// ======================================================

}
