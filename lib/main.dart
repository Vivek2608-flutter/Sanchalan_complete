import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/services/api_service.dart';
import 'package:qtloads_sanchalan/services/network_service.dart';
import 'package:qtloads_sanchalan/observers/route_access_observer.dart';
import 'package:qtloads_sanchalan/view_models/Dashboard/Opeartions_ViewModel/Stoppage%20Classification/SaveLocationViewModel.dart';
import 'package:qtloads_sanchalan/view_models/Dashboard/Opeartions_ViewModel/Stoppage%20Classification/map_view_model.dart';
import 'package:qtloads_sanchalan/view_models/Masters-ViewModel/DriverMaster/DriverDetailsViewModel.dart';
import 'package:qtloads_sanchalan/views/Dashboard/Operations_Views/Fleet_Status/fleetstatus_view.dart';
import 'package:qtloads_sanchalan/views/Dashboard/Operations_Views/Stoppage%20Classification/map_view.dart';
import 'package:qtloads_sanchalan/views/Dashboard/Operations_Views/Stoppage%20Classification/map_view_screen.dart';
import 'package:qtloads_sanchalan/widgets/GlobalScaffold.dart';
import 'package:qtloads_sanchalan/widgets/InternetStatusBanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'Utils/GlobalPermissionHandler.dart';
import 'Utils/constants.dart';
import 'Utils/size_config.dart';


//view models
import 'observers/access_watcher.dart';
import 'services/permission_service.dart';
import 'observers/global_access_watcher.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/ChallanViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Duties_Allotment/DutiesAllotmentViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Fleet_Status/fleetstatus_viewmodel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Fueling_Activity/FuelingActivityViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/GateActivity_Management_System/GateActivityDetailsViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/GateActivity_Management_System/GateActivityViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Infraction_Activity/InfractionActivityViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Infraction_Activity/InfractionDetailsViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Penalty/penalty_viewmodel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Reports/DriverMemo/driverMemo_viewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/RouteViewModel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/webview_viewmodel.dart';
import 'view_models/Dashboard/Opeartions_ViewModel/Vehicle_Availability/SpareViewModel.dart';
import 'view_models/InApp Update/UpdateViewModel.dart';
import 'view_models/Masters-ViewModel/ConductorMaster/ConductorAddViewModel.dart';
import 'view_models/Masters-ViewModel/ConductorMaster/ConductorDetailsViewModel.dart';
import 'view_models/Masters-ViewModel/ConductorMaster/ConductorVerificationViewModel.dart';
import 'view_models/Masters-ViewModel/ConductorMaster/ConductorViewModel.dart';
import 'view_models/Masters-ViewModel/ConductorMaster/NewConductorVerificationViewModel.dart';
import 'view_models/Masters-ViewModel/ConductorMaster/newConductorViewModel.dart';
import 'view_models/Masters-ViewModel/DriverMaster/DriverAddViewModel.dart';
import 'view_models/Masters-ViewModel/DriverMaster/DriverVerificationViewModel.dart';
import 'view_models/Masters-ViewModel/DriverMaster/DriverViewModel.dart';
import 'view_models/Masters-ViewModel/DriverMaster/NewDriverVerificationViewModel.dart';
import 'view_models/RefreshViewModel.dart';

//views
import 'view_models/inAppUpdateViewModel.dart';
import 'views/Authentication/forgot_password_view.dart';
import 'views/Authentication/login_view.dart';
import 'views/Authentication/signup_view.dart';
import 'views/Dashboard/Master-Dashboard/ConductorMaster/ConductorDetailsPage.dart';
import 'views/Dashboard/Master-Dashboard/ConductorMaster/newConductorUIpage.dart';
import 'views/Dashboard/Master-Dashboard/DriverMaster/DriverVerificationForm.dart';
import 'views/Dashboard/Master-Dashboard/MasterPage.dart';
import 'views/Dashboard/Operations_Views/ChallanPage.dart';
import 'views/Dashboard/Operations_Views/Duties_Allotment/DutiesAllotmentPage.dart';
import 'views/Dashboard/Operations_Views/Fueling_Activities/FuelingActivityPage.dart';
import 'views/Dashboard/Operations_Views/Gate_Activities/GateActivityPage.dart';
import 'views/Dashboard/Operations_Views/Infraction_Activities/InfractionActivityPage.dart';
import 'views/Dashboard/Master-Dashboard/ConductorMaster/ConductorAddPage.dart';
import 'views/Dashboard/Master-Dashboard/ConductorMaster/ConductorVerificationForm.dart';
import 'views/Dashboard/Master-Dashboard/ConductorMaster/ConductorsPage.dart';
import 'views/Dashboard/Master-Dashboard/ConductorMaster/NewConductorVerificationForm.dart';
import 'views/Dashboard/Master-Dashboard/DriverMaster/DriverAddPage.dart';
import 'views/Dashboard/Master-Dashboard/DriverMaster/DriverDetailFormPage.dart';
import 'views/Dashboard/Master-Dashboard/DriverMaster/DriversPage.dart';
import 'views/Dashboard/Master-Dashboard/DriverMaster/NewDriverVerificationForm.dart';
import 'views/Dashboard/Operations_Views/Reports/DriverMemo/driverMemo_view.dart';
import 'views/Dashboard/Operations_Views/RouteMasterPage.dart';
import 'views/Dashboard/Operations_Views/Vehicle_Availability/SparePage.dart';
import 'views/Dashboard/Penalty/penalty_screen.dart';
import 'views/Reports/ReportsPage.dart';
import 'views/dashboard_view.dart';
import 'view_models/Authentication/login_viewmodel.dart';
import 'view_models/Authentication/forgot_password_viewmodel.dart';
import 'view_models/Authentication/signup_viewmodel.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // await dotenv.load(fileName: ".env"); // Make sure this is exactly '.env'
  // print('Google Maps Key: ${dotenv.env['GOOGLE_MAPS_API_KEY']}');

  // Load .env from assets folder
  await dotenv.load(fileName: 'assets/env_file/.env');

  print('Google Maps Key: ${dotenv.env['GOOGLE_MAPS_API_KEY']}');

  AppConstants.setEnvironment('permission'); // or live, uat, local, etc.
  final loginVM = LoginViewModel();
  await loginVM.checkLoginStatus();
  await loginVM.loadUserEmail();
  await Firebase.initializeApp();
  Future<String> getUserToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken') ?? '';
  }
  final token = await getUserToken();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AccessWatcher()),
        ChangeNotifierProvider(create: (_) => NetworkService()..initialize()),
        ChangeNotifierProvider(create: (_) => loginVM),
        ChangeNotifierProvider(create: (_) => PermissionService()..fetchFromBackend()),
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => ForgotPasswordViewModel()),
        ChangeNotifierProvider(create: (_) => SignUpViewModel()),
        ChangeNotifierProvider(create: (_) => DutiesAllotmentViewModel()),
        ChangeNotifierProvider(create: (_) => GateActivityViewModel()),
        ChangeNotifierProvider(create: (_) => GateActivityDetailsViewModel()),
        ChangeNotifierProvider(create: (_) => FuelingActivityViewModel()),
        ChangeNotifierProvider(create: (_) => InfractionActivityViewModel()),
        ChangeNotifierProvider(create: (_) => InfractionDetailsViewModel()),
        ChangeNotifierProvider(create: (_) => ChallanViewModel()),
        ChangeNotifierProvider(create: (_) => RefreshViewModel()),
        ChangeNotifierProvider(create: (_) => InAppUpdateViewModel()),
        ChangeNotifierProvider(create: (_) => RouteViewModel()),
        ChangeNotifierProvider(create: (_) => DriverViewModel()),
        ChangeNotifierProvider(create: (_) => DriverDetailsViewModel()),
        ChangeNotifierProvider(create: (_) => DriverVerificationViewModel()),
        ChangeNotifierProvider(create: (_) => NewDriverVerificationViewModel()),
        ChangeNotifierProvider(create: (_) => DriverAddViewModel()),
        ChangeNotifierProvider(create: (_) => ConductorViewModel()),
        ChangeNotifierProvider(create: (_) => ConductorDetailsViewModel()),
        ChangeNotifierProvider(create: (_) => ConductorVerificationViewModel()),
        ChangeNotifierProvider(create: (_) => NewConductorVerificationViewModel()),
        ChangeNotifierProvider(create: (_) => ConductorAddViewModel()),
        ChangeNotifierProvider(create: (_) => NewConductorViewModel()),
        ChangeNotifierProvider(create: (_) => SpareViewModel()),
        ChangeNotifierProvider(create: (_) => PenaltyViewModel()),
        ChangeNotifierProvider(create: (_) => FleetStatusViewModel()),
        ChangeNotifierProvider(create: (_) => DriverMemoViewModel()),
        ChangeNotifierProvider(create: (_) => WebViewViewModel()),
        ChangeNotifierProvider(create: (_) => MapViewModel(),),
        ChangeNotifierProvider(create: (_) => SaveLocationViewModel(),),
        // ChangeNotifierProvider(
        // create: (_) => SaveLocationViewModel(
        // apiUrl: 'https://dtc.qtloads.com/camapi/webapi/testing-live-app/stoppage_planer.php',
        // encryptionKey: 'dtcBusStopSecureKey2025abcd@#123',
        // bearerToken: token, // fetch dynamically
        // ),)

      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  final RouteObserver<PageRoute> _routeObserver = RouteObserver<PageRoute>();

  @override
  Widget build(BuildContext context) {
    return GlobalAccessWatcher(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorObservers: [RouteAccessObserver()],
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => GlobalScaffold(child: SplashScreen()),
          '/login': (context) => GlobalScaffold(child: LoginView()),
          '/dashboard': (context) => GlobalScaffold(child: DashboardView()),
          '/forgot-password': (context) => GlobalScaffold(child: ForgotPasswordView()),
          '/signup': (context) => GlobalScaffold(child: SignUpView()),
          '/duties-allotment': (context) => GlobalScaffold(child: DutiesAllotmentPage()),
          '/gate-activity': (context) => GlobalScaffold(child: GateActivityPage()),
          '/fueling-activity': (context) => GlobalScaffold(child: FuelingActivityPage()),
          '/infraction-activity': (context) => GlobalScaffold(child: InfractionActivityPage()),
          '/challan': (context) => GlobalScaffold(child: ChallanPage()),
          '/route-master': (context) => GlobalScaffold(child: RouteMasterPage()),
          '/master': (context) => GlobalScaffold(child: MasterPage()),
          '/driver': (context) => GlobalScaffold(child: DriversPage()),
          '/driver-detail': (context) => GlobalScaffold(child: DriverDetailsPage()),
          '/driver-verification': (context) => GlobalScaffold(child: DriverVerificationForm()),
          '/new-driver-verification': (context) => GlobalScaffold(child: NewDriverVerificationForm()),
          '/add-driver': (context) => GlobalScaffold(child: DriverAddPage()),
          '/conductor': (context) => GlobalScaffold(child: ConductorsPage()),
          '/conductor-detail': (context) => GlobalScaffold(child: ConductorDetailsPage()),
          '/conductor-verification': (context) => GlobalScaffold(child: ConductorVerificationForm()),
          '/new-conductor-verification': (context) => GlobalScaffold(child: NewConductorVerificationForm()),
          '/add-conductor': (context) => GlobalScaffold(child: ConductorAddPage()),
          '/new-conductorUI': (context) => GlobalScaffold(child: NewConductorUIPage()),
          '/spare': (context) => GlobalScaffold(child: SpareVehiclePage()),
          '/penalty': (context) => GlobalScaffold(child: PenaltyScreen()),
          '/fleetstatus': (context) => GlobalScaffold(child: FleetStatusScreen()),
          '/reports': (context) => GlobalScaffold(child: ReportsPage()),
          '/driverMemo': (context) => GlobalScaffold(child: DriverMemoPage()),
          '/webstoppage': (context) => GlobalScaffold(child: WebViewPage()),
          '/stoppage': (context) => GlobalScaffold(child: MapScreen()),

        },
      ),
    );
  }
}


class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with WidgetsBindingObserver {
  bool _checkingPermissions = false;

  bool _isCheckingUpdate = false;
  bool _hasNavigated = false;



  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startAppFlow();
  }

  Future<void> _startAppFlow() async {
    await GlobalPermissionHandler.requestAllPermissions();
    InternetStatusBanner();
    await _checkForUpdate(); // Only continue if no update is required
  }


  Future<void> _checkLoginStatus() async {
    if (_hasNavigated) return;

    await Future.delayed(Duration(seconds: 2)); // optional splash delay
    final isLoggedIn = await Provider.of<LoginViewModel>(context, listen: false).checkLoginStatus();

    _hasNavigated = true;
    Navigator.pushReplacementNamed(context, isLoggedIn ? '/dashboard' : '/login');
  }

///old running code
  // Future<void> _checkForUpdate() async {
  //   try {
  //     final updateInfo = await InAppUpdate.checkForUpdate();
  //
  //     if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
  //       print("Update available");
  //
  //       if (updateInfo.immediateUpdateAllowed) {
  //         // Block until update is completed
  //         await InAppUpdate.performImmediateUpdate();
  //       } else {
  //         // Immediate update not allowed — show dialog & block app use
  //         _showMandatoryUpdateDialog();
  //       }
  //     } else {
  //       print("No update available.");
  //     }
  //   } catch (e) {
  //     print("Update check failed: $e");
  //     // Optionally block usage or show error dialog
  //   }
  // }

  Future<void> _checkForUpdate() async {
    _isCheckingUpdate = true;
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        if (updateInfo.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        } else {
          _showMandatoryUpdateDialog();
          return; // Don't continue
        }
      } else {
        print("No update available.");
        await _checkLoginStatus();
      }
    } catch (e) {
      print("Update check failed: $e");
      await _checkLoginStatus(); // Proceed anyway
    }
    _isCheckingUpdate = false;
  }

  void _showMandatoryUpdateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Update Required'),
        content: const Text('You must update the app to continue.'),
        actions: [
          TextButton(
            onPressed: () async {
              final url = 'https://play.google.com/store/apps/details?id=com.flutter.qtloads_sanchalan';
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              }
              // Don't pop or exit, wait for resume
            },
            child: const Text('Update Now'),
          ),
        ],
      ),
    );
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_hasNavigated && !_isCheckingUpdate) {
      _checkForUpdate(); // Recheck update after returning from Play Store
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min, // Keeps children at their natural size
              children: [
                SizedBox(
                  width: SizeConfig.adaptiveWidth(300),
                  height: SizeConfig.adaptiveHeight(250),
                  // width: MediaQuery.of(context).size.width, // Full screen width
                  // height: 500, // Adjust height as needed
                  child: Image.asset(
                    'assets/images/Sanchalan_Splash.png',
                    // height: SizeConfig.adaptiveHeight(200.0),
                    // width: SizeConfig.adaptiveWidth(200.0),
                    fit: BoxFit.cover, // Ensures the image scales proportionally
                  ),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(30)),
                SizedBox(
                  width: SizeConfig.adaptiveHeight(40),
                  height: SizeConfig.adaptiveWidth(40),
                  child: CircularProgressIndicator(
                    strokeWidth: SizeConfig.adaptiveWidth(3),
                  ),
                    // CircularProgressIndicator(),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Powered by QTLoads",
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(18),
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(10)),
                  Text(
                    "© 2025 QTLoads Tech & Transit Pvt. Ltd.",
                    style: TextStyle(
                      fontSize: SizeConfig.adaptiveFontSize(16),
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

