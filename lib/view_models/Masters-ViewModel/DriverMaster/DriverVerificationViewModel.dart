import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/views/Dashboard/Master-Dashboard/DriverMaster/DriverAddPage.dart';
import '../../../services/api_service.dart';
import '../../../widgets/OtpBottomSheet.dart';
import 'DriverAddViewModel.dart';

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

    // Validate input
    if (mobileNumberInput.isEmpty || aadhaarNumberInput.isEmpty) {
      _showSnackBar(context, 'Please fill all fields');
      return;
    }

    int? mobileNumber, aadhaarNumber;
    try {
      mobileNumber = int.parse(mobileNumberInput);
      aadhaarNumber = int.parse(aadhaarNumberInput);
    } catch (e) {
      _showSnackBar(context, 'Invalid Mobile or Aadhaar Number');
      return;
    }

    _setLoading(true);

    try {
      // Fetch token
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      // Make API request for OTP
      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'otpverify.php',
        body: {
          'token': token,
          'aadhar_no': aadhaarNumber,
          'mobile_no': mobileNumber,
          'id': null,
          'type': "driver",
          "subType": "generateOTP"
        },
        onSuccess: (data) => data,
      );
      print(response);

      if (response['status'] == 'success') {
        driverId = response['driver_id'];
        otpExpiryTime = '10:00'; // This could be updated dynamically from the API response if available
        final receivedOtp = response['otp'].toString();

        OtpBottomSheet.show(
          context: context,
          otpExpiryTime: otpExpiryTime!,
          receivedOtp: receivedOtp,
          onSubmit: (enteredOtp) async {
            otpController.text = enteredOtp; // Store entered OTP
            final isVerified = await submitOtp(context, enteredOtp); // Call submitOtp for verification
            Navigator.pop(context); // Close the bottom sheet
            return isVerified; // Explicitly return the verification status
          },
          onResendOtp: () {
            _showSnackBar(context, 'Resending OTP...');
            getOtp(context); // Resend OTP
          },
        );

      } else if (response['status'] == 'error') {
        _showSnackBar(context, response['message'] ?? 'An error occurred');
      } else {
        _showSnackBar(context, 'Failed to get OTP: ${response['message']}');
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

    int? otp, mobileNumber, aadhaarNumber;
    try {
      otp = int.parse(otpInput);
      mobileNumber = int.parse(mobileNumberInput);
      aadhaarNumber = int.parse(aadhaarNumberInput);
    } catch (e) {
      _showSnackBar(context, 'Invalid Mobile or Aadhaar Number');
      return false;
    }

    if (driverId == null) {
      _showSnackBar(context, 'Invalid driver ID. Please request OTP again.');
      return false;
    }

    _setLoading(true);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'otpverify.php',
        body: {
          'token': token,
          'aadhar_no': aadhaarNumber,
          'mobile_no': mobileNumber,
          'otp': otp,
          'id': driverId,
          'type': "driver",
          'subType': "verifyOTP",
        },
        onSuccess: (data) => data,
      );

      if (response['status'] == 'success') {

        print('OTP verified successfully: $response');

        print('Driver ID sent in OTP verification: $driverId');

          // Navigator.pushReplacementNamed(context, '/add-driver',arguments: {
          //   'id': driverId,
          //   'mobileNumber': mobileNumber,
          //   'aadhaarNumber': aadhaarNumber,
          // });

        Future.microtask(() {
          print("Navigating to add Driver");

          Navigator.pushReplacementNamed(
            context,
            '/add-driver',
            arguments: {
              'id': driverId,
              'mobileNumber': mobileNumber,
              'aadhaarNumber': aadhaarNumber,
            },
          );
        });

        // WidgetsBinding.instance.addPostFrameCallback((_) {
        //   Navigator.pushReplacementNamed(
        //     context,
        //     '/add-driver',
        //     arguments: {
        //       'id': driverId,
        //       'mobileNumber': mobileNumber,
        //       'aadhaarNumber': aadhaarNumber,
        //     },
        //   );
        // });



        return true; // OTP verified successfully
      } else {
        _showSnackBar(context, response['message'] ?? 'OTP verification failed');
        return false; // OTP verification failed
      }
    } catch (e) {
      _handleApiError(context, e);
      return false;
    } finally {
      _setLoading(false);
    }
  }


  /// Handles common API errors
  void _handleApiError(BuildContext context, dynamic error) {
    if (error.toString().contains("409")) {
      _showSnackBar(context, 'The mobile number or Aadhaar number is already registered.');
    } else {
      _showSnackBar(context, 'An error occurred: ${error.toString()}');
    }
  }

  /// Sets the loading state and notifies listeners
  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  /// Displays a snackbar with the given message
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
