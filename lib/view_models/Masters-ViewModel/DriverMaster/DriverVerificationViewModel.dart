// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:qtloads_sanchalan/views/Dashboard/Master-Dashboard/DriverMaster/DriverAddPage.dart';
// import '../../../services/api_service.dart';
// import '../../../widgets/OtpBottomSheet.dart';
// import 'DriverAddViewModel.dart';
//
// class DriverVerificationViewModel with ChangeNotifier {
//   final TextEditingController mobileNumberController = TextEditingController();
//   final TextEditingController aadhaarNumberController = TextEditingController();
//   final TextEditingController otpController = TextEditingController();
//
//   bool isLoading = false;
//   String? otpExpiryTime;
//   int? driverId;
//
//   /// Fetches OTP for the provided mobile number and Aadhaar number
//   Future<void> getOtp(BuildContext context) async {
//     final mobileNumberInput = mobileNumberController.text.trim();
//     final aadhaarNumberInput = aadhaarNumberController.text.trim();
//
//     // Validate input
//     if (mobileNumberInput.isEmpty || aadhaarNumberInput.isEmpty) {
//       _showSnackBar(context, 'Please fill all fields');
//       return;
//     }
//
//     int? mobileNumber, aadhaarNumber;
//     try {
//       mobileNumber = int.parse(mobileNumberInput);
//       aadhaarNumber = int.parse(aadhaarNumberInput);
//     } catch (e) {
//       _showSnackBar(context, 'Invalid Mobile or Aadhaar Number');
//       return;
//     }
//
//     _setLoading(true);
//
//     try {
//       // Fetch token
//       final token = await ApiService().getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('No token available. Please log in again.');
//       }
//
//       // Make API request for OTP
//       final response = await ApiService().postRequest<Map<String, dynamic>>(
//         'otpverify.php',
//         body: {
//           'token': token,
//           'aadhar_no': aadhaarNumber,
//           'mobile_no': mobileNumber,
//           'id': null,
//           'type': "driver",
//           "subType": "generateOTP"
//         },
//         onSuccess: (data) => data,
//       );
//       print(response);
//
//       if (response['status'] == 'success') {
//         driverId = response['driver_id'];
//         otpExpiryTime = '10:00'; // This could be updated dynamically from the API response if available
//         final receivedOtp = response['otp'].toString();
//
//         OtpBottomSheet.show(
//           context: context,
//           otpExpiryTime: otpExpiryTime!,
//           receivedOtp: receivedOtp,
//           onSubmit: (enteredOtp) async {
//             otpController.text = enteredOtp; // Store entered OTP
//             final isVerified = await submitOtp(context, enteredOtp); // Call submitOtp for verification
//             Navigator.pop(context); // Close the bottom sheet
//             return isVerified; // Explicitly return the verification status
//           },
//           onResendOtp: () {
//             _showSnackBar(context, 'Resending OTP...');
//             getOtp(context); // Resend OTP
//           },
//         );
//
//       } else if (response['status'] == 'error') {
//         _showSnackBar(context, response['message'] ?? 'An error occurred');
//       } else {
//         _showSnackBar(context, 'Failed to get OTP: ${response['message']}');
//       }
//     } catch (e) {
//       _handleApiError(context, e);
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   /// Submits the OTP entered by the user for verification
//
//   Future<bool> submitOtp(BuildContext context, String otpInput) async {
//     final mobileNumberInput = mobileNumberController.text.trim();
//     final aadhaarNumberInput = aadhaarNumberController.text.trim();
//
//     if (otpInput.isEmpty || otpInput.length != 6) {
//       _showSnackBar(context, 'Please enter a valid 6-digit OTP');
//       return false;
//     }
//
//     int? otp, mobileNumber, aadhaarNumber;
//     try {
//       otp = int.parse(otpInput);
//       mobileNumber = int.parse(mobileNumberInput);
//       aadhaarNumber = int.parse(aadhaarNumberInput);
//     } catch (e) {
//       _showSnackBar(context, 'Invalid Mobile or Aadhaar Number');
//       return false;
//     }
//
//     if (driverId == null) {
//       _showSnackBar(context, 'Invalid driver ID. Please request OTP again.');
//       return false;
//     }
//
//     _setLoading(true);
//
//     try {
//       final token = await ApiService().getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('No token available. Please log in again.');
//       }
//
//       final response = await ApiService().postRequest<Map<String, dynamic>>(
//         'otpverify.php',
//         body: {
//           'token': token,
//           'aadhar_no': aadhaarNumber,
//           'mobile_no': mobileNumber,
//           'otp': otp,
//           'id': driverId,
//           'type': "driver",
//           'subType': "verifyOTP",
//         },
//         onSuccess: (data) => data,
//       );
//
//       if (response['status'] == 'success') {
//
//         print('OTP verified successfully: $response');
//
//         print('Driver ID sent in OTP verification: $driverId');
//
//           // Navigator.pushReplacementNamed(context, '/add-driver',arguments: {
//           //   'id': driverId,
//           //   'mobileNumber': mobileNumber,
//           //   'aadhaarNumber': aadhaarNumber,
//           // });
//
//         Future.microtask(() {
//           print("Navigating to add Driver");
//
//           Navigator.pushReplacementNamed(
//             context,
//             '/add-driver',
//             arguments: {
//               'id': driverId,
//               'mobileNumber': mobileNumber,
//               'aadhaarNumber': aadhaarNumber,
//             },
//           );
//         });
//
//         // WidgetsBinding.instance.addPostFrameCallback((_) {
//         //   Navigator.pushReplacementNamed(
//         //     context,
//         //     '/add-driver',
//         //     arguments: {
//         //       'id': driverId,
//         //       'mobileNumber': mobileNumber,
//         //       'aadhaarNumber': aadhaarNumber,
//         //     },
//         //   );
//         // });
//
//
//
//         return true; // OTP verified successfully
//       } else {
//         _showSnackBar(context, response['message'] ?? 'OTP verification failed');
//         return false; // OTP verification failed
//       }
//     } catch (e) {
//       _handleApiError(context, e);
//       return false;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//
//   /// Handles common API errors
//   void _handleApiError(BuildContext context, dynamic error) {
//     if (error.toString().contains("409")) {
//       _showSnackBar(context, 'The mobile number or Aadhaar number is already registered.');
//     } else {
//       _showSnackBar(context, 'An error occurred: ${error.toString()}');
//     }
//   }
//
//   /// Sets the loading state and notifies listeners
//   void _setLoading(bool value) {
//     isLoading = value;
//     notifyListeners();
//   }
//
//   /// Displays a snackbar with the given message
//   void _showSnackBar(BuildContext context, String message) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
//   }
// }


import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/api_service.dart';
import '../../../widgets/OtpBottomSheet.dart';

class DriverVerificationViewModel with ChangeNotifier {
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController aadhaarNumberController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  String? otpExpiryTime;
  int? driverId;

  /// Fetches OTP for the provided mobile number and Aadhaar number
  Future<void> getOtp(BuildContext context) async {
    final mobileNumberInput = mobileNumberController.text.trim();
    final aadhaarNumberInput = aadhaarNumberController.text.trim();

    if (mobileNumberInput.isEmpty || aadhaarNumberInput.isEmpty) {
      _showSnackBar(context, 'Please fill all fields');
      return;
    }

    _setLoading(true);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final responseRaw = await ApiService().postRequest(
        'otpverify.php',
        body: {
          'token': token,
          'aadhar_no': aadhaarNumberInput,
          'mobile_no': mobileNumberInput,
          'type': "driver",
          "subType": "generateOTP"
        },
        onSuccess: (data) => data,
      );

      print('OTP generation response: $responseRaw');

      // ✅ Dio-safe handling
      if (responseRaw is String) {
        _showSnackBar(context, responseRaw);
        return;
      }

      if (responseRaw is! Map<String, dynamic>) {
        _showSnackBar(context, 'Unexpected server response');
        return;
      }

      final response = responseRaw;

      // final response = responseRaw as Map<String, dynamic>?;

      if (response == null) {
        _showSnackBar(context, 'No response from server. Please try again.');
        return;
      }

      print('OTP generation response: $response');

      if (response['status'] == 'success') {
        otpExpiryTime = '10:00'; // Optional, or use response value if available
        final receivedOtp = response['otp']?.toString() ?? '';

        // driverId is only returned after OTP verification, not here
        // driverId = null;

        OtpBottomSheet.show(
          context: context,
          otpExpiryTime: otpExpiryTime!,
          receivedOtp: receivedOtp,
          onSubmit: (enteredOtp) async {
            otpController.text = enteredOtp;
            final isVerified = await submitOtp(context, enteredOtp);
            Navigator.pop(context);
            return isVerified;
          },
          onResendOtp: () {
            _showSnackBar(context, 'Resending OTP...');
            getOtp(context);
          },
        );
      } else {
        _showSnackBar(context, response['message'] ?? 'Failed to get OTP');
      }
    } catch (e) {
      _handleApiError(context, e);
    } finally {
      _setLoading(false);
    }
  }

  /// Submits the OTP entered by the user for verification
  Future<bool> submitOtp(BuildContext context, String otpInput) async {
    final mobileNumberInput = mobileNumberController.text.trim();
    final aadhaarNumberInput = aadhaarNumberController.text.trim();

    if (otpInput.isEmpty || otpInput.length != 6) {
      _showSnackBar(context, 'Please enter a valid 6-digit OTP');
      return false;
    }

    // Convert OTP to integer
    final otpNumber = int.tryParse(otpInput.trim());
    if (otpNumber == null) {
      _showSnackBar(context, 'Invalid OTP format');
      return false;
    }

    _setLoading(true);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      // Prepare request body
      final requestBody = {
        'token': token,
        'aadhar_no': aadhaarNumberInput,
        'mobile_no': mobileNumberInput,
        'otp': otpNumber, // Send as int
        'type': "driver",
        'subType': "verifyOTP",
      };

      // Print the request body for debugging
      print('🔹 OTP verification request body: $requestBody');

      final responseRaw = await ApiService().postRequest(
        'otpverify.php',
        body: requestBody,
        onSuccess: (data) => data,
      );

      // Safely cast the response
      // final response = responseRaw is Map<String, dynamic> ? responseRaw : null;

      // ✅ Dio-safe
      if (responseRaw is String) {
        _showSnackBar(context, responseRaw);
        return false;
      }

      if (responseRaw is! Map<String, dynamic>) {
        _showSnackBar(context, 'Unexpected server response');
        return false;
      }

      final response = responseRaw;

      // Print the full API response
      print('🔹 OTP verification response: $responseRaw');

      if (response == null) {
        _showSnackBar(context, 'No response from server. Please try again.');
        return false;
      }

      if (response['status'] == 'success') {
        // driverId = response['driver_id'];
        notifyListeners();

        // Navigate to Add Driver page
        Future.microtask(() {
          Navigator.pushReplacementNamed(
            context,
            '/add-driver',
            arguments: {
              // 'id': driverId,
              'mobileNumber': mobileNumberInput,
              'aadhaarNumber': aadhaarNumberInput,
            },
          );
        });

        _showSnackBar(context, response['message'] ?? 'OTP verified successfully');
        return true;
      } else {
        _showSnackBar(context, response['message'] ?? 'OTP verification failed');
        return false;
      }
    } catch (e, st) {
      // Print the exact exception and stack trace
      print('❌ Exception during OTP verification: $e');
      print('📝 Stack trace: $st');
      _handleApiError(context, e);
      return false;
    } finally {
      _setLoading(false);
    }
  }


  // void _handleApiError(BuildContext context, dynamic error) {
  //   if (error.toString().contains("409")) {
  //     _showSnackBar(context, 'The mobile number or Aadhaar number is already registered.');
  //   } else {
  //     _showSnackBar(context, 'An error occurred: ${error.toString()}');
  //   }
  // }
  void _handleApiError(BuildContext context, dynamic error) {
    final message = error
        .toString()
        .replaceFirst('Exception:', '')
        .trim();

    _showSnackBar(context, message.isEmpty ? 'Something went wrong' : message);
  }


  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
