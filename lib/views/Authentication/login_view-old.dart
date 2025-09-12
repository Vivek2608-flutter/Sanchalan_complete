// import 'dart:io';
//
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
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
//         margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
//     print('Device ID: $deviceId'); // Optional debug print
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final viewModel = Provider.of<LoginViewModel>(context);
//
//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 30, top: 80),
//                   child: Image.asset(
//                     'assets/images/logo.png',
//                     height: 150,
//                     width: 150,
//                   ),
//                 ),
//                 SizedBox(height: 40),
//                 Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(18),
//                     side: BorderSide(
//                       color: idFocusNode.hasFocus
//                           ? Colors.blue
//                           : Colors.grey.shade100,
//                       width: 2,
//                     ),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12.0,
//                       vertical: 10.0,
//                     ),
//                     child: TextField(
//                       controller: idController,
//                       focusNode: idFocusNode,
//                       style: TextStyle(fontSize: 20),
//                       decoration: InputDecoration(
//                         labelText: 'ID',
//                         labelStyle: TextStyle(fontSize: 20),
//                         // hintText: 'Enter Your ID',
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
//                 SizedBox(height: 20),
//                 Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(18),
//                     side: BorderSide(
//                       color: passwordFocusNode.hasFocus
//                           ? Colors.blue
//                           : Colors.grey.shade100,
//                       width: 2,
//                     ),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12.0,
//                       vertical: 10.0,
//                     ),
//                     child: TextField(
//                       controller: passwordController,
//                       focusNode: passwordFocusNode,
//                       style: TextStyle(fontSize: 20),
//                       decoration: InputDecoration(
//                         labelText: 'Password',
//                         labelStyle: TextStyle(fontSize: 20),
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
//                 SizedBox(height: 50),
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
//                       final success = await viewModel.login(id, password, deviceId!);
//
//                       if (success) {
//                         showSnackBar(context, 'Login Successful', isError: false);
//                         Navigator.pushReplacementNamed(context, '/dashboard');
//                       } else {
//                         showSnackBar(context, 'Invalid Credentials');
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       fixedSize: Size(250, 50),
//                       padding: EdgeInsets.symmetric(horizontal: 20),
//                       backgroundColor: Color(0xFF00559D),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8.0),
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           'Login',
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.white,
//                           ),
//                         ),
//                         SizedBox(width: 8),
//                         Icon(
//                           Icons.arrow_forward_ios,
//                           size: 20,
//                           color: Colors.white,
//                         ),
//                       ],
//                     ),
//                   ),
//                 SizedBox(height: 16),
//                 TextButton(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/forgot-password');
//                   },
//                   child: Text(
//                     'Forgot Password?',
//                     style: TextStyle(color: Colors.blue,fontSize: 18),
//                   ),
//                 ),
//                 SizedBox(height: 16),
//                 Text.rich(
//                   TextSpan(
//                     text: "Don't have an account? ",
//                     style: TextStyle(fontSize: 18),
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
