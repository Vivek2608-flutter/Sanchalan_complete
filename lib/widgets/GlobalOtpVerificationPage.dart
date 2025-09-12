// import 'dart:async';
// import 'package:flutter/material.dart';
//
// class GlobalOtpVerificationPage {
//   static void show({
//     required BuildContext context,
//     required String otpExpiryTime,
//     required Future<bool> Function(String) onSubmit,
//     VoidCallback? onResendOtp,
//     required VoidCallback onRedirect, // Specific redirect function after OTP success
//   }) {
//     List<TextEditingController> otpControllers =
//     List.generate(6, (index) => TextEditingController());
//     List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());
//
//     ValueNotifier<int> countdownNotifier = ValueNotifier(10 * 60); // 10 minutes countdown
//
//     Timer timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
//       if (countdownNotifier.value > 0) {
//         countdownNotifier.value--;
//       } else {
//         t.cancel();
//         _showSnackBar(context, 'OTP has expired. Please request a new one.');
//       }
//     });
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             top: 16,
//             left: 24,
//             right: 24,
//             bottom: MediaQuery.of(context).viewInsets.bottom + 24,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 'Enter OTP',
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.teal,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               ValueListenableBuilder<int>( // Timer display
//                 valueListenable: countdownNotifier,
//                 builder: (context, countdown, child) {
//                   final minutes = countdown ~/ 60;
//                   final seconds = countdown % 60;
//                   return Text(
//                     'OTP expires in ${minutes}:${seconds.toString().padLeft(2, '0')} minutes',
//                     style: const TextStyle(
//                       fontSize: 16,
//                       color: Colors.red,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(height: 16),
//               // OTP Digit Boxes
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(6, (index) {
//                   return Container(
//                     width: 50,
//                     height: 55,
//                     margin: const EdgeInsets.symmetric(horizontal: 6),
//                     child: TextField(
//                       controller: otpControllers[index],
//                       focusNode: focusNodes[index],
//                       maxLength: 1,
//                       keyboardType: TextInputType.number,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//                       decoration: const InputDecoration(
//                         counterText: "",
//                         border: OutlineInputBorder(),
//                       ),
//                       onChanged: (value) {
//                         if (value.isNotEmpty && index < 5) {
//                           FocusScope.of(context).requestFocus(focusNodes[index + 1]);
//                         } else if (value.isEmpty && index > 0) {
//                           FocusScope.of(context).requestFocus(focusNodes[index - 1]);
//                         }
//                       },
//                       onSubmitted: (_) {
//                         if (index == 5) {
//                           _submitOtp(context, otpControllers, onSubmit, onRedirect);
//                         }
//                       },
//                     ),
//                   );
//                 }),
//               ),
//               const SizedBox(height: 24),
//               ElevatedButton(
//                 onPressed: () async {
//                   String otp = otpControllers.map((controller) => controller.text.trim()).join();
//                   if (otp.length == 6) {
//                     bool success = await onSubmit(otp); // Validate OTP via callback
//                     if (success) {
//                       Navigator.pop(context); // Close the bottom sheet
//                       onRedirect(); // Redirect after success
//                     } else {
//                       _showSnackBar(context, 'Invalid OTP. Please try again.');
//                     }
//                   } else {
//                     _showSnackBar(context, 'Please enter a valid 6-digit OTP');
//                   }
//                 },
//                 child: const Text('Submit OTP'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF00559D),
//                   padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
//                   textStyle: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               TextButton(
//                 onPressed: onResendOtp ??
//                         () {
//                       _showSnackBar(context, 'Resending OTP...');
//                     },
//                 child: const Text(
//                   'Resend OTP',
//                   style: TextStyle(color: Color(0xFF00559D), fontSize: 16),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     ).whenComplete(() {
//       timer.cancel(); // Cancel the timer when the bottom sheet is closed
//     });
//   }
//
//   static void _submitOtp(
//       BuildContext context,
//       List<TextEditingController> otpControllers,
//       Future<bool> Function(String) onSubmit,
//       VoidCallback onRedirect,
//       ) async {
//     String otp = otpControllers.map((controller) => controller.text.trim()).join();
//
//     if (otp.isEmpty || otp.length != 6 || !RegExp(r'^[0-9]+$').hasMatch(otp)) {
//       _showSnackBar(context, 'Please enter a valid 6-digit OTP');
//       return;
//     }
//
//     try {
//       bool success = await onSubmit(otp);
//       if (success) {
//         Navigator.pop(context); // Close the bottom sheet
//         onRedirect(); // Redirect after success
//       } else {
//         _showSnackBar(context, 'Invalid OTP. Please try again.');
//       }
//     } catch (error) {
//       _showSnackBar(context, 'Error: $error');
//     }
//   }
//
//   static void _showSnackBar(BuildContext context, String message) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
//   }
// }

import 'dart:async';
import 'package:flutter/material.dart';

import '../Utils/size_config.dart';

class GlobalOtpVerificationPage {
  static void show({
    required BuildContext context,
    required String otpExpiryTime,
    required Future<bool> Function(String) onSubmit,
    VoidCallback? onResendOtp,
    required VoidCallback onRedirect, // Specific redirect function after OTP success
  }) {
    List<TextEditingController> otpControllers = List.generate(6, (index) => TextEditingController());
    List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());

    ValueNotifier<int> countdownNotifier = ValueNotifier(10 * 60); // 10 minutes countdown

    Timer timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (countdownNotifier.value > 0) {
        countdownNotifier.value--;
      } else {
        t.cancel();
        _showSnackBar(context, 'OTP has expired. Please request a new one.');
      }
    });

    // Disable resend OTP button for 30 seconds
    bool isResendEnabled = true;
    ValueNotifier<int> resendCountdownNotifier = ValueNotifier(0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          // padding: EdgeInsets.only(
          //   top: 16,
          //   left: 24,
          //   right: 24,
          //   bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          padding: EdgeInsets.only(
            top: SizeConfig.adaptiveHeight(16.0),
            left: SizeConfig.adaptiveWidth(24.0),
            right: SizeConfig.adaptiveWidth(24.0),
            bottom: MediaQuery.of(context).viewInsets.bottom + SizeConfig.adaptiveHeight(24.0),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Enter OTP',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
              ValueListenableBuilder<int>( // Timer display
                valueListenable: countdownNotifier,
                builder: (context, countdown, child) {
                  final minutes = countdown ~/ 60;
                  final seconds = countdown % 60;
                  return Text(
                    'OTP expires in ${minutes}:${seconds.toString().padLeft(2, '0')} minutes',
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(16.0),
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
              // OTP Digit Boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (index) {
                  return Container(
                    width: SizeConfig.adaptiveWidth(50),
                    height: SizeConfig.adaptiveHeight(55),
                    margin: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(6)),
                    child: TextField(
                      controller: otpControllers[index],
                      focusNode: focusNodes[index],
                      maxLength: 1,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(22.0), fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        counterText: "",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          FocusScope.of(context).requestFocus(focusNodes[index + 1]);
                        } else if (value.isEmpty && index > 0) {
                          FocusScope.of(context).requestFocus(focusNodes[index - 1]);
                        }
                      },
                      onSubmitted: (_) {
                        if (index == 5) {
                          _submitOtp(context, otpControllers, onSubmit, onRedirect);
                        }
                      },
                    ),
                  );
                }),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(24.0)),
              ElevatedButton(
                onPressed: () async {
                  String otp = otpControllers.map((controller) => controller.text.trim()).join();
                  if (otp.length == 6) {
                    bool success = await onSubmit(otp); // Validate OTP via callback
                    if (success) {
                      Navigator.pop(context); // Close the bottom sheet
                      onRedirect(); // Redirect after success
                    } else {
                      _showSnackBar(context, 'Invalid OTP. Please try again.');
                    }
                  } else {
                    _showSnackBar(context, 'Please enter a valid 6-digit OTP');
                  }
                },
                child: const Text('Submit OTP'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00559D),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(32), vertical: SizeConfig.adaptiveHeight(14.0)),
                  textStyle: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(16.0),
                    fontWeight: FontWeight.bold,
                    //color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(24.0)),
              ValueListenableBuilder<int>(
                valueListenable: resendCountdownNotifier,
                builder: (context, resendCountdown, child) {
                  return TextButton(
                    onPressed: isResendEnabled
                        ? () async {
                      if (onResendOtp != null) {
                        onResendOtp();
                      } else {
                        _showSnackBar(context, 'Resending OTP...');
                      }
                      isResendEnabled = false;
                      resendCountdownNotifier.value = 30; // 30 seconds cooldown
                      Timer.periodic(const Duration(seconds: 1), (timer) {
                        if (resendCountdownNotifier.value > 0) {
                          resendCountdownNotifier.value--;
                        } else {
                          timer.cancel();
                          isResendEnabled = true;
                        }
                      });
                    }
                        : null,
                    child: Text(
                      resendCountdown > 0
                          ? 'Resend OTP in ${resendCountdown}s'
                          : 'Resend OTP',
                      style: TextStyle(
                        color: resendCountdown > 0 ? Colors.grey : Color(0xFF00559D),
                        fontSize: SizeConfig.adaptiveFontSize(16.0),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      timer.cancel(); // Cancel the timer when the bottom sheet is closed
    });
  }

  static void _submitOtp(
      BuildContext context,
      List<TextEditingController> otpControllers,
      Future<bool> Function(String) onSubmit,
      VoidCallback onRedirect,
      ) async {
    String otp = otpControllers.map((controller) => controller.text.trim()).join();

    if (otp.isEmpty || otp.length != 6 || !RegExp(r'^[0-9]+$').hasMatch(otp)) {
      _showSnackBar(context, 'Please enter a valid 6-digit OTP');
      return;
    }

    try {
      bool success = await onSubmit(otp);
      if (success) {
        Navigator.pop(context); // Close the bottom sheet
        onRedirect(); // Redirect after success
      } else {
        _showSnackBar(context, 'Invalid OTP. Please try again.');
      }
    } catch (error) {
      _showSnackBar(context, 'Error: $error');
    }
  }

  static void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
