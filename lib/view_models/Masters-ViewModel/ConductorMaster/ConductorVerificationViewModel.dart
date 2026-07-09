import 'dart:async';
import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../widgets/OtpBottomSheet.dart';

class ConductorVerificationViewModel with ChangeNotifier {
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController aadhaarNumberController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  String? otpExpiryTime;
  // int? conductorId;

  /// Fetches OTP for the provided mobile number and Aadhaar number
  Future<void> getOtp(BuildContext context) async {
    final mobileNumberInput = mobileNumberController.text.trim();
    final aadhaarNumberInput = aadhaarNumberController.text.trim();

    if (mobileNumberInput.isEmpty || aadhaarNumberInput.isEmpty) {
      _showSnackBar(context, 'Please fill all fields');
      return;
    }

    // int? mobileNumber, aadhaarNumber;
    // try {
    //   mobileNumber = int.parse(mobileNumberInput);
    //   aadhaarNumber = int.parse(aadhaarNumberInput);
    // } catch (e) {
    //   _showSnackBar(context, 'Invalid Mobile or Aadhaar Number');
    //   return;
    // }

    _setLoading(true);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final responseRaw = await ApiService().postRequest(
      // final response = await ApiService().postRequest<Map<String, dynamic>>(
        'otpverify.php',
        body: {
          'token': token,
          'aadhar_no': aadhaarNumberInput,
          'mobile_no': mobileNumberInput,
          'type': "conductor",
          "subType": "generateOTP"
        },
        onSuccess: (data) => data,
      );

      // print(response);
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

      if (response['status'] == 'success') {
        // conductorId = response['verify_id'];
        otpExpiryTime = '10:00';
        final receivedOtp = response['otp'].toString();

        // print('saved:$conductorId');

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

  Future<bool> submitOtp(BuildContext context, String otpInput) async {
    final mobileNumberInput = mobileNumberController.text.trim();
    final aadhaarNumberInput = aadhaarNumberController.text.trim();

    if (otpInput.isEmpty || otpInput.length != 6) {
      _showSnackBar(context, 'Please enter a valid 6-digit OTP');
      return false;
    }

    // int? otp, mobileNumber, aadhaarNumber;
    // try {
    //   otp = int.parse(otpInput);
    //   mobileNumber = int.parse(mobileNumberInput);
    //   aadhaarNumber = int.parse(aadhaarNumberInput);
    // } catch (e) {
    //   _showSnackBar(context, 'Invalid Mobile or Aadhaar Number');
    //   return false;
    // }
    //
    // if (conductorId == null) {
    //   _showSnackBar(context, 'Invalid conductor ID. Please request OTP again.');
    //   return false;
    // }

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

      final responseRaw = await ApiService().postRequest(
        'otpverify.php',
        body: {
          'token': token,
          'aadhar_no': aadhaarNumberInput,
          'mobile_no': mobileNumberInput,
          'otp': otpNumber,
          // 'id': conductorId,
          'type': "conductor",
          'subType': "verifyOTP",
        },
        onSuccess: (data) => data,
      );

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
      // print('🔹 OTP verification response: $responseRaw');

      // Print the full API response
      print('🔹 OTP verification response: $responseRaw');

      if (response == null) {
        _showSnackBar(context, 'No response from server. Please try again.');
        return false;
      }

      if (response['status'] == 'success') {

        print('OTP verified successfully: $response');

        // print('Conductor ID sent in OTP verification: $conductorId');

        // Future.delayed(const Duration(milliseconds: 300), () {
        //   print("Navigating to add conductor");
        //   Navigator.pushReplacementNamed(context, '/add-conductor', arguments: {
        //     'id':conductorId,
        //     'mobileNumber': mobileNumber,
        //     'aadhaarNumber': aadhaarNumber,
        //   });
        // });

        Future.microtask(() {
          print("Navigating to add Conductor");

          Navigator.pushReplacementNamed(
            context,
            '/add-conductor',
            arguments: {
              // 'id': conductorId,
              'mobileNumber': mobileNumberInput,
              'aadhaarNumber': aadhaarNumberInput,
            },
          );
        });


        return true;
      } else {
        _showSnackBar(context, response['message'] ?? 'OTP verification failed');
        return false;
      }
    } catch (e) {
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
