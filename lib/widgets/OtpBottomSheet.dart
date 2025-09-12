import 'dart:async';
import 'package:flutter/material.dart';

import '../Utils/size_config.dart';

class OtpBottomSheet {
  static void show({
    required BuildContext context,
    required String otpExpiryTime,
    required Future<bool> Function(String) onSubmit,
    VoidCallback? onResendOtp,
    VoidCallback? onRedirect,
    String? receivedOtp,
  }) {
    List<TextEditingController> otpControllers =
    List.generate(6, (index) => TextEditingController());
    List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());

    ValueNotifier<int> countdownNotifier = ValueNotifier(10 * 60); // 10 minutes countdown
    ValueNotifier<bool> isOtpComplete = ValueNotifier(false);

    Timer timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (countdownNotifier.value > 0) {
        countdownNotifier.value--;
      } else {
        t.cancel();
        _showSnackBar(context, 'OTP has expired. Please request a new one.');
      }
    });

    if (receivedOtp != null && receivedOtp.length == 6) {
      for (int i = 0; i < 6; i++) {
        otpControllers[i].text = receivedOtp[i];
      }
      isOtpComplete.value = true; // Enable submit button
    }
    void updateOtpStatus() {
      String otp = otpControllers.map((controller) => controller.text.trim()).join();
      isOtpComplete.value = otp.length == 6 && RegExp(r'^[0-9]+$').hasMatch(otp);
    }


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
          // ),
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
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(20.0),
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
              ValueListenableBuilder<int>(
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
              // SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
              // // OTP Digit Boxes
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: List.generate(6, (index) {
              //     return Container(
              //       width: SizeConfig.adaptiveWidth(50),
              //       height: SizeConfig.adaptiveHeight(55),
              //       margin: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(6)),
              //       child: TextField(
              //         controller: otpControllers[index],
              //         focusNode: focusNodes[index],
              //         maxLength: 1,
              //         keyboardType: TextInputType.number,
              //         textAlign: TextAlign.center,
              //         style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18.0), fontWeight: FontWeight.bold),
              //         decoration: const InputDecoration(
              //           counterText: "",
              //           border: OutlineInputBorder(),
              //         ),
              //         onChanged: (value) {
              //           if (value.isNotEmpty && index < 5) {
              //             FocusScope.of(context).requestFocus(focusNodes[index + 1]);
              //           } else if (value.isEmpty && index > 0) {
              //             FocusScope.of(context).requestFocus(focusNodes[index - 1]);
              //           }
              //         },
              //         onSubmitted: (_) {
              //           if (index == 5) {
              //             _submitOtp(context, otpControllers, onSubmit, onRedirect);
              //           }
              //         },
              //       ),
              //     );
              //   }),
              // ),
              SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
              LayoutBuilder(
                builder: (context, constraints) {
                  // Calculate box width dynamically with proper spacing
                  double totalSpacing = SizeConfig.adaptiveWidth(6) * 5; // Space between boxes
                  double boxWidth = (constraints.maxWidth - totalSpacing) / 6;

                  // Ensure the boxes don’t get too small
                  boxWidth = boxWidth.clamp(35, 50);

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Ensure even spacing
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: boxWidth,
                        height: SizeConfig.adaptiveHeight(50),
                        child: TextField(
                          controller: otpControllers[index],
                          focusNode: focusNodes[index],
                          maxLength: 1,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: SizeConfig.adaptiveFontSize(20.0),
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            counterText: "",
                            contentPadding: EdgeInsets.zero,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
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
                  );
                },
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(24.0)),
              ElevatedButton(
                onPressed: () async {
                  String otp = otpControllers.map((controller) => controller.text.trim()).join();
                  if (otp.length == 6) {
                    bool success = await onSubmit(otp); // Validate OTP via callback
                    if (success) {
                      Navigator.pop(context); // Close the bottom sheet

                      if (onRedirect != null) {
                        onRedirect(); // Redirect after success
                      }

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
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(24.0)),
              TextButton(
                onPressed: onResendOtp ??
                        () {
                      _showSnackBar(context, 'Resending OTP...');
                    },
                child: Text(
                  'Resend OTP',
                  style: TextStyle(color: Color(0xFF00559D), fontSize: SizeConfig.adaptiveFontSize(16.0)),
                ),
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
      VoidCallback? onRedirect,
      ) async {
    String otp = otpControllers.map((controller) => controller.text.trim()).join();
    // isOtpComplete.value = otp.length == 6 && RegExp(r'^[0-9]+$').hasMatch(otp);

    if (otp.isEmpty || otp.length != 6 || !RegExp(r'^[0-9]+$').hasMatch(otp)) {
      _showSnackBar(context, 'Please enter a valid 6-digit OTP');
      return;
    }

    try {
      bool success = await onSubmit(otp);
      if (success) {
        Navigator.pop(context); // Close the bottom sheet
        if (onRedirect != null) {
          onRedirect(); // Redirect after success
        }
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
