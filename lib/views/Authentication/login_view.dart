// import 'dart:io';
//
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:qtloads_sanchalan/services/device_service.dart';
// import '../../Utils/dialog_utils.dart';
// import '../../Utils/size_config.dart';
// import '../../services/authentication_service.dart';
// import '../../view_models/Authentication/login_viewmodel.dart';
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
//   //String? deviceId;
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
//     //_fetchDeviceId();
//   }
//
//   // Future<void> _validateToken() async {
//   //   final isValid = await AuthenticationService().checkAuthentication();
//   //   if (!isValid) {
//   //     // Show popup and navigate to login
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       SnackBar(content: Text('Token expired or changed. Please log in again.')),
//   //     );
//   //     Navigator.pushReplacementNamed(context, '/login');
//   //   }
//   // }
//
//   // Future<void> _fetchDeviceId() async {
//   //   final deviceInfo = DeviceInfoPlugin();
//
//   //   if (Platform.isAndroid) {
//   //     final androidInfo = await deviceInfo.androidInfo;
//   //     deviceId = androidInfo.id;
//   //   } else if (Platform.isIOS) {
//   //     final iosInfo = await deviceInfo.iosInfo;
//   //     deviceId = iosInfo.identifierForVendor;
//   //   }
//
//   //   print('Device ID: $deviceId'); // Optional debug print
//   // }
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
//                 // Padding(
//                 //   padding: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(30.0), top: SizeConfig.adaptiveHeight(80.0)),
//                 //   child: Image.asset(
//                 //     'assets/images/Sanchalan.png',
//                 //     fit: BoxFit.contain,
//                 //   ),
//                 // ),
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
//                       if (DeviceService == null) {
//                         showSnackBar(context, 'Device ID not available yet');
//                         return;
//                       }
//
//                       // final success = await viewModel.login(id, password, deviceId!);
//                       //
//                       // if (success) {
//                       //   showSnackBar(context, 'Login Successful', isError: false);
//                       //   Navigator.pushReplacementNamed(context, '/dashboard');
//                       //   // Print session key after successful login
//                       //   print('Session Key from ViewModel: ${viewModel.sessionKey}');
//                       // } else {
//                       //   showSnackBar(context, 'Invalid Credentials');
//                       // }
//
//                       ///new code 21-06-2025
//                       // final success = await viewModel.login(id, password, deviceId!);
//                       //final success = await viewModel.login(id, password, deviceId!);
//                       final success = await viewModel.login(id, password, DeviceService.id);
//
//
//                       // showSnackBar(
//                       //   context,
//                       //   viewModel.loginMessage ?? (success ? 'Login successful' : 'Login failed'),
//                       //   isError: !success,
//                       // );
//                       await showModernDialog(
//                         context,
//                         title: success ? 'Success' : 'Login Failed',
//                         // message: viewModel.loginMessage ?? (success ? 'Login successful' : 'Login failed'),
//                         message:   viewModel.loginMessage?.isNotEmpty == true? viewModel.loginMessage!: (success ? 'Login successful' : 'Please try again.'),
//
//                         supportEmail: viewModel.supportEmail,
//                         attemptsLeft: viewModel.attemptsLeft,
//                         icon: success ? Icons.check_circle_outline : Icons.error_outline,
//                         iconColor: success ? Colors.green : Colors.redAccent,
//                       );
//
//                       if (success) {
//                         Navigator.pushReplacementNamed(context, '/dashboard');
//                         print('Session Key: ${viewModel.sessionKey}');
//                       }
//                     },
//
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
import '../../Utils/dialog_utils.dart';
import '../../Utils/size_config.dart';
import '../../services/authentication_service.dart';
import '../../view_models/Authentication/login_viewmodel.dart';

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
    messenger.clearSnackBars(); // Clear existing SnackBars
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

  // Future<void> _validateToken() async {
  //   final isValid = await AuthenticationService().checkAuthentication();
  //   if (!isValid) {
  //     // Show popup and navigate to login
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Token expired or changed. Please log in again.')),
  //     );
  //     Navigator.pushReplacementNamed(context, '/login');
  //   }
  // }

  Future<void> _fetchDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor;
    }

    print('Device ID: $deviceId'); // Optional debug print
  }


  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final viewModel = Provider.of<LoginViewModel>(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            // padding: SizeConfig.adaptivePadding(16.0),
            padding: EdgeInsets.only(
              top: SizeConfig.adaptiveHeight(100.0), // Ensuring at least 50 adaptive units at the top
              left: SizeConfig.adaptiveWidth(10.0),
              right: SizeConfig.adaptiveWidth(10.0),
              bottom: SizeConfig.adaptiveHeight(100.0),),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Padding(
                //   padding: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(30.0), top: SizeConfig.adaptiveHeight(80.0)),
                //   child: Image.asset(
                //     'assets/images/Sanchalan.png',
                //     fit: BoxFit.contain,
                //   ),
                // ),
                SizedBox(
                  width: SizeConfig.adaptiveWidth(300),
                  height: SizeConfig.adaptiveHeight(150),
                  // width: MediaQuery.of(context).size.width, // Full screen width
                  // height: 500, // Adjust height as needed
                  child: Image.asset(
                    'assets/images/Sanchalan.png',
                    fit: BoxFit.cover, // Ensures the image scales proportionally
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

                      // final success = await viewModel.login(id, password, deviceId!);
                      //
                      // if (success) {
                      //   showSnackBar(context, 'Login Successful', isError: false);
                      //   Navigator.pushReplacementNamed(context, '/dashboard');
                      //   // Print session key after successful login
                      //   print('Session Key from ViewModel: ${viewModel.sessionKey}');
                      // } else {
                      //   showSnackBar(context, 'Invalid Credentials');
                      // }

                      ///new code 21-06-2025
                      // final success = await viewModel.login(id, password, deviceId!);
                      final success = await viewModel.login(id, password, deviceId!);


                      // showSnackBar(
                      //   context,
                      //   viewModel.loginMessage ?? (success ? 'Login successful' : 'Login failed'),
                      //   isError: !success,
                      // );
                      await showModernDialog(
                        context,
                        title: success ? 'Success' : 'Login Failed',
                        message: viewModel.loginMessage ?? (success ? 'Login successful' : 'Login failed'),
                        supportEmail: viewModel.supportEmail,
                        attemptsLeft: viewModel.attemptsLeft,
                        icon: success ? Icons.check_circle_outline : Icons.error_outline,
                        iconColor: success ? Colors.green : Colors.redAccent,
                      );

                      if (success) {
                        Navigator.pushReplacementNamed(context, '/dashboard');
                        print('Session Key: ${viewModel.sessionKey}');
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
