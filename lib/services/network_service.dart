import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class NetworkService extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isOffline = false;
  bool _showBanner = false;
  String _bannerMessage = '';
  Color _bannerColor = Colors.transparent;

  void initialize() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final bool isOffline = results.isEmpty || results.contains(ConnectivityResult.none);

      if (isOffline) {
        if (!_isOffline) {
          _updateBanner('No Internet Connection', Colors.red);
          _isOffline = true;
        }
      } else {
        if (_isOffline) {
          _isOffline = false;
          _checkInternetSpeed();
        }
      }
    });
  }

  // Method to check internet speed (slow network detection)
  Future<void> _checkInternetSpeed() async {
    try {
      final stopwatch = Stopwatch()..start();
      final results = await _connectivity.checkConnectivity();
      stopwatch.stop();

      final int responseTime = stopwatch.elapsedMilliseconds;

      if (results != ConnectivityResult.none) {
        if (responseTime > 2000) {
          // Slow internet
          _updateBanner('Slow Internet Connection', Colors.orange);
        } else {
          // Connected and fast enough
          _updateBanner('Connected', Colors.green);

          // Auto-hide "Connected" banner after 2 seconds
          Future.delayed(Duration(seconds: 2), () {
            if (!_isOffline) {
              _hideBanner();
            }
          });
        }
      }
    } catch (e) {
      // In case of an error during speed check, show an error message
      _updateBanner('Error checking internet speed', Colors.red);
    }
  }

  void _updateBanner(String message, Color color) {
    _bannerMessage = message;
    _bannerColor = color;
    _showBanner = true;
    notifyListeners();
  }

  void _hideBanner() {
    _showBanner = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  bool get showBanner => _showBanner;
  String get bannerMessage => _bannerMessage;
  Color get bannerColor => _bannerColor;
}
