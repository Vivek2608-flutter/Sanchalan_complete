import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/Dashboard/Masters_Model/DriverModel.dart';
import '../../../services/api_service.dart';
import '../../../widgets/OtpBottomSheet.dart';
import 'DriverViewModel.dart';

class NewDriverVerificationViewModel with ChangeNotifier {
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController aadhaarNumberController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  String? otpExpiryTime;
  int? _driverId;  // Private variable to store driverId

  // Getter for driverId
  int? get driverId => _driverId;

  // Setter for driverId
  void setDriverId(int driverId) {
    _driverId = driverId;
    notifyListeners(); // Notify listeners to update the UI
  }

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
      // final response = await ApiService().postRequest<Map<String, dynamic>>(
      final responseRaw = await ApiService().postRequest(
        'otpverify.php',
        body: {
          'token': token,
          'aadhar_no': aadhaarNumber,
          'mobile_no': mobileNumber,
          'id': _driverId, // Use _driverId here
          'type': "driver",
          "subType": "generateOTP"
        },
        onSuccess: (data) => data,
      );
      // print(_driverId);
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

      if (response == null) {
        _showSnackBar(context, 'No response from server. Please try again.');
        return;
      }

      print('OTP generation response: $response');

      if (response['status'] == 'success') {
        _driverId = response['driver_id'];  // Set the driver ID from the API response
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

    if (_driverId == null) {
      _showSnackBar(context, 'Invalid driver ID. Please request OTP again.');
      return false;
    }

    _setLoading(true);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      // final response = await ApiService().postRequest<Map<String, dynamic>>(
      final responseRaw = await ApiService().postRequest(
        'otpverify.php',
        body: {
          'token': token,
          'aadhar_no': aadhaarNumber,
          'mobile_no': mobileNumber,
          'otp': otp,
          'id': _driverId, // Use _driverId here
          'type': "driver",
          'subType': "verifyOTP",
        },
        onSuccess: (data) => data,

      );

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


      if (response['status'] == 'success') {
        // Set driverId only after successful OTP verification
        final driverIdFromApi = response['driver_id'];
        if (driverIdFromApi == null) {
          _showSnackBar(context, 'Driver ID not returned by API');
          return false;
        }
        _driverId = driverIdFromApi;
        notifyListeners();

        // Parse driver object
        final updatedDriver = Driver.fromResponse(response);

        // Update DriverViewModel
        final driverViewModel = Provider.of<DriverViewModel>(context, listen: false);
        // driverViewModel.selectedDriver = updatedDriver;

        // Navigate to driver page
        Future.delayed(const Duration(milliseconds: 300), () async {
          Navigator.pushReplacementNamed(context, '/driver', arguments: {
            'mobileNumber': mobileNumber.toString(),
            'aadhaarNumber': aadhaarNumber.toString(),
          });
          await driverViewModel.performRefresh();
        });

        Navigator.pop(context, updatedDriver);
        _showSnackBar(context, response['message']);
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

  /// Handles common API errors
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
