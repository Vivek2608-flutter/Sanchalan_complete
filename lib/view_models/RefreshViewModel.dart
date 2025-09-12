import 'package:flutter/material.dart';

class RefreshViewModel extends ChangeNotifier {
  bool _isRefreshing = false;

  bool get isRefreshing => _isRefreshing;

  Future<void> performRefresh(Future<void> Function() refreshAction) async {
    _isRefreshing = true;
    notifyListeners();
    try {
      await refreshAction();
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }
}
