//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../services/authentication_service_new.dart';
// import '../../services/navigation_service.dart'; // FIX #2: global navigatorKey use karne ke liye
//
// class LoginViewModel extends ChangeNotifier {
//
//   final AuthenticationService _authService = AuthenticationService();
//   int? loginAttemptsLeft;
//   String? supportEmail; // Add this
//   bool _isLoading = false;
//   bool _isLoggedIn = false;
//   String? _sessionKey;
//
//   bool get isLoading => _isLoading;
//   bool get isLoggedIn => _isLoggedIn;
//   String? get sessionKey => _sessionKey;
//
//   List<String> _permissions = [];
//   List<String> get permissions => _permissions;
//
//   String? loginMessage;
//
//   String? _userEmail;
//   String? get userEmail => _userEmail;
//   String? get token => _sessionKey;
//
//   String? _deviceId;
//   String? get deviceId => _deviceId;
//
//   bool navigateToDeviceVerification = false;
//
//   // NEW: Flag for unregistered device
//   bool isUnregisteredDevice = false;
//
//   String _safeMessage(dynamic msg, String fallback) {
//     final str = msg?.toString().trim() ?? '';
//     if (str.isEmpty || str.toLowerCase() == 'null') return fallback;
//     return str;
//   }
//
//   Future<bool> login(String id, String password, String deviceId, BuildContext context) async {
//     _setLoading(true);
//
//     // Reset flag on every login attempt
//     isUnregisteredDevice = false;
//
//     final result = await _authService.login(id, password, deviceId);
//     supportEmail = result['support_email']?.toString();
//     if (result['success'] == true) {
//       loginAttemptsLeft = null;
//       if (result['app_access']?.toString() != '1') {
//         loginMessage = _safeMessage(result['message'], 'Access to the application is not available.');
//         await logout();
//         _setLoading(false);
//         return false;
//       }
//
//       _sessionKey = result['token'];
//       _userEmail = result['email'] ?? id;
//       _deviceId = deviceId;
//
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('user_email', _userEmail!);
//       await prefs.setString('device_id', deviceId);
//
//       final rawPermissions = result['permissions'];
//       if (rawPermissions is List) {
//         _permissions = rawPermissions
//             .cast<String>()
//             .expand((e) => e.split(','))
//             .map((e) => int.tryParse(e.trim()))
//             .where((index) => index != null && index > 0)
//             .map((index) => index! - 1)
//             .toSet()
//             .map((e) => e.toString())
//             .toList();
//       } else {
//         _permissions = [];
//       }
//
//       await _saveLoginState(true, _sessionKey!);
//       await _savePermissions(_permissions);
//
//       loginMessage = 'Login successful';
//       _setLoading(false);
//       return true;
//     }
//
//     // Failed cases
//     final raw = result['message']?.toString().toLowerCase() ?? '';
//
//     if (raw.contains('locked')) {
//       loginAttemptsLeft = 0;
//
//       loginMessage = _safeMessage(
//         result['message'],
//         'The account has been locked. Contact support.',
//       );
//
//       if (supportEmail != null &&
//           supportEmail!.isNotEmpty) {
//         loginMessage = (loginMessage ?? '') + '\n\nContact us at:\n$supportEmail';
//       }
//     } else if (raw.contains('not active')) {
//       loginMessage = _safeMessage(result['message'], 'The account is not active. Contact support.');
//     } else if (result['device_mismatch'] == true) {
//       loginMessage = result['message'];
//       isUnregisteredDevice = true;
//     } else if (result['force_logout'] == true) {
//       loginMessage = _safeMessage(result['message'], 'Your account has been logged in on another device.');
//     } else if (raw.contains('network') || result['network_error'] == true) {
//       loginMessage = 'Network error. Please check internet connection.';
//     } else {
//       loginAttemptsLeft = result['attempts_left'] is int
//           ? result['attempts_left']
//           : int.tryParse(result['attempts_left']?.toString() ?? '');
//       loginMessage = _safeMessage(result['message'], 'Login failed. Try again.');
//     }
//
//     final isNetworkError = result['network_error'] == true;
//     if (!isNetworkError && !isUnregisteredDevice) {
//       await logout();
//     }
//     _setLoading(false);
//     return false;
//   }
//
//   Future<void> loadUserEmail() async {
//     final prefs = await SharedPreferences.getInstance();
//     _userEmail = prefs.getString('user_email');
//     notifyListeners();
//   }
//
//   Future<void> _savePermissions(List<String> permissions) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('permissions', json.encode(permissions));
//   }
//
//   Future<void> logout() async {
//     await _authService.clearToken();
//     await _saveLoginState(false, null);
//     _userEmail = null;
//     notifyListeners();
//     print('User logged out and credentials cleared.');
//   }
//
//   /// FIX #1 + FIX #2:
//   /// - `context` ko remove kar diya (woh kabhi pass hi nahi ho raha tha, isliye
//   ///   compile error tha). Navigation ab global `NavigationService.navigatorKey`
//   ///   se hoti hai, ApiService wale pattern jaisa.
//   /// - Pehle yahan `return _isLoggedIn;` early-return ho jaata tha, isliye
//   ///   neeche ka `device_mismatch` aur `logout()` wala code kabhi chalta hi nahi
//   ///   tha — OTP screen pe navigate hona reliably break ho raha tha. Ab order
//   ///   fix kiya: pehle force_logout -> phir device_mismatch -> phir valid/invalid.
//   Future<bool> checkLoginStatus() async {
//     _setLoading(true);
//
//     final prefs = await SharedPreferences.getInstance();
//     _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
//     _sessionKey = prefs.getString('authToken') ?? prefs.getString('sessionKey') ?? '';
//     _userEmail = prefs.getString('user_email');
//     _deviceId = prefs.getString('device_id') ?? '';
//
//     if (!_isLoggedIn ||
//         _sessionKey == null ||
//         _sessionKey!.isEmpty ||
//         _userEmail == null ||
//         _deviceId == null ||
//         _deviceId!.isEmpty) {
//       await logout();
//       _setLoading(false);
//       return false;
//     }
//
//     try {
//       final result = await _authService.validateAccess(
//         _userEmail!,
//         _sessionKey!,
//         _deviceId!,
//       );
//
//       if (result == null) {
//         loginMessage = 'Unable to verify device. Check connection.';
//         _setLoading(false);
//         return _isLoggedIn;
//       }
//
//       /// 🔥 Force logout from API — sabse pehle check karo
//       if (result['force_logout'] == true) {
//         loginMessage = result['message'] ?? 'Session expired';
//         _isLoggedIn = false;
//         await logout();
//         _setLoading(false);
//
//         NavigationService.navigatorKey.currentState
//             ?.pushNamedAndRemoveUntil('/login', (route) => false);
//
//         return false;
//       }
//
//       /// Device mismatch -> OTP verification flow
//       /// (Force-logout ke baad, valid/invalid set karne se PEHLE check karo,
//
//       if (result['device_mismatch'] == true) {
//         loginMessage = result['message'] ?? 'Device mismatch detected. OTP verification required.';
//         navigateToDeviceVerification = true;
//         _isLoggedIn = false;
//         _setLoading(false);
//         return false;
//       }
//
//       /// Access valid
//       if (result['valid'] == true) {
//         _isLoggedIn = true;
//         _setLoading(false);
//         return true;
//       }
//
//       /// Invalid / revoked — prefs se bhi clear karo
//       loginMessage = result['message'] ?? 'Access revoked or token invalid. Please login again.';
//       await logout();
//       _setLoading(false);
//       return false;
//
//     } catch (e) {
//       print('checkLoginStatus error: $e');
//       loginMessage = 'Error verifying device with server.';
//       _setLoading(false);
//       return _isLoggedIn;
//     }
//   }
//
//   Future<void> _saveLoginState(bool isLoggedIn, String? sessionKey) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('isLoggedIn', isLoggedIn);
//     if (sessionKey != null) {
//       await prefs.setString('sessionKey', sessionKey);
//       await prefs.setString('authToken', sessionKey);
//     } else {
//       await prefs.remove('sessionKey');
//       await prefs.remove('authToken');
//     }
//     _isLoggedIn = isLoggedIn;
//     _sessionKey = sessionKey;
//     notifyListeners();
//   }
//
//   void _setLoading(bool value) {
//     _isLoading = value;
//     notifyListeners();
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/authentication_service_new.dart';
import '../../services/navigation_service.dart';

class LoginViewModel extends ChangeNotifier {

  final AuthenticationService _authService = AuthenticationService();

  // Backend se as-is aane wale fields
  int? loginAttemptsLeft;
  String? supportEmail;
  String? loginMessage;

  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _sessionKey;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get sessionKey => _sessionKey;

  List<String> _permissions = [];
  List<String> get permissions => _permissions;

  String? _userEmail;
  String? get userEmail => _userEmail;
  String? get token => _sessionKey;

  String? _deviceId;
  String? get deviceId => _deviceId;

  bool navigateToDeviceVerification = false;

  // Device mismatch flag — backend ke 'device_mismatch' field se seedha aata hai
  bool isUnregisteredDevice = false;

  /// ✅ LOGIN
  /// Yaha koi message hardcode nahi kiya hai. `loginMessage`,
  Future<bool> login(String id, String password, String deviceId, BuildContext context) async {
    _setLoading(true);

    isUnregisteredDevice = false;

    final result = await _authService.login(id, password, deviceId);

    // Backend jo bhi bheje, wahi as-is le li hu
    loginMessage = result['message']?.toString();
    supportEmail = result['support_email']?.toString();
    loginAttemptsLeft = result['attempts_left'] is int
        ? result['attempts_left']
        : int.tryParse(result['attempts_left']?.toString() ?? '');

    if (result['success'] == true) {
      if (result['app_access']?.toString() != '1') {
        // loginMessage already backend se set ho chuka hai upar
        await logout();
        _setLoading(false);
        return false;
      }

      _sessionKey = result['token'];
      _userEmail = result['email'] ?? id;
      _deviceId = deviceId;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', _userEmail!);
      await prefs.setString('device_id', deviceId);

      final rawPermissions = result['permissions'];
      if (rawPermissions is List) {
        _permissions = rawPermissions
            .cast<String>()
            .expand((e) => e.split(','))
            .map((e) => int.tryParse(e.trim()))
            .where((index) => index != null && index > 0)
            .map((index) => index! - 1)
            .toSet()
            .map((e) => e.toString())
            .toList();
      } else {
        _permissions = [];
      }

      await _saveLoginState(true, _sessionKey!);
      await _savePermissions(_permissions);

      _setLoading(false);
      return true;
    }

    // ✅ Failed case — sirf backend ka 'device_mismatch' flag check karo,
    // koi message-text-matching (.contains('locked') waghera) nahi karna.
    isUnregisteredDevice = result['device_mismatch'] == true;

    final isNetworkError = result['network_error'] == true;
    if (!isNetworkError && !isUnregisteredDevice) {
      await logout();
    }

    _setLoading(false);
    return false;
  }

  Future<void> loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    _userEmail = prefs.getString('user_email');
    notifyListeners();
  }

  Future<void> _savePermissions(List<String> permissions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('permissions', json.encode(permissions));
  }

  Future<void> logout() async {
    await _authService.clearToken();
    await _saveLoginState(false, null);
    _userEmail = null;
    notifyListeners();
    print('User logged out and credentials cleared.');
  }

  /// checkLoginStatus — yahan bhi backend ka 'message' field as-is use
  Future<bool> checkLoginStatus() async {
    _setLoading(true);

    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _sessionKey = prefs.getString('authToken') ?? prefs.getString('sessionKey') ?? '';
    _userEmail = prefs.getString('user_email');
    _deviceId = prefs.getString('device_id') ?? '';

    if (!_isLoggedIn ||
        _sessionKey == null ||
        _sessionKey!.isEmpty ||
        _userEmail == null ||
        _deviceId == null ||
        _deviceId!.isEmpty) {
      await logout();
      _setLoading(false);
      return false;
    }

    try {
      final result = await _authService.validateAccess(
        _userEmail!,
        _sessionKey!,
        _deviceId!,
      );

      if (result == null) {
        // Backend se response hi nahi mila — yahan fallback zaroori hai
        loginMessage = 'Unable to verify device. Check connection.';
        _setLoading(false);
        return _isLoggedIn;
      }

      // Backend ka message as-is
      loginMessage = result['message']?.toString();

      /// 🔥 Force logout from API — sabse pehle check karo
      if (result['force_logout'] == true) {
        _isLoggedIn = false;
        await logout();
        _setLoading(false);

        NavigationService.navigatorKey.currentState
            ?.pushNamedAndRemoveUntil('/login', (route) => false);

        return false;
      }

      /// Device mismatch -> OTP verification flow
      if (result['device_mismatch'] == true) {
        navigateToDeviceVerification = true;
        _isLoggedIn = false;
        _setLoading(false);
        return false;
      }

      /// Access valid
      final statusCode = result['status'];
      final isSuccessStatus = statusCode == 200 || statusCode == '200';
      final isExplicitlyValid = result['valid'] == true;

      if (isExplicitlyValid || isSuccessStatus) {
        _isLoggedIn = true;
        _setLoading(false);
        return true;
      }

      /// Invalid / revoked — prefs se bhi clear karo (message already backend se set hai)
      await logout();
      _setLoading(false);
      return false;

    } catch (e) {
      print('checkLoginStatus error: $e');
      // True network/exception case — backend se koi message exist nahi karta
      loginMessage = 'Error verifying device with server.';
      _setLoading(false);
      return _isLoggedIn;
    }
  }

  Future<void> _saveLoginState(bool isLoggedIn, String? sessionKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', isLoggedIn);
    if (sessionKey != null) {
      await prefs.setString('sessionKey', sessionKey);
      await prefs.setString('authToken', sessionKey);
    } else {
      await prefs.remove('sessionKey');
      await prefs.remove('authToken');
    }
    _isLoggedIn = isLoggedIn;
    _sessionKey = sessionKey;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}