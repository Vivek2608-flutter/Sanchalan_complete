import 'package:app_links/app_links.dart';
import 'navigation_service.dart';
import 'package:flutter/material.dart';

class DeepLinkService {

  static final AppLinks _appLinks = AppLinks();

  static String? _pendingResetToken;
  static bool _listenerInitialized = false;

  /// ⭐ Call once during app startup (Splash)
  static Future<void> initialize() async {

    debugPrint("🚀 DeepLinkService.initialize CALLED");
    if (_listenerInitialized) return;
    _listenerInitialized = true;

    try {

      debugPrint("🚀 Checking initial link");
      final Uri? initialUri = await _appLinks.getInitialLink();

      debugPrint("🚀 Initial URI = $initialUri");

      if (initialUri != null) {
        _capture(initialUri);
        await processPendingLink(); // ✅ added
      }

    } catch (e) {
      debugPrint("DeepLink Init Error: $e");
    }
    debugPrint("🚀 Starting uriLinkStream listener");
    _appLinks.uriLinkStream.listen((uri) async {
      debugPrint("🚀 STREAM URI RECEIVED = $uri");
      if (uri != null) {
        _capture(uri);
        await processPendingLink(); // ✅ await added
      }
    });
  }

  /// ⭐ Capture Deep Link Parameters
  static void _capture(Uri uri) {
    debugPrint("FULL URI: $uri");
    debugPrint("PATH: ${uri.path}");
    debugPrint("PARAMS: ${uri.queryParameters}");

    if (uri.path.contains("reset")) {
      _pendingResetToken =
      uri.queryParameters["reset_token"];

      debugPrint("CAPTURED TOKEN: $_pendingResetToken");
    }

  }

  /// ⭐ Process Deep Links AFTER Navigation
  static Future<bool> processPendingLink() async {

    if (_pendingResetToken == null) return false;

    final navigator =
        NavigationService.navigatorKey.currentState;

    if (navigator == null) return false;

    final reset_token = _pendingResetToken;
    _pendingResetToken = null;

    /// 🔥 Delay one frame to avoid stack race
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.pushNamedAndRemoveUntil(
        "/reset-password",
            (route) => false,
        arguments: reset_token,
      );
    });

    return true;
  }
}