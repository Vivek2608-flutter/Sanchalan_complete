//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../services/authentication_service.dart';
// import '../view_models/Authentication/login_viewmodel.dart';
//
// class RouteAccessObserver extends RouteObserver<PageRoute<dynamic>> {
//   bool _isNavigating = false;
//
//
//
//   void _checkAccess(BuildContext context) async {
//     final loginVM = Provider.of<LoginViewModel>(context, listen: false);
//
//     if (!loginVM.isLoggedIn) {
//       print('User not logged in — skipping access check');
//       return;
//     }
//
//     final email = loginVM.userEmail!;
//     final token = loginVM.sessionKey!;
//     final deviceId = loginVM.deviceId!;
//     print('Checking access for $email');
//
//     var accessResult = await AuthenticationService().validateAccess(email, token,deviceId);
//      print("Jyoti accessResult"+accessResult.toString());
//   // if(  accessResult==null) return;
//
//     if ( accessResult== true) {
//
//       print('Access granted from backend');
//       return;
//     }
//
//     if (accessResult== false) {
//       // Server explicitly denied access
//       print('Access revoked — showing dialog and logging out');
//       _logoutWithDialog(context, loginVM);
//       return;
//     }
//
//     // null → network or unexpected error
//     print('Network error — fallback to stored permissions');
//
//     final prefs = await SharedPreferences.getInstance();
//     final permissionsJson = prefs.getString('permissions');
//     final List<dynamic> permissions = permissionsJson != null ? json.decode(permissionsJson) : [];
//
//     // Dynamically check if any permission exists
//     if (permissions.isNotEmpty) {
//       print('Local permissions available — skipping logout');
//       return; // allow user to continue
//     } else {
//       print('No valid local permissions — logging out');
//       _logoutWithDialog(context, loginVM);
//     }
//   }
//
//
//
//   void _logoutWithDialog(BuildContext context, LoginViewModel loginVM) async {
//     if (_isNavigating) return;
//     _isNavigating = true;
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.lock_outline, color: Colors.redAccent, size: 48),
//               SizedBox(height: 16),
//               Text(
//                 'Access Denied',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 12),
//               Text(
//                 'Your access was revoked.\nLogging out...',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 14, color: Colors.grey[700]),
//               ),
//               SizedBox(height: 16),
//               CircularProgressIndicator(strokeWidth: 2),
//             ],
//           ),
//         ),
//       ),
//     );
//
//     await Future.delayed(Duration(seconds: 3));
//
//     if (context.mounted) {
//       Navigator.of(context, rootNavigator: true).pop(); // Close dialog
//       await loginVM.logout();
//       Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
//     }
//
//     _isNavigating = false;
//   }
//
//   @override
//   void didPush(Route route, Route? previousRoute) {
//     super.didPush(route, previousRoute);
//     if (route is PageRoute) {
//       _checkAccess(route.navigator!.context);
//     }
//   }
//
//   @override
//   void didPop(Route route, Route? previousRoute) {
//     super.didPop(route, previousRoute);
//     if (previousRoute is PageRoute) {
//       _checkAccess(previousRoute.navigator!.context);
//     }
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../services/authentication_service.dart';
// import '../view_models/Authentication/login_viewmodel.dart';
//
// class RouteAccessObserver extends RouteObserver<PageRoute<dynamic>> {
//   void _checkAccess(BuildContext context) async {
//     final loginVM = Provider.of<LoginViewModel>(context, listen: false);
//
//     if (!loginVM.isLoggedIn) {
//       print('User not logged in — skipping access check');
//       return;
//     }
//
//     final email = loginVM.userEmail!;
//     final token = loginVM.sessionKey!;
//     print('🔍 Checking access for $email');
//
//     bool hasAccess = await AuthenticationService().validateAccess(email, token);
//     if (!hasAccess) {
//       print('❌ Access revoked — forcing logout');
//       await loginVM.logout();
//       Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
//     } else {
//       print('✅ Access granted');
//     }
//   }
//
//   @override
//   void didPush(Route route, Route? previousRoute) {
//     super.didPush(route, previousRoute);
//     if (route is PageRoute) {
//       _checkAccess(route.navigator!.context);
//     }
//   }
//
//   @override
//   void didPop(Route route, Route? previousRoute) {
//     super.didPop(route, previousRoute);
//     if (previousRoute is PageRoute) {
//       _checkAccess(previousRoute.navigator!.context);
//     }
//   }
// }
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/authentication_service.dart';
import '../view_models/Authentication/login_viewmodel.dart';

class RouteAccessObserver extends RouteObserver<PageRoute<dynamic>> {
  bool _isNavigating = false;

  // void _checkAccess(BuildContext context) async {
  //   final loginVM = Provider.of<LoginViewModel>(context, listen: false);
  //
  //   if (!loginVM.isLoggedIn) {
  //     print('User not logged in — skipping access check');
  //     return;
  //   }
  //
  //   final email = loginVM.userEmail!;
  //   final token = loginVM.sessionKey!;
  //   print('🔍 Checking access for $email');
  //
  //   bool hasAccess = await AuthenticationService().validateAccess(email, token);
  //   if (!hasAccess) {
  //     print('❌ Access revoked — showing dialog and logging out');
  //     _logoutWithDialog(context, loginVM);
  //   } else {
  //     print('✅ Access granted');
  //   }
  // }

  void _checkAccess(BuildContext context) async {
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);

    if (!loginVM.isLoggedIn) {
      print('User not logged in — skipping access check');
      return;
    }

    final email = loginVM.userEmail!;
    final token = loginVM.sessionKey!;
    print('🔍 Checking access for $email');

    final accessResult = await AuthenticationService().validateAccess(email, token);

    if (accessResult == true) {
      print('✅ Access granted from backend');
      return;
    }

    if (accessResult == false) {
      // Server explicitly denied access
      print('❌ Access revoked — showing dialog and logging out');
      _logoutWithDialog(context, loginVM);
      return;
    }

    // null → network or unexpected error
    print('⚠️ Network error — fallback to stored permissions');

    final prefs = await SharedPreferences.getInstance();
    final permissionsJson = prefs.getString('permissions');
    final List<dynamic> permissions = permissionsJson != null ? json.decode(permissionsJson) : [];

    // Dynamically check if any permission exists
    if (permissions.isNotEmpty) {
      print('✅ Local permissions available — skipping logout');
      return; // allow user to continue
    } else {
      print('❌ No valid local permissions — logging out');
      _logoutWithDialog(context, loginVM);
    }
  }



  void _logoutWithDialog(BuildContext context, LoginViewModel loginVM) async {
    if (_isNavigating) return;
    _isNavigating = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, color: Colors.redAccent, size: 48),
              SizedBox(height: 16),
              Text(
                'Access Denied',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Your access was revoked.\nLogging out...',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              SizedBox(height: 16),
              CircularProgressIndicator(strokeWidth: 2),
            ],
          ),
        ),
      ),
    );

    await Future.delayed(Duration(seconds: 3));

    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop(); // Close dialog
      await loginVM.logout();
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }

    _isNavigating = false;
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _checkAccess(route.navigator!.context);
    }
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute) {
      _checkAccess(previousRoute.navigator!.context);
    }
  }
}
