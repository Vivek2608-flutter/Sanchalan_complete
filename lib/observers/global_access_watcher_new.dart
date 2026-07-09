// import 'dart:async';
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../services/authentication_service_new.dart';
// import '../services/navigation_service.dart'; // ✅ ye add karo
// import '../view_models/Authentication/login_viewmodel_new.dart';
// import 'access_watcher_new.dart';
// class GlobalAccessWatcher extends StatefulWidget {
//   final Widget child;
//   const GlobalAccessWatcher({required this.child});
//
//   @override
//   _GlobalAccessWatcherState createState() => _GlobalAccessWatcherState();
// }
//
// class _GlobalAccessWatcherState extends State<GlobalAccessWatcher>
//     with WidgetsBindingObserver {
//   bool _isNavigatingToLogin = false;
//   Timer? _accessTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _checkAppAccess();
//     //_startPeriodicCheck();
//   }
//
//   void _startPeriodicCheck() {
//     _accessTimer?.cancel();
//     _accessTimer = Timer.periodic(const Duration(seconds: 10), (_) {
//       _checkAppAccess();
//     });
//
//   }
//   Future<void> _checkAppAccess() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('authToken') ?? '';
//     final email = prefs.getString('user_email') ?? '';
//     final deviceId = prefs.getString('device_id') ?? '';
//
//     if (token.isEmpty || email.isEmpty) {
//       print('Token or email missing — skipping access check');
//       return;
//     }
//
//     final authService = AuthenticationService();
//     final accessResult = await authService.validateAccess(email, token, deviceId);
//
//     if (!mounted) return;
//     final accessWatcher = context.read<AccessWatcher>();
//
//     if (accessResult == null) {
//       final permissionsJson = prefs.getString('permissions');
//       final List<dynamic> permissions =
//       permissionsJson != null ? json.decode(permissionsJson) : [];
//       if (permissions.isNotEmpty) {
//         accessWatcher.updateAccess(true);
//         print(' Network issue — local permissions se access granted');
//       } else {
//         accessWatcher.updateAccess(false);
//         _startPeriodicCheck();
//         _forceLogout();
//       }
//       return;
//     }
//
//     if (accessResult['valid'] == true) {
//       accessWatcher.updateAccess(true);
//       _isNavigatingToLogin = false;
//       print(' Access granted');
//       return;
//     }
//
//     if (accessResult['force_logout'] == true) {
//       print(' Force logout — ${accessResult['message']}');
//       accessWatcher.updateAccess(false);
//       _accessTimer?.cancel();
//       _startPeriodicCheck();
//       _forceLogout();
//       return;
//     }
//
//     if (accessResult['device_mismatch'] == true) {
//       print('Device mismatch — redirecting to verification');
//       _accessTimer?.cancel();
//
//       if (!_isNavigatingToLogin && mounted) {
//         _isNavigatingToLogin = true;
//         Navigator.of(context).pushNamedAndRemoveUntil(
//           '/deviceVerification',
//               (route) => false,
//           arguments: {'email': email, 'deviceId': deviceId},
//         );
//       }
//       return;
//     }
//
//     print('Access denied — ${accessResult['message']}');
//     accessWatcher.updateAccess(false);
//     _accessTimer?.cancel();
//     _forceLogout();
//   }
//
//   Future<void> _forceLogout() async {
//     if (_isNavigatingToLogin) return;
//     _isNavigatingToLogin = true;
//     _accessTimer?.cancel();
//
//     _startPeriodicCheck();
//
//     // ✅ PEHLE navigate karo
//     NavigationService.navigatorKey.currentState
//         ?.pushNamedAndRemoveUntil('/login', (route) => false);
//
//     // BAAD MEIN clear karo
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove('authToken');
//     await prefs.remove('sessionKey');
//     await prefs.remove('user_email');
//     await prefs.remove('device_id');
//     await prefs.remove('permissions');
//     await prefs.remove('isLoggedIn');
//     await prefs.remove('user');
//     await prefs.remove('depot_name');
//
//     _isNavigatingToLogin = false;
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       // App foreground aaya — timer restart karo aur turant check karo
//       _checkAppAccess();
//       // _startPeriodicCheck();
//     } else if (state == AppLifecycleState.paused) {
//       // App background gaya — timer band karo battery save ke liye
//       _accessTimer?.cancel();
//     }
//   }
//
//   @override
//   void dispose() {
//     _accessTimer?.cancel();
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) => widget.child;
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/authentication_service_new.dart';
import '../services/navigation_service.dart'; // ✅ ye add karo
import '../view_models/Authentication/login_viewmodel_new.dart';
import 'access_watcher_new.dart';

class GlobalAccessWatcher extends StatefulWidget {
  final Widget child;
  const GlobalAccessWatcher({required this.child});

  @override
  _GlobalAccessWatcherState createState() => _GlobalAccessWatcherState();
}

class _GlobalAccessWatcherState extends State<GlobalAccessWatcher>
    with WidgetsBindingObserver {
  bool _isNavigatingToLogin = false;
  Timer? _accessTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAppAccess();
    //_startPeriodicCheck();
  }

  void _startPeriodicCheck() {
    _accessTimer?.cancel();
    _accessTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkAppAccess();
    });
  }

  Future<void> _checkAppAccess() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken') ?? '';
    final email = prefs.getString('user_email') ?? '';
    final deviceId = prefs.getString('device_id') ?? '';

    if (token.isEmpty || email.isEmpty) {
      print('Token or email missing — skipping access check');
      return;
    }

    final authService = AuthenticationService();
    final accessResult = await authService.validateAccess(email, token, deviceId);

    if (!mounted) return;
    final accessWatcher = context.read<AccessWatcher>();

    // -------- Network issue / null response --------
    // Server se confirmation hi nahi mila (slow net / server down).
    if (accessResult == null) {
      accessWatcher.updateAccess(true);
      print('Network issue No response received from the server; session maintained (no logout)');
      return;
    }

    // -------- Valid session: data mil rahi hai, logout NAHI --------
    if (accessResult['valid'] == true) {
      accessWatcher.updateAccess(true);
      _isNavigatingToLogin = false;
      print('Access granted — no logout');
      return;
    }

    // -------- Explicit force logout from server --------
    if (accessResult['force_logout'] == true) {
      print('Force logout — ${accessResult['message']}');
      accessWatcher.updateAccess(false);
      _accessTimer?.cancel();
      _forceLogout();
      return;
    }

    // -------- Device mismatch: ye case me LOGOUT hona chahiye --------
    if (accessResult['device_mismatch'] == true) {
      print(' Device mismatch — logging out and sending for re-verification');
      accessWatcher.updateAccess(false);
      _accessTimer?.cancel();
      _forceLogout(
        route: '/deviceVerification',
        arguments: {'email': email, 'deviceId': deviceId},
      );
      return;
    }

    // -------- Anything else: treat as access denied --------
    print('Access denied — ${accessResult['message']}');
    accessWatcher.updateAccess(false);
    _accessTimer?.cancel();
    _forceLogout();
  }

  /// Clears local session and navigates to [route] (default '/login').
  /// the device verification screen).
  Future<void> _forceLogout({
    String route = '/login',
    Map<String, dynamic>? arguments,
  }) async {
    if (_isNavigatingToLogin) return;
    _isNavigatingToLogin = true;
    _accessTimer?.cancel();

    // PEHLE navigate karo
    NavigationService.navigatorKey.currentState?.pushNamedAndRemoveUntil(
      route,
          (_) => false,
      arguments: arguments,
    );

    // BAAD MEIN clear karo
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('sessionKey');
    await prefs.remove('user_email');
    await prefs.remove('device_id');
    await prefs.remove('permissions');
    await prefs.remove('isLoggedIn');
    await prefs.remove('user');
    await prefs.remove('depot_name');

    _isNavigatingToLogin = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App foreground aaya — timer restart karo aur turant check karo
      _checkAppAccess();
      _startPeriodicCheck();
    } else if (state == AppLifecycleState.paused) {
      // App background gaya — timer band karo battery save ke liye
      _accessTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _accessTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}