// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../services/authentication_service.dart';
//
// class LoginViewModel extends ChangeNotifier {
//
//   final AuthenticationService _authService = AuthenticationService();
//
//   bool _isLoading = false;
//   bool _isLoggedIn = false;
//   String? _sessionKey;
//
//   bool get isLoading => _isLoading;
//   bool get isLoggedIn => _isLoggedIn;
//   String? get sessionKey => _sessionKey;
//   List<String> _permissions = [];
//   List<String> get permissions => _permissions;
//
//
//   String? loginMessage;
//
//   int? attemptsLeft;
//   String? supportEmail;
//
//   String? _userEmail;
//   String? get userEmail => _userEmail;
//   String? get token => _sessionKey;
//   String? _deviceId;
//   String? get deviceId => _deviceId;
//
//
//   // Future<bool> login(String id, String password, String deviceId) async {
//
//   ///permission wise code
//   Future<bool> login(String id, String password, String deviceId) async {
//     _setLoading(true);
//     ///live code line
//     // final result = await _authService.login(id, password);
//     ///permission wise code
//       final result = await _authService.login(id, password, deviceId);
//     //print("API RESULT: $result");
//
//     if (result['success'] == true) {
//       attemptsLeft = null;
//       supportEmail = null;
//       if (result == null) {
//   loginMessage = 'Something went wrong. Try again.';
//         _setLoading(false);
//         return false;
//       }
//       // ✅ Check app access before proceeding
//       if (result['success'] == true) {
//         if (result['app_access']?.toString() != '1') {
//     loginMessage = 'You do not have access to this application.';
//           await logout();
//           _setLoading(false);
//           return false;
//         }
//       }
//       // if (result['app_access']?.toString() != '1') {
//       //   loginMessage = 'You do not have access to this application.';
//       //   await logout(); // 🔐 Force logout if access denied
//       //   _setLoading(false);
//       //   return false;
//       // }
//
//         _sessionKey = result['token'];
//       _userEmail = result['email'] ?? id;
//
//       ///permission wise code
//         final rawPermissions = result['permissions'];
//
//       print('Raw permissions: $rawPermissions');
//
// if (rawPermissions is List) {
//
//   _permissions = rawPermissions
//       .map((e) => e.toString())
//       .toList();
//
// } else {
//
//   _permissions = [];
//
// }
//
//         // if (rawPermissions is List) {
//         //   _permissions = rawPermissions
//         //       .cast<String>()
//         //       .expand((e) => e.split(','))
//         //       .map((e) => int.tryParse(e.trim()))
//         //       .where((index) => index != null && index > 0)
//         //       .map((index) => index! - 1)
//         //       .toSet()
//         //       .map((e) => e.toString())
//         //       .toList();
//         // } else {
//         // _permissions = []; // Default to empty if null or invalid
//         // }
//         await _saveLoginState(true, _sessionKey!);
//       print('Session Key from login method: $_sessionKey');
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString('user_email', _userEmail!);
//
//       ///permission wise code
//         await _savePermissions(_permissions);
//       print('permissions are : $_permissions');
//
//       loginMessage = result['message'] ?? 'Login successful';
//       print('permissions are : $_permissions');
//       print('Session Key from login method: $_sessionKey');
//       print('Device id: $deviceId');
//         _setLoading(false);
//         return true;
//       // } else {
//       //   loginMessage = result['message'] ?? 'Login failed';
//       //   await logout();
//       //   _setLoading(false);
//       //   return false;
//       // }
//       } else {
//       loginMessage = result['message'] ?? 'Login failed';
//       supportEmail = result['support_email'];
//       attemptsLeft = result['attempts_left'];
//
//
//       // if (result['support_email'] != null) {
//       //   loginMessage = "${loginMessage ?? ''}\n${result['support_email']}";
//       // }
//       //
//       // if (result['attempts_left'] != null) {
//       //   loginMessage = "${loginMessage ?? ''}\nAttempts left: ${result['attempts_left']}";
//       // }
//
//
//         final isNetworkError = result['network_error'] == true;
//
//         if (!isNetworkError) {
//         await logout(); // Only logout if it's NOT a network error
//         }
//
//         _setLoading(false);
//         return false;
//       }
//
//   }
//
//   // Also, on startup, load from SharedPreferences to _userEmail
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
//
//
//   /// Handles user logout
//   Future<void> logout() async {
//     await _authService.clearToken(); // Clear token and user details from SharedPreferences
//     await _saveLoginState(false, null); // Clear login state and session key
//     _userEmail = null;
//     _deviceId = null;
//     notifyListeners();
//     print('User logged out and credentials cleared.');
//   }
//
//   /// Checks login status on app startup (could be used to check if already authenticated)
//   Future<bool> checkLoginStatus() async {
//     final prefs = await SharedPreferences.getInstance();
//     _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
//     _sessionKey = prefs.getString('sessionKey');
//     _userEmail = prefs.getString('user_email');  // load email from prefs
//     _deviceId = prefs.getString('device_id');  //
//     notifyListeners();
//       return _isLoggedIn;
//     }
//
//   /// Saves the login state and session key in SharedPreferences
//   Future<void> _saveLoginState(bool isLoggedIn, String? sessionKey) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('isLoggedIn', isLoggedIn);
//     if (sessionKey != null) {
//       await prefs.setString('sessionKey', sessionKey);
//     } else {
//       await prefs.remove('sessionKey');
//     }
//     _isLoggedIn = isLoggedIn;
//     _sessionKey = sessionKey;
//     notifyListeners();
//   }
//
//   /// Sets loading state and notifies listeners
//   void _setLoading(bool value) {
//     _isLoading = value;
//     notifyListeners();
//   }
// }


import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/authentication_service.dart';

class LoginViewModel extends ChangeNotifier {

  final AuthenticationService _authService = AuthenticationService();

  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _sessionKey;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get sessionKey => _sessionKey;

  List<String> _permissions = [];
  List<String> get permissions => _permissions;


  String? loginMessage;

  int? attemptsLeft;
  String? supportEmail;

  String? _userEmail;
  String? get userEmail => _userEmail;
  String? get token => _sessionKey;



  // Future<bool> login(String id, String password, String deviceId) async {

  ///permission wise code
  Future<bool> login(String id, String password, String deviceId) async {
    _setLoading(true);
    ///live code line
    // final result = await _authService.login(id, password);
    ///permission wise code
    final result = await _authService.login(id, password, deviceId);

    if (result['success'] == true) {
      attemptsLeft = null;
      supportEmail = null;
      // ✅ Check app access before proceeding
      if (result['app_access']?.toString() != '1') {
        loginMessage = 'You do not have access to this application.';
        await logout(); // 🔐 Force logout if access denied
        _setLoading(false);
        return false;
      }
      _sessionKey = result['token'];
      _userEmail = result['email'] ?? id;

      ///permission wise code
      final rawPermissions = result['permissions'];

      print('Raw permissions: $rawPermissions');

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
        _permissions = []; // Default to empty if null or invalid
      }


      await _saveLoginState(true, _sessionKey!);
      print('Session Key from login method: $_sessionKey');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', _userEmail!);


      ///permission wise code
      await _savePermissions(_permissions);

      print('permissions are : $_permissions');


      loginMessage = result['message'] ?? 'Login successful';
      print('permissions are : $_permissions');
      print('Session Key from login method: $_sessionKey');
      _setLoading(false);
      return true;
      // } else {
      //   loginMessage = result['message'] ?? 'Login failed';
      //   await logout();
      //   _setLoading(false);
      //   return false;
      // }
    } else {
      loginMessage = result['message'] ?? 'Login failed';
      supportEmail = result['support_email'];
      attemptsLeft = result['attempts_left'];


      // if (result['support_email'] != null) {
      //   loginMessage = "${loginMessage ?? ''}\n${result['support_email']}";
      // }
      //
      // if (result['attempts_left'] != null) {
      //   loginMessage = "${loginMessage ?? ''}\nAttempts left: ${result['attempts_left']}";
      // }


      final isNetworkError = result['network_error'] == true;

      if (!isNetworkError) {
        await logout(); // Only logout if it's NOT a network error
      }

      _setLoading(false);
      return false;
    }

  }

  // Also, on startup, load from SharedPreferences to _userEmail
  Future<void> loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    _userEmail = prefs.getString('user_email');
    notifyListeners();
  }

  Future<void> _savePermissions(List<String> permissions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('permissions', json.encode(permissions));
  }



  /// Handles user logout
  Future<void> logout() async {
    await _authService.clearToken(); // Clear token and user details from SharedPreferences
    await _saveLoginState(false, null); // Clear login state and session key
    _userEmail = null;
    notifyListeners();
    print('User logged out and credentials cleared.');
  }

  /// Checks login status on app startup (could be used to check if already authenticated)
  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _sessionKey = prefs.getString('sessionKey');
    _userEmail = prefs.getString('user_email');  // load email from prefs
    notifyListeners();
    return _isLoggedIn;
  }

  /// Saves the login state and session key in SharedPreferences
  Future<void> _saveLoginState(bool isLoggedIn, String? sessionKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', isLoggedIn);
    if (sessionKey != null) {
      await prefs.setString('sessionKey', sessionKey);
    } else {
      await prefs.remove('sessionKey');
    }
    _isLoggedIn = isLoggedIn;
    _sessionKey = sessionKey;
    notifyListeners();
  }

  /// Sets loading state and notifies listeners
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
