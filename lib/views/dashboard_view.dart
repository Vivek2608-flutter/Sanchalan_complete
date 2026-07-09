import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/views/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Utils/size_config.dart';
import '../models/InApp Update/UpdateModel.dart';
import '../services/authentication_service.dart';
import '../services/network_service.dart';
import '../services/permission_service.dart';
import '../view_models/InApp Update/UpdateViewModel.dart';
import '../widgets/RefreshWidget.dart';
import '../widgets/update_dialog.dart';

class DashboardView extends StatefulWidget {
  @override
  _DashboardViewState createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> with WidgetsBindingObserver {
  String depotName = 'Dashboard';
  String userName = 'Welcome, User!';
  final UpdateViewModel _updateViewModel = UpdateViewModel();
  String appVersion = "";
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    DashboardHomePage();
    if (index == 3) {
      _showLogoutBottomSheet();
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  final List<Widget> _pages = [
    DashboardHomePage(),
    Center(child: Text("Profile Page")),
    SettingsPage(),

  ];

  @override
  void initState() {
    super.initState();
    //_validateToken();
    _loadUserData();
    _loadVersion();
    WidgetsBinding.instance.addObserver(this);
    _checkForUpdate(); // Initial check
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _checkForUpdate();
    // });
    // final updateViewModel = UpdateViewModel();
    // updateViewModel.checkForSuccessfulUpdate(context);

  }
  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();

    if (mounted) {
      setState(() {
        appVersion = info.version;
      });
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkForUpdate(); // Check again when returning from Play Store
    }
  }


  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('user') ?? '';
    final depot = prefs.getString('depot_name') ?? '';

    setState(() {
      userName = user;
      depotName = depot;
    });
  }


  Future<void> _checkForUpdate() async {
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        if (updateInfo.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        } else {
          _showMandatoryUpdateDialog();
        }
      }
    } catch (e) {
      print('Update check failed: $e');
    }
  }

  void _showMandatoryUpdateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Update Required'),
        content: const Text(
            'You must update the app to continue using it. Tap below to update now.'),
        actions: [
          TextButton(
            onPressed: () async {
              final url = Uri.parse(
                  'https://play.google.com/store/apps/details?id=com.flutter.qtloads_sanchalan');

              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
                // ❌ DO NOT call SystemNavigator.pop() or exit(0)
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not open the Play Store')),
                );
              }
            },
            child: const Text('Update Now'),
          ),
        ],
      ),
    );
  }



  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showLogoutBottomSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(20))),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.exit_to_app, size: SizeConfig.adaptiveIconSize(50), color: Colors.redAccent),
              SizedBox(height: SizeConfig.adaptiveHeight(10)),
              Text(
                "Logout",
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(22),
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(10)),
              Text(
                "Are you sure you want to logout?",
                style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(20)),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(14)),
                        backgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10)),
                        ),
                      ),
                      child: Text("Cancel", style: TextStyle(color: Colors.black)),
                    ),
                  ),
                  SizedBox(width: SizeConfig.adaptiveWidth(10)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close bottom sheet
                        _logout(); // Perform logout action
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(14)),
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10)),
                        ),
                      ),
                      child: Text("Logout", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(10)),
            ],
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF00559D),
        title: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: SizeConfig.adaptiveRadius(20),
                    backgroundColor: Colors.grey.shade200,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/Sanchalan_Splash.png',
                        fit: BoxFit.cover,
                        width: SizeConfig.adaptiveRadius(100),
                        height: SizeConfig.adaptiveRadius(100),
                      ),
                    ),
                  ),
                  SizedBox(width: SizeConfig.adaptiveWidth(10)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        depotName,
                        style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(20),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        userName,
                        style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(16),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  "assets/icons/play.png",
                  width: 22,
                  height: 22,
                ),
                Text(
                  "v$appVersion",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: SizeConfig.adaptiveFontSize(9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: SizeConfig.adaptiveRadius(10),
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(icon: LucideIcons.home, label: 'Home', index: 0),
            _buildNavItem(icon: LucideIcons.user2, label: 'Profile', index: 1),
            _buildNavItem(icon: LucideIcons.settings2, label: 'Setting', index: 2),
            _buildNavItem(icon: LucideIcons.logOut, label: 'Logout', index: 3),
          ],
        ),
      ),
    );
  }
  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(10), horizontal: isSelected ? SizeConfig.adaptiveWidth(20) : SizeConfig.adaptiveWidth(6)),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blueAccent.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(
                icon,
                key: ValueKey<bool>(isSelected), // Ensures the icon updates
                size: isSelected ? SizeConfig.adaptiveSize(26) : SizeConfig.adaptiveSize(22),
                color: isSelected ? Colors.blueAccent : Colors.grey,
              ),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(2)),
            AnimatedDefaultTextStyle(
              duration: Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: isSelected ? SizeConfig.adaptiveFontSize(12) : SizeConfig.adaptiveFontSize(11),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.blueAccent : Colors.grey,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

}

class DashboardHomePage extends StatefulWidget {
  @override
  _DashboardHomePageState createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> with WidgetsBindingObserver {
  final List<String> items = [
    'Master', 'Duties Allotment', 'Gate Activity', 'Fueling', 'Infraction', 'Penalty', 'Vehicle Availability',
    'Fleet Status','Reports','Bus Stop Classification','Stoppage Planner','Stoppage List','Fueling Summary'
  ];

  final List<IconData> icons = [
    Icons.people, Icons.account_tree_sharp, Icons.business,
    Icons.local_gas_station, Icons.warning, Icons.pending_actions_rounded, Icons.bus_alert_rounded,
    Icons.ad_units_rounded,Icons.bar_chart, Icons.location_pin, Icons.my_location_rounded,Icons.directions_bus_rounded,
    Icons.gas_meter_rounded
  ];

  final List<Gradient> gradients = [
    LinearGradient(colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade400]),
    LinearGradient(colors: [Colors.teal.shade700, Colors.teal.shade400]),
    LinearGradient(colors: [Colors.blueAccent.shade700, Colors.blueAccent.shade400]),
    LinearGradient(colors: [Colors.green.shade700, Colors.greenAccent.shade400]),
    LinearGradient(colors: [Colors.deepOrange.shade700, Colors.deepOrangeAccent.shade400]),
    LinearGradient(colors: [Colors.amber.shade700, Colors.amberAccent.shade400]),
    LinearGradient(colors: [Colors.purple.shade700, Colors.purpleAccent.shade400]),
    LinearGradient(colors: [Colors.yellow.shade700, Colors.yellowAccent.shade400]),
    LinearGradient(colors: [Colors.indigo.shade700, Colors.indigoAccent.shade400]),
    LinearGradient(colors: [Colors.cyan.shade700, Colors.cyanAccent.shade400]),
    LinearGradient(colors: [Colors.brown.shade700, Colors.brown.shade400]),
    LinearGradient(colors: [Colors.lime.shade700, Colors.limeAccent.shade400]),
    LinearGradient(colors: [Colors.lightGreen, Colors.lightGreenAccent.shade400]),

  ];

  final List<String> routes = [
    '/master', '/duties-allotment', '/gate-activity',
    '/fueling-activity', '/infraction-activity', '/penalty', '/spare',
    '/fleetstatus','/reports','/webstoppage','/stoppage','/stop_list','/fuel_summary'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load permissions from local storage, then fetch from backend

    Future.microtask(() async {
      final permissionService = context.read<PermissionService>();
      await permissionService.loadFromPrefs();
      await permissionService.fetchFromBackend();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<PermissionService>().fetchFromBackend();
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionService>().permissions;

    final allowedIndices = List.generate(items.length, (i) => i)
        .where((i) => permissions.contains(i))
        .toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context.read<PermissionService>().fetchFromBackend(),
        child: permissions.isEmpty
            ? ListView(
          physics: AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: SizeConfig.adaptiveHeight(150)),
            Center(
              child: Text(
                "No modules assigned.",
                style: TextStyle(
                  fontSize: SizeConfig.adaptiveFontSize(18),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        )
            : Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.adaptiveWidth(12),
            vertical: SizeConfig.adaptiveHeight(12),
          ),
          child: GridView.builder(
            itemCount: allowedIndices.length,
            physics: AlwaysScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final i = allowedIndices[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.pushNamed(context, routes[i]);
                },
                child: Container(
                  decoration: BoxDecoration(
                    gradient: gradients[i],
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(SizeConfig.adaptiveHeight(10)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icons[i],
                        color: Colors.white,
                        size: SizeConfig.adaptiveSize(34),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(10)),
                      Text(
                        items[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(13),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

  }
}
