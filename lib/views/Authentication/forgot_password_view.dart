// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../Utils/size_config.dart';
// import '../../view_models/Authentication/forgot_password_viewmodel.dart';
//
// class ForgotPasswordView extends StatefulWidget {
//   const ForgotPasswordView({Key? key}) : super(key: key);
//
//   @override
//   State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
// }
//
// class _ForgotPasswordViewState extends State<ForgotPasswordView> {
//
//   final TextEditingController emailController = TextEditingController();
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   void showSnackBar(String message, {bool isError = true}) {
//     ScaffoldMessenger.of(context)
//       ..clearSnackBars()
//       ..showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: isError ? Colors.red : Colors.green,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final viewModel = Provider.of<ForgotPasswordViewModel>(context);
//
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Color(0xFF2C7BE5),
//               Color(0xFF1A4FB0),
//             ],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: SafeArea(
//           child: Center(
//             child: SingleChildScrollView(
//               padding:SizeConfig.adaptivePadding(24),
//               child: Card(
//                 elevation: 12,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                       horizontal: SizeConfig.adaptiveWidth(24), vertical: SizeConfig.adaptiveHeight(30)),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//
//                         Icon(
//                           Icons.lock_reset,
//                           size: SizeConfig.adaptiveIconSize(70),
//                           color: Color(0xFF2C7BE5),
//                         ),
//
//                         SizedBox(height: SizeConfig.adaptiveHeight(20)),
//
//                         Text(
//                           "Forgot Password?",
//                           style: TextStyle(
//                             fontSize: SizeConfig.adaptiveFontSize(22),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//
//                         SizedBox(height: SizeConfig.adaptiveHeight(8)),
//
//                         Text(
//                           "Enter your registered email to receive a password reset link.",
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             fontSize: SizeConfig.adaptiveFontSize(14),
//                             color: Colors.grey,
//                           ),
//                         ),
//
//                         SizedBox(height: SizeConfig.adaptiveHeight(25)),
//
//                         TextFormField(
//                           controller: emailController,
//                           keyboardType: TextInputType.emailAddress,
//                           decoration: InputDecoration(
//                             labelText: "Email Address",
//                             prefixIcon: const Icon(Icons.email),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
//                             ),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return "Email is required";
//                             }
//                             if (!RegExp(
//                                 r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
//                                 .hasMatch(value)) {
//                               return "Enter valid email";
//                             }
//                             return null;
//                           },
//                         ),
//
//                         SizedBox(height: SizeConfig.adaptiveHeight(25)),
//
//                         SizedBox(
//                           width: double.infinity,
//                           height: SizeConfig.adaptiveHeight(50),
//                           child: ElevatedButton(
//                             style: ElevatedButton.styleFrom(
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(25)),
//                               ),
//                               backgroundColor: const Color(0xFF2C7BE5),
//                             ),
//                             onPressed: viewModel.isLoading
//                                 ? null
//                                 : () async {
//                               if (!_formKey.currentState!.validate()) {
//                                 return;
//                               }
//
//                               final success =
//                               await viewModel.sendResetLink(
//                                 emailController.text.trim(),
//                               );
//
//                               if (success) {
//                                 showSnackBar(
//                                     "Reset link sent to your Registered email",
//                                     isError: false);
//                                 Navigator.pop(context);
//                               } else {
//                                 showSnackBar(
//                                   viewModel.errorMessage.isNotEmpty
//                                       ? viewModel.errorMessage
//                                       : "Failed to send reset link",
//                                 );
//                               }
//                             },
//                             child: viewModel.isLoading
//                                 ? SizedBox(
//                               height: SizeConfig.adaptiveHeight(22),
//                               width: SizeConfig.adaptiveWidth(22),
//                               child: CircularProgressIndicator(
//                                 color: Colors.white,
//                                 strokeWidth: SizeConfig.adaptiveWidth(2),
//                               ),
//                             )
//                                 : Text(
//                               "Send Reset Link",
//                               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16),color: Colors.white,),
//                             ),
//                           ),
//                         ),
//
//                         SizedBox(height: SizeConfig.adaptiveHeight(15)),
//
//                         TextButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: const Text("Back to Login"),
//                         )
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Utils/size_config.dart';
import '../../view_models/Authentication/forgot_password_viewmodel.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {

  final TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ForgotPasswordViewModel>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2C7BE5),
              Color(0xFF1A4FB0),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:SizeConfig.adaptivePadding(24),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.adaptiveWidth(24), vertical: SizeConfig.adaptiveHeight(30)),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Icon(
                          Icons.lock_reset,
                          size: SizeConfig.adaptiveIconSize(70),
                          color: Color(0xFF2C7BE5),
                        ),

                        SizedBox(height: SizeConfig.adaptiveHeight(20)),

                        Text(
                          "Forgot Password?",
                          style: TextStyle(
                            fontSize: SizeConfig.adaptiveFontSize(22),
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: SizeConfig.adaptiveHeight(8)),

                        Text(
                          "Enter your registered email to receive a password reset link.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: SizeConfig.adaptiveFontSize(14),
                            color: Colors.grey,
                          ),
                        ),

                        SizedBox(height: SizeConfig.adaptiveHeight(25)),

                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: "Email Address",
                            prefixIcon: const Icon(Icons.email),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Email is required";
                            }
                            if (!RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
                                .hasMatch(value)) {
                              return "Enter valid email";
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: SizeConfig.adaptiveHeight(25)),

                        SizedBox(
                          width: double.infinity,
                          height: SizeConfig.adaptiveHeight(50),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(25)),
                              ),
                              backgroundColor: const Color(0xFF2C7BE5),
                            ),
                            onPressed: viewModel.isLoading
                                ? null
                                : () async {
                              if (!_formKey.currentState!.validate()) {
                                return;
                              }

                              final success =
                              await viewModel.sendResetLink(
                                emailController.text.trim(),
                              );

                              if (success) {
                                showSnackBar(
                                    "Reset link sent to your Registered email",
                                    isError: false);
                                Navigator.pop(context);
                              } else {
                                showSnackBar(
                                  viewModel.errorMessage.isNotEmpty
                                      ? viewModel.errorMessage
                                      : "Failed to send reset link",
                                );
                              }
                            },
                            child: viewModel.isLoading
                                ? SizedBox(
                              height: SizeConfig.adaptiveHeight(22),
                              width: SizeConfig.adaptiveWidth(22),
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: SizeConfig.adaptiveWidth(2),
                              ),
                            )
                                : Text(
                              "Send Reset Link",
                              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16),color: Colors.white,),
                            ),
                          ),
                        ),

                        SizedBox(height: SizeConfig.adaptiveHeight(15)),

                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Back to Login"),
                        )
                      ],
                    ),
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