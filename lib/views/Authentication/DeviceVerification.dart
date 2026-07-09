import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/authentication_service_new.dart';
import '../../services/permission_service.dart';
import '../../widgets/GlobalScaffold.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class DeviceVerificationPage extends StatefulWidget {
  const DeviceVerificationPage({Key? key}) : super(key: key);

  @override
  _DeviceVerificationPageState createState() => _DeviceVerificationPageState();
}

class _DeviceVerificationPageState extends State<DeviceVerificationPage> {
  late String userEmail;
  late String deviceId;

  final TextEditingController _otpController = TextEditingController();

  bool _otpSent = false;
  bool _isLoading = false;
  bool _canResend = false;

  // isliye invalid OTP pe bhi green dikh raha tha. Ab _isError alag track hoga.
  bool _isError = false;

  String _message = '';
  String _maskedMobile = '';
  int _secondsRemaining = 0;
  Timer? _timer;

  final AuthenticationService _authService = AuthenticationService();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    userEmail = args['email'];
    deviceId = args['deviceId'];

    // Automatically send OTP after first frame
    if (!_otpSent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendOtp();
      });
    }
  }

  void _startTimer(int seconds) {
    _secondsRemaining = seconds;
    _canResend = false;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _sendOtp() async {
    setState(() {
      _isLoading = true;
      _message = '';
      _isError = false;
    });

    final response = await _authService.sendOtp(userEmail, deviceId);

    setState(() {
      _isLoading = false;
      _otpSent = response['success'] == true ||
          (response['message']?.toString().toLowerCase().contains('already sent') ?? false) ||
          (response['message']?.toString().toLowerCase().contains('sent successfully') ?? false);
      _message = response['message'] ?? 'Failed to send OTP';

      // OTP send fail hua to red, warna green
      _isError = !_otpSent;

      final mobile = response['mobile']?.toString() ?? '';

      if (mobile.length > 4) {
        final start = mobile.substring(0, 2);
        final end = mobile.substring(mobile.length - 2);
        final masked = '*' * (mobile.length - 4);
        _maskedMobile = '$start$masked$end';
      } else {
        _maskedMobile = mobile; // fallback if number too short
      }
    });

    if (_otpSent && response['otp_expiry'] != null) {
      final expiryTime = DateTime.tryParse(response['otp_expiry']);
      if (expiryTime != null) {
        final seconds = expiryTime.difference(DateTime.now()).inSeconds;
        _startTimer(seconds > 0 ? seconds : 60);
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.isEmpty) {
      setState(() {
        _message = 'Please enter OTP';
        _isError = true; // FIX: empty field bhi red honi chahiye
      });
      return;
    }

    setState(() => _isLoading = true);
    final response = await _authService.verifyOtp(userEmail, deviceId, _otpController.text);

    // FIX: verify ka success/fail yahin decide karo, aage sab isi pe depend karega
    final bool verifySuccess = response['success'] == true || response['verified'] == true;

    setState(() {
      _isLoading = false;
      _message = response['message'] ??
          (verifySuccess ? 'Device verified successfully' : 'Invalid OTP');
      _isError = !verifySuccess; // FIX: yahi asli fix hai — invalid OTP => red
    });

    if (verifySuccess) {
      final prefs = await SharedPreferences.getInstance();

      final token = response['token']?.toString() ?? '';
      if (token.isNotEmpty) {
        await prefs.setString('authToken', token);
        await prefs.setString('sessionKey', token);
      }

      await prefs.setString('user_email', userEmail);
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('device_id', deviceId);

      // OTP response se baaki data bhi save karo
      final username = response['user']?.toString() ?? '';
      final depotName = response['depot_name']?.toString() ?? '';
      final depotCode = response['depot_code']?.toString() ?? '';
      final appAccess = response['app_access']?.toString() ?? '0';

      if (username.isNotEmpty) await prefs.setString('user', username);
      if (depotName.isNotEmpty) await prefs.setString('depot_name', depotName);
      if (depotCode.isNotEmpty) await prefs.setString('depot_code', depotCode);
      await prefs.setString('app_access', appAccess);

      // Permissions save karo
      final permissions = response['permissions'];
      if (permissions != null && permissions is List && permissions.isNotEmpty) {
        await prefs.setString('permissions', permissions[0].toString());
      }

      if (!mounted) return;

      // PermissionService fetch — try/catch lagao AccessWatcher error ke liye
      try {
        await Provider.of<PermissionService>(context, listen: false)
            .fetchFromBackend();
      } catch (e) {
        debugPrint('PermissionService fetch error: $e');
      }

      if (!mounted) return;
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
          context, '/dashboard', (route) => false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user, size: SizeConfig.adaptiveIconSize(100), color: Colors.blue),
                  SizedBox(height: SizeConfig.adaptiveHeight(16)),
                  Text(
                    'Login',
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(28), fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(8)),
                  Text(
                    _maskedMobile.isNotEmpty
                        ? 'OTP sent to $_maskedMobile'
                        : 'Sending OTP...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.grey[700]),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(32)),
                  if (_otpSent) ...[
                    PinCodeTextField(
                      appContext: context,
                      length: 6,
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(8),
                        fieldHeight: SizeConfig.adaptiveHeight(50),
                        fieldWidth: SizeConfig.adaptiveWidth(45),
                        activeFillColor: Colors.white,
                        inactiveFillColor: Colors.grey.shade100,
                        selectedFillColor: Colors.blue.shade50,
                        activeColor: Colors.blue,
                        inactiveColor: Colors.grey.shade300,
                        selectedColor: Colors.blue,
                      ),
                      enableActiveFill: true,
                      onChanged: (value) {},
                      onCompleted: (value) {
                        // OTP complete then automatically verify karo
                        _verifyOtp();
                      },
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(20)),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12))),
                        ),
                        child: _isLoading
                            ? SizedBox(
                          height: SizeConfig.adaptiveHeight(24),
                          width: SizeConfig.adaptiveWidth(24),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text('Verify OTP', style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.white)),
                      ),
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(16)),
                    if (!_canResend)
                      Text(
                        'Resend OTP in $_secondsRemaining seconds',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    if (_canResend)
                      TextButton(
                        onPressed: _isLoading ? null : _sendOtp,
                        child: const Text('Resend OTP', style: TextStyle(color: Colors.blue)),
                      ),
                  ],
                  SizedBox(height: SizeConfig.adaptiveHeight(20)),
                  if (_message.isNotEmpty)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        // 🔥 FIX: _otpSent ki jagah _isError use ho raha hai
                        color: _isError ? Colors.red[100] : Colors.green[100],
                        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            //  FIX: error pe error icon, success pe check icon
                            _isError ? Icons.error : Icons.check_circle,
                            color: _isError ? Colors.red : Colors.green,
                          ),
                          SizedBox(width: SizeConfig.adaptiveWidth(8)),
                          Flexible(
                              child: Text(_message,
                                  style: TextStyle(
                                      color: _isError
                                          ? Colors.red[800]
                                          : Colors.green[800]))),
                        ],
                      ),
                    ),
                  SizedBox(height: SizeConfig.adaptiveHeight(30)),
                  TextButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (route) => false),
                    child: const Text('Back to Login',
                        style: TextStyle(color: Colors.blue)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}