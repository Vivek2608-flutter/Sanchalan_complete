// import 'dart:io';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../Utils/dialog_utils.dart';
// import '../../Utils/size_config.dart';
// import '../../services/authentication_service.dart';
// import '../../view_models/Authentication/login_viewmodel_new.dart';
//
// class LoginView extends StatefulWidget {
//   @override
//   _LoginViewState createState() => _LoginViewState();
// }
//
// class _LoginViewState extends State<LoginView> {
//   final TextEditingController idController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final FocusNode idFocusNode = FocusNode();
//   final FocusNode passwordFocusNode = FocusNode();
//   bool isPasswordVisible = false;
//   String? deviceId;
//
//   void showSnackBar(BuildContext context, String message, {bool isError = true}) {
//     final messenger = ScaffoldMessenger.of(context);
//     messenger.clearSnackBars(); // Clear existing SnackBars
//     messenger.showSnackBar(
//       SnackBar(
//         content: Text(message),
//         duration: Duration(seconds: 2),
//         behavior: SnackBarBehavior.floating,
//         margin: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20.0), vertical: SizeConfig.adaptiveHeight(10.0)),
//         backgroundColor: isError ? Colors.red : Colors.green,
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     idController.dispose();
//     passwordController.dispose();
//     idFocusNode.dispose();
//     passwordFocusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     // _validateToken();
//     _fetchDeviceId();
//   }
//
//   Future<void> _fetchDeviceId() async {
//     final deviceInfo = DeviceInfoPlugin();
//
//     if (Platform.isAndroid) {
//       final androidInfo = await deviceInfo.androidInfo;
//       deviceId = androidInfo.id;
//     } else if (Platform.isIOS) {
//       final iosInfo = await deviceInfo.iosInfo;
//       deviceId = iosInfo.identifierForVendor;
//     }
//
//
//     // Save it in SharedPreferences
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('device_id', deviceId ?? '');
//
//     print('Device ID: $deviceId'); // Optional debug print
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     SizeConfig.init(context);
//     final viewModel = Provider.of<LoginViewModel>(context);
//
//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             // padding: SizeConfig.adaptivePadding(16.0),
//             padding: EdgeInsets.only(
//               top: SizeConfig.adaptiveHeight(100.0), // Ensuring at least 50 adaptive units at the top
//               left: SizeConfig.adaptiveWidth(10.0),
//               right: SizeConfig.adaptiveWidth(10.0),
//               bottom: SizeConfig.adaptiveHeight(100.0),),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(
//                   width: SizeConfig.adaptiveWidth(300),
//                   height: SizeConfig.adaptiveHeight(150),
//                   // width: MediaQuery.of(context).size.width, // Full screen width
//                   // height: 500, // Adjust height as needed
//                   child: Image.asset(
//                     'assets/images/Sanchalan.png',
//                     fit: BoxFit.cover, // Ensures the image scales proportionally
//                   ),
//                 ),
//                 SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
//                 // ID TextField
//                 Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(18.0)),
//                     side: BorderSide(
//                       color: idFocusNode.hasFocus
//                           ? Colors.blue
//                           : Colors.grey.shade100,
//                       width: 2,
//                     ),
//                   ),
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: SizeConfig.adaptiveWidth(12.0),
//                       vertical: SizeConfig.adaptiveHeight(10.0),
//                     ),
//                     child: TextField(
//                       controller: idController,
//                       focusNode: idFocusNode,
//                       style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
//                       decoration: InputDecoration(
//                         labelText: 'ID',
//                         labelStyle: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
//                         prefixIcon: Icon(Icons.person),
//                         border: InputBorder.none,
//                       ),
//                       keyboardType: TextInputType.text,
//                       onTap: () {
//                         setState(() {});
//                       },
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
//                 // Password TextField
//                 Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(18.0)),
//                     side: BorderSide(
//                       color: passwordFocusNode.hasFocus
//                           ? Colors.blue
//                           : Colors.grey.shade100,
//                       width: SizeConfig.adaptiveWidth(2.0),
//                     ),
//                   ),
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: SizeConfig.adaptiveWidth(12.0),
//                       vertical: SizeConfig.adaptiveHeight(10.0),
//                     ),
//                     child: TextField(
//                       controller: passwordController,
//                       focusNode: passwordFocusNode,
//                       style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
//                       decoration: InputDecoration(
//                         labelText: 'Password',
//                         labelStyle: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
//                         prefixIcon: Icon(Icons.lock),
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             isPasswordVisible
//                                 ? Icons.visibility
//                                 : Icons.visibility_off,
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               isPasswordVisible = !isPasswordVisible;
//                             });
//                           },
//                         ),
//                         border: InputBorder.none,
//                       ),
//                       obscureText: !isPasswordVisible,
//                       onTap: () {
//                         setState(() {});
//                       },
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: SizeConfig.adaptiveHeight(50.0)),
//                 // Loading or Button
//                 if (viewModel.isLoading)
//                   CircularProgressIndicator()
//                 else
//                   ElevatedButton(
//                     onPressed: () async {
//                       final id = idController.text.trim();
//                       final password = passwordController.text;
//
//                       if (id.isEmpty || password.isEmpty) {
//                         showSnackBar(context, 'ID and Password cannot be empty');
//                         return;
//                       }
//
//                       if (deviceId == null) {
//                         showSnackBar(context, 'Device ID not available yet');
//                         return;
//                       }
//
//                       ///new code 21-06-2025
//                       // final success = await viewModel.login(id, password, deviceId!);
//                       final success = await viewModel.login(
//                         id,
//                         password,
//                         deviceId!,
//                         context,
//                       );
//
//                       String dialogMessage = viewModel.loginMessage ?? '';
//
//
//                       if (!success) {
//                         if (viewModel.loginAttemptsLeft != null) {
//                           dialogMessage +=
//                           '\n\nAttempts Left : ${viewModel.loginAttemptsLeft}';
//                         }
//
//                         if (viewModel.loginAttemptsLeft == 0 &&
//                             viewModel.supportEmail != null &&
//                             viewModel.supportEmail!.isNotEmpty) {
//                           dialogMessage +=
//                           '\n\nContact us at:\n${viewModel.supportEmail}';
//                         }
//                       }
//                       await showModernDialog(
//                         context,
//                         title: success ? 'Success' : 'Login Failed',
//                         message: dialogMessage,
//                         icon: success
//                             ? Icons.check_circle_outline
//                             : Icons.error_outline,
//                         iconColor:
//                         success ? Colors.green : Colors.redAccent,
//                       );
//
//                       if (success) {
//                         Navigator.pushReplacementNamed(
//                             context, '/dashboard');
//                       } else if (viewModel.isUnregisteredDevice) {
//                         Navigator.pushReplacementNamed(
//                           context,
//                           '/deviceVerification',
//                           arguments: {
//                             'email': id,
//                             'deviceId': deviceId,
//                           },
//                         );
//                       }
//                       // else if (viewModel.loginMessage?.toLowerCase().contains('unregistered device') == true) {
//                       else if (viewModel.isUnregisteredDevice) {
//                         // Navigate to Device Verification after the dialog
//                         Navigator.pushReplacementNamed(
//                           context,
//                           '/deviceVerification',
//                           arguments: {
//                             'email': id,
//                             'deviceId': deviceId,
//                           },
//                         );
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       fixedSize: Size(SizeConfig.adaptiveWidth(250), SizeConfig.adaptiveHeight(50)),
//                       padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20.0)),
//                       backgroundColor: Color(0xFF00559D),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8.0)),
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           'Login',
//                           style: TextStyle(
//                             fontSize: SizeConfig.adaptiveFontSize(18.0),
//                             color: Colors.white,
//                           ),
//                         ),
//                         SizedBox(width: SizeConfig.adaptiveWidth(8.0)),
//                         Icon(
//                           Icons.arrow_forward_ios,
//                           size: SizeConfig.adaptiveSize(20),
//                           color: Colors.white,
//                         ),
//                       ],
//                     ),
//                   ),
//                 SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
//                 // Forgot Password
//                 TextButton(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/forgot-password');
//                   },
//                   child: Text(
//                     'Forgot Password?',
//                     style: TextStyle(color: Colors.blue, fontSize: SizeConfig.adaptiveFontSize(18.0)),
//                   ),
//                 ),
//                 SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
//                 // Sign Up
//                 Text.rich(
//                   TextSpan(
//                     text: "Don't have an account? ",
//                     style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
//                     children: [
//                       TextSpan(
//                         text: 'Sign Up',
//                         style: TextStyle(
//                           color: Colors.teal,
//                           fontWeight: FontWeight.bold,
//                         ),
//                         recognizer: TapGestureRecognizer()
//                           ..onTap = () {
//                             Navigator.pushNamed(context, '/signup');
//                           },
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Utils/dialog_utils.dart';
import '../../Utils/size_config.dart';
import '../../services/authentication_service.dart';
import '../../view_models/Authentication/login_viewmodel_new.dart';

class LoginView extends StatefulWidget {
  @override
  _LoginViewState createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController idController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode idFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  bool isPasswordVisible = false;
  String? deviceId;

  void showSnackBar(BuildContext context, String message, {bool isError = true}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20.0), vertical: SizeConfig.adaptiveHeight(10.0)),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    idController.dispose();
    passwordController.dispose();
    idFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // _validateToken();
    _fetchDeviceId();
  }

  Future<void> _fetchDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor;
    }

    // Save it in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('device_id', deviceId ?? '');

    print('Device ID: $deviceId');
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final viewModel = Provider.of<LoginViewModel>(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              top: SizeConfig.adaptiveHeight(100.0),
              left: SizeConfig.adaptiveWidth(10.0),
              right: SizeConfig.adaptiveWidth(10.0),
              bottom: SizeConfig.adaptiveHeight(100.0),),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: SizeConfig.adaptiveWidth(300),
                  height: SizeConfig.adaptiveHeight(150),
                  child: Image.asset(
                    'assets/images/Sanchalan.png',
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                // ID TextField
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(18.0)),
                    side: BorderSide(
                      color: idFocusNode.hasFocus
                          ? Colors.blue
                          : Colors.grey.shade100,
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.adaptiveWidth(12.0),
                      vertical: SizeConfig.adaptiveHeight(10.0),
                    ),
                    child: TextField(
                      controller: idController,
                      focusNode: idFocusNode,
                      style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
                      decoration: InputDecoration(
                        labelText: 'ID',
                        labelStyle: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
                        prefixIcon: Icon(Icons.person),
                        border: InputBorder.none,
                      ),
                      keyboardType: TextInputType.text,
                      onTap: () {
                        setState(() {});
                      },
                    ),
                  ),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
                // Password TextField
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(18.0)),
                    side: BorderSide(
                      color: passwordFocusNode.hasFocus
                          ? Colors.blue
                          : Colors.grey.shade100,
                      width: SizeConfig.adaptiveWidth(2.0),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.adaptiveWidth(12.0),
                      vertical: SizeConfig.adaptiveHeight(10.0),
                    ),
                    child: TextField(
                      controller: passwordController,
                      focusNode: passwordFocusNode,
                      style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                        ),
                        border: InputBorder.none,
                      ),
                      obscureText: !isPasswordVisible,
                      onTap: () {
                        setState(() {});
                      },
                    ),
                  ),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(50.0)),
                // Loading or Button
                if (viewModel.isLoading)
                  CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: () async {
                      final id = idController.text.trim();
                      final password = passwordController.text;

                      if (id.isEmpty || password.isEmpty) {
                        showSnackBar(context, 'ID and Password cannot be empty');
                        return;
                      }

                      if (deviceId == null) {
                        showSnackBar(context, 'Device ID not available yet');
                        return;
                      }

                      final success = await viewModel.login(
                        id,
                        password,
                        deviceId!,
                        context,
                      );

                      // ✅ Sirf backend ka 'message' as-is — koi extra text
                      String dialogMessage = viewModel.loginMessage ?? '';

                      // 🔥 FIX: teen alag states — Success / Device Mismatch / Failed.
                      final String dialogTitle;
                      final IconData dialogIcon;
                      final Color dialogIconColor;

                      if (success) {
                        dialogTitle = 'Success';
                        dialogIcon = Icons.check_circle_outline;
                        dialogIconColor = Colors.green;
                      } else if (viewModel.isUnregisteredDevice) {
                        dialogTitle = 'Authentication Required';
                        dialogIcon = Icons.phonelink_lock;
                        dialogIconColor = Colors.orange;
                      } else {
                        dialogTitle = 'Login Failed';
                        dialogIcon = Icons.error_outline;
                        dialogIconColor = Colors.redAccent;
                      }

                      await showModernDialog(
                        context,
                        title: dialogTitle,
                        message: dialogMessage,
                        // ✅ Backend ka support_email seedha pass kar hai
                        // (device mismatch case mein support email zaroori nahi)
                        supportEmail: (!success && !viewModel.isUnregisteredDevice)
                            ? viewModel.supportEmail
                            : null,
                        attemptsLeft: (!success && !viewModel.isUnregisteredDevice)
                            ? viewModel.loginAttemptsLeft
                            : null,
                        icon: dialogIcon,
                        iconColor: dialogIconColor,
                      );

                      if (success) {
                        Navigator.pushReplacementNamed(
                            context, '/dashboard');
                      } else if (viewModel.isUnregisteredDevice) {
                        Navigator.pushReplacementNamed(
                          context,
                          '/deviceVerification',
                          arguments: {
                            'email': id,
                            'deviceId': deviceId,
                          },
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      fixedSize: Size(SizeConfig.adaptiveWidth(250), SizeConfig.adaptiveHeight(50)),
                      padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20.0)),
                      backgroundColor: Color(0xFF00559D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8.0)),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Login',
                          style: TextStyle(
                            fontSize: SizeConfig.adaptiveFontSize(18.0),
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: SizeConfig.adaptiveWidth(8.0)),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: SizeConfig.adaptiveSize(20),
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
                // Forgot Password
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/forgot-password');
                  },
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(color: Colors.blue, fontSize: SizeConfig.adaptiveFontSize(18.0)),
                  ),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
                // Sign Up
                Text.rich(
                  TextSpan(
                    text: "Don't have an account? ",
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0)),
                    children: [
                      TextSpan(
                        text: 'Sign Up',
                        style: TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.pushNamed(context, '/signup');
                          },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}