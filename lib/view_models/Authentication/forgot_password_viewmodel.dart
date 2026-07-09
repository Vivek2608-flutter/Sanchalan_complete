import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../services/api_service.dart';

// class ForgotPasswordViewModel extends ChangeNotifier {
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   String _errorMessage = "";
//   String get errorMessage => _errorMessage;
//
//   final ApiService _apiService = ApiService();
//
//   /// SEND RESET LINK
//   Future<bool> sendResetLink(String email) async {
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       final result = await _apiService.publicPostRequest(
//         "forgot_password.php",
//         body: {
//           "type": "forgot_password",
//           "email": email,
//         },
//         onSuccess: (data) => data,
//       );
//
//       // _isLoading = false;
//       // notifyListeners();
//       //
//       // return result['status']?.toString().toLowerCase() == "success";
//
//       _isLoading = false;
//
//       if (result != null &&
//           result['status']?.toString().toLowerCase() == "success") {
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = result['message'] ?? "failed to send reset link";
//         notifyListeners();
//         return false;
//       }
//     } catch (e) {
//       _isLoading = false;
//
//       String message = e.toString();
//
//       // remove "Exception: "
//       if (message.startsWith("Exception: ")) {
//         message = message.replaceFirst("Exception: ", "");
//       }
//
//       _errorMessage = message;
//
//       notifyListeners();
//       return false;
//     }
//   }
//
//   /// RESET PASSWORD
//   Future<bool> resetPassword({
//     required String reset_token,
//     required String password,
//   }) async {
//
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       final result = await _apiService.publicPostRequest(
//         "forgot_password.php",
//         body: {
//           "type": "reset_password",
//           "reset_token": reset_token,
//           "password": password,
//         },
//         onSuccess: (data) => data,
//       );
//
//       // _isLoading = false;
//       // notifyListeners();
//       //
//       // return result['status']?.toString().toLowerCase() == "success";
//
//       _isLoading = false;
//       notifyListeners();
//
//       if (result != null && result['status']?.toString().toLowerCase() == "success") {
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = result['message'] ?? "Reset password failed";
//         notifyListeners();
//         return false;
//       }
//
//     } catch (e) {
//       _isLoading = false;
//
//       String message = e.toString();
//
//       // remove "Exception: "
//       if (message.startsWith("Exception: ")) {
//         message = message.replaceFirst("Exception: ", "");
//       }
//
//       _errorMessage = message;
//
//       notifyListeners();
//       return false;
//     }
//   }
// }


class ForgotPasswordViewModel extends ChangeNotifier {

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = "";
  String get errorMessage => _errorMessage;

  final ApiService _apiService = ApiService();

  /// SEND RESET LINK
  Future<bool> sendResetLink(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _apiService.publicPostRequest(
        "forgot_password.php",
        body: {
          "type": "forgot_password",
          "email": email,
        },
        onSuccess: (data) => data,
      );

      // _isLoading = false;
      // notifyListeners();
      //
      // return result['status']?.toString().toLowerCase() == "success";

      _isLoading = false;

      if (result != null &&
          result['status']?.toString().toLowerCase() == "success") {
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] ?? "failed to send reset link";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;

      String message = e.toString();

      // remove "Exception: "
      if (message.startsWith("Exception: ")) {
        message = message.replaceFirst("Exception: ", "");
      }

      _errorMessage = message;

      notifyListeners();
      return false;
    }
  }

  /// RESET PASSWORD
  Future<bool> resetPassword({
    required String reset_token,
    required String password,
  }) async {

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _apiService.publicPostRequest(
        "forgot_password.php",
        body: {
          "type": "reset_password",
          "reset_token": reset_token,
          "password": password,
        },
        onSuccess: (data) => data,
      );

      // _isLoading = false;
      // notifyListeners();
      //
      // return result['status']?.toString().toLowerCase() == "success";

      _isLoading = false;
      notifyListeners();

      if (result != null && result['status']?.toString().toLowerCase() == "success") {
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] ?? "Reset password failed";
        notifyListeners();
        return false;
      }

    } catch (e) {
      _isLoading = false;

      String message = e.toString();

      // remove "Exception: "
      if (message.startsWith("Exception: ")) {
        message = message.replaceFirst("Exception: ", "");
      }

      _errorMessage = message;

      notifyListeners();
      return false;
    }
  }
}