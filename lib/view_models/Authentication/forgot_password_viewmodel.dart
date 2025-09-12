import 'package:flutter/material.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<bool> resetPassword(String id) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(Duration(seconds: 2)); // Simulate network request

    _isLoading = false;
    notifyListeners();

    // Simulate checking if the ID exists
    return id == "testUser123";
  }
}
