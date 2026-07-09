// import 'package:flutter/material.dart';
//
// class AccessWatcher extends ChangeNotifier {
//   bool _hasAccess = true;
//
//   bool get hasAccess => _hasAccess;
//
//   void updateAccess(bool access) {
//     if (_hasAccess != access) {
//       _hasAccess = access;
//       notifyListeners();
//     }
//   }
// }


import 'package:flutter/material.dart';

class AccessWatcher extends ChangeNotifier {
  bool _hasAccess = true;

  bool get hasAccess => _hasAccess;

  void updateAccess(bool access) {
    if (_hasAccess != access) {
      _hasAccess = access;
      notifyListeners();
    }
  }
}
