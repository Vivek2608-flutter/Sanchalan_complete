import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/authentication_service.dart';
import '../view_models/Authentication/login_viewmodel.dart';
import 'access_watcher.dart';

class GlobalAccessWatcher extends StatefulWidget {
  final Widget child;
  const GlobalAccessWatcher({required this.child});

  @override
  _GlobalAccessWatcherState createState() => _GlobalAccessWatcherState();
}

class _GlobalAccessWatcherState extends State<GlobalAccessWatcher> with WidgetsBindingObserver {
  bool _isNavigatingToLogin = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAppAccess();
  }

  Future<void> _checkAppAccess() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final email = prefs.getString('user_email') ?? '';

    if (token.isNotEmpty && email.isNotEmpty) {
      final authService = AuthenticationService();
      final hasAccess = await authService.validateAccess(email, token);

      // Update AccessWatcher state
      final accessWatcher = context.read<AccessWatcher>();
      accessWatcher.updateAccess(hasAccess);

      if (!hasAccess && !_isNavigatingToLogin) {
        _isNavigatingToLogin = true;
        final loginVM = context.read<LoginViewModel>();
        await loginVM.logout();

        if (!mounted) return;

        if (ModalRoute.of(context)?.settings.name != '/login') {
          Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAppAccess();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
