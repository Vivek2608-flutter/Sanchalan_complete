import 'dart:io';
import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../Utils/image_utils.dart';
import '../../models/SignUp_Model/depotModel.dart';
import '../../services/api_service.dart';
import '../../services/device_service.dart';

class SignUpViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // List<Depot> _depots = [];
  // List<Depot> get depots => _depots;

  List<Agency> _agencies = [];
  List<Depot> _depots = [];

  List<Agency> get agencies => _agencies;
  List<Depot> get depots => _depots;

  final ApiService _apiService = ApiService();

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String? _signupToken;
  String get signupToken => _signupToken ?? '';

  Future<void> fetchDepots(BuildContext context) async {
    _setLoading(true);

    try {
      final response = await _apiService.postRequestWithoutToken<Map<String, dynamic>>(
        'getDepots.php',
        body: {'type': 'get_depots'},
        onSuccess: (data) => data,
      );

      if (response['status'] == 'success' && response['agencies'] != null) {
        final agencyList = List<Map<String, dynamic>>.from(response['agencies']);
        _agencies = agencyList.map((json) => Agency.fromJson(json)).toList();
        _depots = _agencies.expand((agency) => agency.depots).toList();

        if (hasListeners) {
          notifyListeners(); // ✅ Safe now
        }
      } else {
        _showSnack(context, '⚠️ Failed to load agencies and depots.');
      }
    } catch (e) {
      _showSnack(context, '❌ Error fetching data: $e');
    } finally {
      _setLoading(false);
    }
  }



  String _generateToken() => const Uuid().v4();

  /// Step 1: Generate OTP
  Future<bool> generateOtp({
    required String mobileNumber,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      // final deviceId = await getDeviceId();

      final deviceId = DeviceService.deviceId;


      // 🔥 Generate token once for entire signup flow
      _signupToken ??= _generateToken();
      debugPrint("🆕 Signup Token: $_signupToken");

      final response = await _apiService.postRequestSignup<Map<String, dynamic>>(
        // 'signUpNew.php',
        'signuptesting.php',
        body: {
          'type': 'generate_otp',
          'mob_no': mobileNumber,
          'device_id': deviceId ?? '',
          'token': _signupToken,
        },
        onSuccess: (response) => response,
      );
      debugPrint('OTP Sent Response: $response');

      if (response['status'] == 'success') {
        _showSnack(context, '📩 OTP sent successfully!');
        return true;
      } else {
        _showSnack(context, '⚠️ ${response['message']}');
        return false;
      }
    } catch (e) {
      _showSnack(context, '❌ Error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Step 2: Verify OTP
  Future<bool> verifyOtp({
    required String mobileNumber,
    required String otp,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      // final deviceId = await getDeviceId();
      final deviceId = DeviceService.deviceId;

      final response = await _apiService.postRequestSignup<Map<String, dynamic>>(
        // 'signUpNew.php',
        'signuptesting.php',
        body: {
          'type': 'verify_otp',
          'mob_no': mobileNumber,
          'otp': otp,
          'device_id': deviceId ?? '',
          'token': _signupToken,
        },
        onSuccess: (data) => data,
      );

      debugPrint('OTP Verify Response: $response');

      if (response['status'] == 'success') {
        _showSnack(context, '✅ OTP verified!');
        return true;
      } else {
        _showSnack(context, '⚠️ ${response['message']}');
        return false;
      }
    } catch (e) {
      _showSnack(context, '❌ Error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Future<String?> getDeviceId() async {
  //   final deviceInfo = DeviceInfoPlugin();
  //   if (Platform.isAndroid) {
  //     final androidInfo = await deviceInfo.androidInfo;
  //     return androidInfo.id; // You can also use androidInfo.androidId
  //   } else if (Platform.isIOS) {
  //     final iosInfo = await deviceInfo.iosInfo;
  //     return iosInfo.identifierForVendor;
  //   }
  //   return null;
  // }

  Future<bool> generateEmailOtp({
    required String email,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      // final deviceId = await getDeviceId();
      final deviceId = DeviceService.deviceId;
      // 🔥 Generate token once for entire signup flow
      _signupToken ??= _generateToken();
      debugPrint("🆕 Signup Token: $_signupToken");

      final response = await _apiService.postRequestSignup<Map<String, dynamic>>(
        // 'signUpNew.php',
        'signuptesting.php',
        body: {
          'type': 'generate_email_otp',
          'email': email,
          'device_id': deviceId ?? '',
          'token': _signupToken,
        },
        onSuccess: (response) => response,
      );

      debugPrint('Email OTP Sent Response: $response');

      if (response['status'] == 'success') {
        _showSnack(context, '📩 Email OTP sent!');
        return true;
      } else {
        _showSnack(context, '⚠️ ${response['message']}');
        return false;
      }
    } catch (e) {
      _showSnack(context, '❌ Error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyEmailOtp({
    required String email,
    required String otp,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      // final deviceId = await getDeviceId();

      final deviceId = DeviceService.deviceId;

      final response = await _apiService.postRequestSignup<Map<String, dynamic>>(
        'signuptesting.php',
        // 'signUpNew.php',
        body: {
          'type': 'verify_email_otp',
          'email': email,
          'email_otp': otp,
          'device_id': deviceId ?? '',
          'token': _signupToken,
        },
        onSuccess: (data) => data,
      );
      print('$otp');
      debugPrint('Email OTP Verify Response: $response');

      if (response['status'] == 'success') {
        _showSnack(context, '✅ Email verified!');
        return true;
      } else {
        _showSnack(context, '⚠️ ${response['message']}');
        return false;
      }
    } catch (e) {
      _showSnack(context, '❌ Error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }


  /// Step 3: Register user after OTP is verified
  // Future<bool> registerUser({
  //   required BuildContext context,
  //   required Map<String, dynamic> requestBody,
  //   File? profilePhoto,
  // }) async {
  //   _setLoading(true);
  //   requestBody['type'] = 'register_user';
  //   requestBody['token'] = _generateToken();
  //
  //   List<MapEntry<String, File>> files = [];
  //   if (profilePhoto != null) {
  //     files.add(MapEntry('profile_pic', profilePhoto));
  //   }
  //
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (_) => const Center(child: CircularProgressIndicator()),
  //   );
  //
  //   bool success = false;
  //
  //   try {
  //     await _apiService.sendMultipartDataWithFiles(
  //       endpoint: 'signUp.php',
  //       token: '',
  //       requestBody: requestBody,
  //       files: files,
  //       onSuccess: (response) {
  //         debugPrint("✅ Signup success: $response");
  //         success = true;
  //       },
  //       onError: (error) {
  //         debugPrint("❌ Signup failed: $error");
  //       },
  //     );
  //   } catch (e) {
  //     debugPrint("Exception during signup: $e");
  //   } finally {
  //     Navigator.pop(context); // Dismiss loading
  //     _setLoading(false);
  //
  //     if (success) {
  //       _showSnack(context, '🎉 Signup successful!');
  //       Navigator.pop(context); // Go back
  //     } else {
  //       _showSnack(context, '⚠️ Signup failed. Try again.');
  //     }
  //   }
  //
  //   return success;
  // }
  // Future<bool> registerUser({
  //   required BuildContext context,
  //   required Map<String, dynamic> requestBody,
  //   File? profilePhoto,
  //
  // }) async {
  //   _setLoading(true);
  //   requestBody['type'] = 'register_user';
  //   final token = _generateToken();
  //   debugPrint("🔑 Generated Token: $token");
  //
  //   requestBody['type'] = 'register_user';
  //   requestBody['token'] = token; // ✅ This is crucial
  //
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (_) => const Center(child: CircularProgressIndicator()),
  //   );
  //
  //   bool success = false;
  //
  //   try {
  //     // Optional: Compress image before uploading
  //     if (profilePhoto != null) {
  //       final compressed = await compressImage(profilePhoto);
  //       if (compressed != null) {
  //         profilePhoto = compressed;
  //       }
  //     }
  //
  //     // Prepare file list
  //     final files = <MapEntry<String, File>>[];
  //     if (profilePhoto != null) {
  //       files.add(MapEntry('profile_pic', profilePhoto));
  //     }
  //
  //     // Send via API service
  //     await _apiService.sendMultipartDataWithFiles(
  //       endpoint: 'signUp.php',
  //       token: token, // Not needed here as token is already in body
  //       requestBody: requestBody,
  //       files: files,
  //       onSuccess: (response) {
  //         debugPrint("✅ Signup success: $response");
  //         success = true;
  //       },
  //       onError: (error) {
  //         debugPrint("❌ Signup failed: $error");
  //         if (error is DioException) {
  //           debugPrint("💬 Response data: ${error.response?.data}");
  //           debugPrint("💬 Response headers: ${error.response?.headers}");
  //         }
  //       },
  //     );
  //   } catch (e) {
  //     debugPrint("❌ Exception during signup: $e");
  //   } finally {
  //     Navigator.pop(context); // Dismiss loading
  //     _setLoading(false);
  //
  //     if (success) {
  //       _showSnack(context, '🎉 Signup successful!');
  //       Navigator.pop(context); // Go back
  //     } else {
  //       _showSnack(context, '⚠️ Signup failed. Try again.');
  //     }
  //   }
  //
  //   return success;
  // }

  Future<bool> registerUser({
    required BuildContext context,
    required Map<String, dynamic> requestBody,
    File? profilePhoto,
  }) async {
    _setLoading(true);
    requestBody['type'] = 'register_user';

    // final token = _generateToken();
    final token = _signupToken ?? _generateToken();
    debugPrint("🔑 Generated Token: $token");

    requestBody['token'] = token;

    // 📱 Add device ID
    // final deviceId = await getDeviceId();
    final deviceId = DeviceService.deviceId;

    if (deviceId != null) {
      requestBody['device_id'] = deviceId;
      debugPrint("📱 Device ID: $deviceId");
    }

    // Show loading spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    bool success = false;

    try {
      // Compress image if present
      if (profilePhoto != null) {
        final compressed = await compressImage(profilePhoto);
        if (compressed != null) {
          profilePhoto = compressed;
        }
      }

      // Prepare file list
      final files = <MapEntry<String, File>>[];
      if (profilePhoto != null) {
        files.add(MapEntry('profile_pic', profilePhoto));
      }

      // Send API request
      await _apiService.sendMultipartDataWithFiles(
        // endpoint: 'signUpNew.php',
        endpoint: 'signuptesting.php',
        token: token,
        requestBody: requestBody,
        files: files,
        onSuccess: (response) {
          debugPrint("✅ Signup success: $response");
          success = true;
        },
        // onError: (error) {
        //   debugPrint("❌ Signup failed: $error");
        //
        //   if (error is DioException) {
        //     final response = error.response;
        //     debugPrint("💬 DioException: ${error.message}");
        //     if (response != null && response.data != null) {
        //       debugPrint("💬 Response data: ${response.data}");
        //       debugPrint("💬 Response headers: ${response.headers}");
        //       debugPrint("💬 Status code: ${response.statusCode}");
        //     }
        //   } else {
        //     debugPrint("💬 Non-Dio error (${error.runtimeType}): $error");
        //   }
        // },
        onError: (error) {
          debugPrint("❌ Signup failed: $error");

          if (error is DioException) {
            final response = error.response;

            if (response != null && response.data != null) {
              final message = response.data['message'] ?? 'Signup failed';
              _showSnack(context, message);
            } else {
              _showSnack(context, 'Server error occurred');
            }
          } else {
            _showSnack(context, 'Unexpected error occurred');
          }
        },
      );
    } catch (e) {
      debugPrint("❌ Exception during signup: $e");
    } finally {
      Navigator.pop(context); // Dismiss the loading dialog
      _setLoading(false);

      if (success) {
        _signupToken = null;
        _showSnack(context, '🎉 Signup successful!');
        Navigator.pop(context); // Go back or to login

      } else {
        _showSnack(context, '⚠️ Signup failed. Try again.');
      }
    }

    return success;
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
