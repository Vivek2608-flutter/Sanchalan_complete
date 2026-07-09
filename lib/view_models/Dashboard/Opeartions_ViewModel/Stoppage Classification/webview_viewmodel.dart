
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../services/api_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class WebViewViewModel extends ChangeNotifier {
  late final WebViewController controller;

  bool _isLoading = true;
  bool _hasError = false;
  String? _currentUrl;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String? get currentUrl => _currentUrl;

  WebViewViewModel() {
    _initController();
    fetchUrl();
  }

  void _initController() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            _isLoading = true;
            notifyListeners();
          },
          onPageFinished: (_) {
            _isLoading = false;
            notifyListeners();
          },
          onWebResourceError: (_) {
            _hasError = true;
            notifyListeners();
          },
          onNavigationRequest: (_) => NavigationDecision.navigate,
        ),
      );
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.photos.request();
    await Permission.storage.request();
  }

  Future<void> fetchUrl() async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {

      final cookieManager = WebViewCookieManager();
      await cookieManager.clearCookies(); // Clears cookies

      await controller.clearCache();
      // Request location permission for maps
      await _requestLocationPermission();
      await _requestPermissions();

      final apiService = ApiService();
      final result = await apiService.getRequest<Map<String, dynamic>>(
        'stoppagePlanner.php',
        onSuccess: (data) => data,
        includeTokenInQuery: false,
      );

      if (result['status'] == 'success' && result['url'] != null) {
        _currentUrl = result['url'];
        await controller.loadRequest(Uri.parse(_currentUrl!));
      } else {
        _hasError = true;
      }
    } catch (e) {
      _hasError = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _requestLocationPermission() async {
    if (Platform.isAndroid || Platform.isIOS) {
      var status = await Permission.location.status;
      if (!status.isGranted) {
        await Permission.location.request();
      }
    }
  }

  Future<void> reload() async {
    if (_currentUrl != null) {
      _isLoading = true;
      notifyListeners();
      await controller.reload();
    }
  }

  /// Page-wise back navigation
  Future<bool> goBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
      return false; // Don't pop screen
    }
    return true; // Pop screen if no history
  }

  void setError(bool value) {
    _hasError = value;
    notifyListeners();
  }
}

