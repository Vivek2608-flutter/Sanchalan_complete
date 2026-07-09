// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../Utils/size_config.dart';
// import '../../view_models/Authentication/forgot_password_viewmodel.dart';
//
// class ResetPasswordView extends StatefulWidget {
//   const ResetPasswordView({Key? key}) : super(key: key);
//
//   @override
//   State<ResetPasswordView> createState() => _ResetPasswordViewState();
// }
//
// class _ResetPasswordViewState extends State<ResetPasswordView>
//     with SingleTickerProviderStateMixin {
//
//   final _formKey = GlobalKey<FormState>();
//
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController = TextEditingController();
//
//   bool showPassword = false;
//   bool showSuccess = false;
//   double strength = 0;
//
//   String? resetToken;
//
//   late AnimationController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1200),
//     )..forward();
//
//     /// ⭐ Delay one frame to safely access arguments
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final args =
//           ModalRoute.of(context)?.settings.arguments;
//
//       if (args is String && args.isNotEmpty) {
//         setState(() {
//           resetToken = args;
//         });
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   void checkStrength(String value) {
//     double s = 0;
//
//     if (value.length >= 6) s += 0.25;
//     if (RegExp(r'[A-Z]').hasMatch(value)) s += 0.25;
//     if (RegExp(r'[0-9]').hasMatch(value)) s += 0.25;
//     if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) s += 0.25;
//
//     setState(() {
//       strength = s.clamp(0, 1);
//     });
//   }
//
//   Color strengthColor() {
//     if (strength < 0.4) return Colors.red;
//     if (strength < 0.7) return Colors.orange;
//     return Colors.green;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     // /// ✅ SAFE TOKEN EXTRACTION (ONLY ONCE)
//     // final args = ModalRoute.of(context)?.settings.arguments;
//     // final String? resetToken = args is String ? args : null;
//
//     if (resetToken == null || resetToken!.isEmpty) {
//       return Scaffold(
//         body: Center(
//           child: Text(
//             "Invalid or expired reset link",
//             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18)),
//           ),
//         ),
//       );
//     }
//
//     final viewModel = Provider.of<ForgotPasswordViewModel>(context);
//
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Color(0xFF0F172A),
//               Color(0xFF1E3A8A),
//               Color(0xFF2C7BE5),
//             ],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: SafeArea(
//           child: Center(
//             child: SingleChildScrollView(
//               padding: EdgeInsets.all(SizeConfig.adaptiveWidth(24)),
//               child: AnimatedOpacity(
//                 duration: const Duration(seconds: 1),
//                 opacity: 1,
//                 child: Container(
//                   padding: EdgeInsets.all(SizeConfig.adaptiveWidth(26)),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.96),
//                     borderRadius: BorderRadius.circular(
//                       SizeConfig.adaptiveRadius(35),
//                     ),
//                     boxShadow: const [
//                       BoxShadow(
//                         blurRadius: 40,
//                         color: Colors.black26,
//                       )
//                     ],
//                   ),
//                   child: showSuccess
//                       ? _buildSuccessView()
//                       : _buildForm(viewModel, resetToken!),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// ================= SUCCESS VIEW =================
//
//   Widget _buildSuccessView() {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(
//           Icons.check_circle,
//           size: SizeConfig.adaptiveIconSize(110),
//           color: Colors.green,
//         ),
//         SizedBox(height: SizeConfig.adaptiveHeight(20)),
//         Text(
//           "Password Updated Successfully!",
//           style: TextStyle(
//             fontSize: SizeConfig.adaptiveFontSize(26),
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         SizedBox(height: SizeConfig.adaptiveHeight(10)),
//         Text(
//           "You can now login with your new password",
//           textAlign: TextAlign.center,
//           style: TextStyle(
//             color: Colors.grey,
//             fontSize: SizeConfig.adaptiveFontSize(15),
//           ),
//         ),
//         SizedBox(height: SizeConfig.adaptiveHeight(30)),
//         ElevatedButton(
//           onPressed: () {
//             Navigator.pushNamedAndRemoveUntil(
//                 context, "/login", (route) => false);
//           },
//           child: const Text("Back to Login"),
//         )
//       ],
//     );
//   }
//
//   /// ================= FORM =================
//
//   Widget _buildForm(
//       ForgotPasswordViewModel viewModel,
//       String resetToken,
//       ) {
//
//     return Form(
//       key: _formKey,
//       child: Column(
//         children: [
//
//           Icon(
//             Icons.lock_reset,
//             size: SizeConfig.adaptiveIconSize(80),
//             color: const Color(0xFF2C7BE5),
//           ),
//
//           SizedBox(height: SizeConfig.adaptiveHeight(20)),
//
//           Text(
//             "Create New Password",
//             style: TextStyle(
//               fontSize: SizeConfig.adaptiveFontSize(26),
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//
//           SizedBox(height: SizeConfig.adaptiveHeight(25)),
//
//           /// NEW PASSWORD
//           TextFormField(
//             controller: passwordController,
//             obscureText: !showPassword,
//             onChanged: checkStrength,
//             validator: (v) {
//               if (v == null || v.isEmpty) {
//                 return "Password required";
//               }
//               if (v.length < 6) {
//                 return "Minimum 6 characters";
//               }
//               return null;
//             },
//             decoration: InputDecoration(
//               labelText: "New Password",
//               prefixIcon: const Icon(Icons.lock),
//               suffixIcon: IconButton(
//                 icon: Icon(
//                     showPassword
//                         ? Icons.visibility
//                         : Icons.visibility_off),
//                 onPressed: () {
//                   setState(() {
//                     showPassword = !showPassword;
//                   });
//                 },
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(
//                   SizeConfig.adaptiveRadius(18),
//                 ),
//               ),
//             ),
//           ),
//
//           SizedBox(height: SizeConfig.adaptiveHeight(12)),
//
//           LinearProgressIndicator(
//             value: strength,
//             minHeight: 8,
//             backgroundColor: Colors.grey.shade300,
//             color: strengthColor(),
//             borderRadius: BorderRadius.circular(20),
//           ),
//
//           SizedBox(height: SizeConfig.adaptiveHeight(20)),
//
//           /// CONFIRM PASSWORD
//           TextFormField(
//             controller: confirmPasswordController,
//             obscureText: true,
//             validator: (v) {
//               if (v != passwordController.text) {
//                 return "Passwords do not match";
//               }
//               return null;
//             },
//             decoration: InputDecoration(
//               labelText: "Confirm Password",
//               prefixIcon: const Icon(Icons.lock_outline),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(
//                   SizeConfig.adaptiveRadius(18),
//                 ),
//               ),
//             ),
//           ),
//
//           SizedBox(height: SizeConfig.adaptiveHeight(30)),
//
//           /// RESET BUTTON
//           SizedBox(
//             width: double.infinity,
//             height: SizeConfig.adaptiveHeight(55),
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF1E88E5), // 🔵 Button color
//                 foregroundColor: Colors.white,
//                 disabledBackgroundColor: Colors.grey.shade400,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 elevation: 2,
//               ),
//               onPressed: viewModel.isLoading
//                   ? null
//                   : () async {
//
//                 if (!_formKey.currentState!.validate()) return;
//
//                 final success = await viewModel.resetPassword(
//                   reset_token: resetToken!,   // ✅ correct usage
//                   password: passwordController.text,
//                 );
//                 if (!mounted) return;
//
//                 if (success) {
//
//                   setState(() => showSuccess = true);
//
//                   await Future.delayed(const Duration(seconds: 2));
//
//                   if (!mounted) return;
//
//                   Navigator.pushNamedAndRemoveUntil(
//                     context,
//                     "/login",
//                         (route) => false,
//                   );
//
//                 } else {
//
//                   // ScaffoldMessenger.of(context).showSnackBar(
//                   //   const SnackBar(
//                   //     content: Text("Reset password failed!"),
//                   //     backgroundColor: Colors.red,
//                   //   ),
//                   // );
//
//                   /// Show API error message
//                   final message = viewModel.errorMessage.isNotEmpty
//                       ? viewModel.errorMessage
//                       : "Reset password failed";
//
//                   // ScaffoldMessenger.of(context).clearSnackBars();
//
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text(message),
//                       backgroundColor: Colors.red,
//                       behavior: SnackBarBehavior.floating,
//                       duration: const Duration(seconds: 3),
//                     ),
//                   );
//                 }
//               },
//               child: viewModel.isLoading
//                   ? const CircularProgressIndicator(
//                 color: Colors.white,
//               )
//                   : Text(
//                 "Reset Password",
//                 style: TextStyle(
//                   fontSize: SizeConfig.adaptiveFontSize(18),
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Utils/size_config.dart';
import '../../view_models/Authentication/forgot_password_viewmodel.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({Key? key}) : super(key: key);

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView>
    with SingleTickerProviderStateMixin {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool showPassword = false;
  bool showSuccess = false;
  double strength = 0;

  String? resetToken;

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    /// ⭐ Delay one frame to safely access arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments;

      if (args is String && args.isNotEmpty) {
        setState(() {
          resetToken = args;
        });
      }
    });
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void checkStrength(String value) {
    double s = 0;

    if (value.length >= 6) s += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(value)) s += 0.25;
    if (RegExp(r'[0-9]').hasMatch(value)) s += 0.25;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) s += 0.25;

    setState(() {
      strength = s.clamp(0, 1);
    });
  }

  Color strengthColor() {
    if (strength < 0.4) return Colors.red;
    if (strength < 0.7) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {

    // /// ✅ SAFE TOKEN EXTRACTION (ONLY ONCE)
    // final args = ModalRoute.of(context)?.settings.arguments;
    // final String? resetToken = args is String ? args : null;

    if (resetToken == null || resetToken!.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            "Invalid or expired reset link",
            style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18)),
          ),
        ),
      );
    }

    final viewModel = Provider.of<ForgotPasswordViewModel>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E3A8A),
              Color(0xFF2C7BE5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(SizeConfig.adaptiveWidth(24)),
              child: AnimatedOpacity(
                duration: const Duration(seconds: 1),
                opacity: 1,
                child: Container(
                  padding: EdgeInsets.all(SizeConfig.adaptiveWidth(26)),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.96),
                    borderRadius: BorderRadius.circular(
                      SizeConfig.adaptiveRadius(35),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 40,
                        color: Colors.black26,
                      )
                    ],
                  ),
                  child: showSuccess
                      ? _buildSuccessView()
                      : _buildForm(viewModel, resetToken!),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ================= SUCCESS VIEW =================

  Widget _buildSuccessView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle,
          size: SizeConfig.adaptiveIconSize(110),
          color: Colors.green,
        ),
        SizedBox(height: SizeConfig.adaptiveHeight(20)),
        Text(
          "Password Updated Successfully!",
          style: TextStyle(
            fontSize: SizeConfig.adaptiveFontSize(26),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: SizeConfig.adaptiveHeight(10)),
        Text(
          "You can now login with your new password",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey,
            fontSize: SizeConfig.adaptiveFontSize(15),
          ),
        ),
        SizedBox(height: SizeConfig.adaptiveHeight(30)),
        ElevatedButton(
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
                context, "/login", (route) => false);
          },
          child: const Text("Back to Login"),
        )
      ],
    );
  }

  /// ================= FORM =================

  Widget _buildForm(
      ForgotPasswordViewModel viewModel,
      String resetToken,
      ) {

    return Form(
      key: _formKey,
      child: Column(
        children: [

          Icon(
            Icons.lock_reset,
            size: SizeConfig.adaptiveIconSize(80),
            color: const Color(0xFF2C7BE5),
          ),

          SizedBox(height: SizeConfig.adaptiveHeight(20)),

          Text(
            "Create New Password",
            style: TextStyle(
              fontSize: SizeConfig.adaptiveFontSize(26),
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: SizeConfig.adaptiveHeight(25)),

          /// NEW PASSWORD
          TextFormField(
            controller: passwordController,
            obscureText: !showPassword,
            onChanged: checkStrength,
            validator: (v) {
              if (v == null || v.isEmpty) {
                return "Password required";
              }
              if (v.length < 6) {
                return "Minimum 6 characters";
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: "New Password",
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                    showPassword
                        ? Icons.visibility
                        : Icons.visibility_off),
                onPressed: () {
                  setState(() {
                    showPassword = !showPassword;
                  });
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  SizeConfig.adaptiveRadius(18),
                ),
              ),
            ),
          ),

          SizedBox(height: SizeConfig.adaptiveHeight(12)),

          LinearProgressIndicator(
            value: strength,
            minHeight: 8,
            backgroundColor: Colors.grey.shade300,
            color: strengthColor(),
            borderRadius: BorderRadius.circular(20),
          ),

          SizedBox(height: SizeConfig.adaptiveHeight(20)),

          /// CONFIRM PASSWORD
          TextFormField(
            controller: confirmPasswordController,
            obscureText: true,
            validator: (v) {
              if (v != passwordController.text) {
                return "Passwords do not match";
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: "Confirm Password",
              prefixIcon: const Icon(Icons.lock_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  SizeConfig.adaptiveRadius(18),
                ),
              ),
            ),
          ),

          SizedBox(height: SizeConfig.adaptiveHeight(30)),

          /// RESET BUTTON
          SizedBox(
            width: double.infinity,
            height: SizeConfig.adaptiveHeight(55),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5), // 🔵 Button color
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              onPressed: viewModel.isLoading
                  ? null
                  : () async {

                if (!_formKey.currentState!.validate()) return;

                final success = await viewModel.resetPassword(
                  reset_token: resetToken!,   // ✅ correct usage
                  password: passwordController.text,
                );
                if (!mounted) return;

                if (success) {

                  setState(() => showSuccess = true);

                  await Future.delayed(const Duration(seconds: 2));

                  if (!mounted) return;

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    "/login",
                        (route) => false,
                  );

                } else {

                  // ScaffoldMessenger.of(context).showSnackBar(
                  //   const SnackBar(
                  //     content: Text("Reset password failed!"),
                  //     backgroundColor: Colors.red,
                  //   ),
                  // );

                  /// Show API error message
                  final message = viewModel.errorMessage.isNotEmpty
                      ? viewModel.errorMessage
                      : "Reset password failed";

                  // ScaffoldMessenger.of(context).clearSnackBars();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(message),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              },
              child: viewModel.isLoading
                  ? const CircularProgressIndicator(
                color: Colors.white,
              )
                  : Text(
                "Reset Password",
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(18),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}