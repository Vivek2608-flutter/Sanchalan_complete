import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:qtloads_bms/view_models/Masters-ViewModel/ConductorMaster/ConductorViewModel.dart';
import '../../../models/Dashboard/Masters_Model/ConductorModel.dart';
import '../../../services/api_service.dart';
import '../../../widgets/OtpBottomSheet.dart';
import 'ConductorViewModel.dart';

class NewConductorVerificationViewModel with ChangeNotifier {
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController aadhaarNumberController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  String? otpExpiryTime;
  int? _conductorId;
  int? _conductorIds;

  int? get conductorId => _conductorId;

  void setConductorId(int conductorId) {
    _conductorId = conductorId;
    notifyListeners();
  }
  void setConductorIds(int conductorIds) {
    _conductorIds = conductorIds;
    notifyListeners();
  }

  Future<void> getOtp(BuildContext context) async {
    final mobileNumberInput = mobileNumberController.text.trim();
    final aadhaarNumberInput = aadhaarNumberController.text.trim();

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
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      // **PRINTING DEBUG INFORMATION**
      print('Sending OTP Request with:');
      print('Token: $token');
      print('Conductor ID: $_conductorId');
      print('Mobile Number: $mobileNumber');
      print('Aadhaar Number: $aadhaarNumber');

      final requestBody = {
        'token': token,
        'aadhar_no': aadhaarNumber,
        'mobile_no': mobileNumber,
        'id': _conductorId,
        'type': "conductor",
        "subType": "generateOTP"
      };

      print('Request Body: $requestBody');

      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'otpverify.php',
        body: requestBody,

        onSuccess: (data) => data,
      );

      print('printing conductor Id: $_conductorId');
      print(response);

      if (response['status'] == 'success') {
        _conductorIds = response['verify_id'];
        otpExpiryTime = '10:00';
        // final receivedOtp = response['otp']as String?;
        final receivedOtp = response['otp'].toString();
        print('response id:$_conductorId');

        print("Opening OTP Bottom Sheet...");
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
          //receivedOtp: receivedOtp,
        );
      } else {
        _showSnackBar(context, response['message'] ?? 'An error occurred');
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

    int? otp, mobileNumber, aadhaarNumber;
    try {
      otp = int.parse(otpInput);
      mobileNumber = int.parse(mobileNumberInput);
      aadhaarNumber = int.parse(aadhaarNumberInput);
    } catch (e) {
      _showSnackBar(context, 'Invalid Mobile or Aadhaar Number');
      return false;
    }

    if (_conductorIds == null) {
      _showSnackBar(context, 'Invalid conductor ID. Please request OTP again.');
      return false;
    }

    _setLoading(true);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final requestBody = {
        'token': token,
        'aadhar_no': aadhaarNumber,
        'mobile_no': mobileNumber,
        'otp': otp,
        'id': _conductorIds,
        'type': "conductor",
        'subType': "verifyOTP",
      };

      print('before passing to api body data: $requestBody');

      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'otpverify.php',

        body: requestBody,
        // body: {
        //   'token': token,
        //   'aadhar_no': aadhaarNumber,
        //   'mobile_no': mobileNumber,
        //   'otp': otp,
        //   'id': _conductorId,
        //   'type': "conductor",
        //   'subType': "verifyOTP",
        // },
        onSuccess: (data) => data,
      );
      print('printing body: $requestBody');

      if (response['status'] == 'success') {
        print('OTP verified successfully: $response');

        print('Response before parsing: $response');
        print('Data types in response:');
        response.forEach((key, value) {
          print('$key: ${value.runtimeType}');

        });


        final updatedConductor = Conductor.fromResponse(response);

        final conductorViewModel = Provider.of<ConductorViewModel>(context, listen: false);

        Future.delayed(const Duration(milliseconds: 300), () async {
          Navigator.pushReplacementNamed(context, '/conductor', arguments: {
            'mobileNumber': mobileNumber,
            'aadhaarNumber': aadhaarNumber,
          });
          await conductorViewModel.performRefresh();
        });
        Navigator.pop(context, updatedConductor);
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
