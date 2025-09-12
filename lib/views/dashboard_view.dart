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
    WidgetsBinding.instance.addObserver(this);
    _checkForUpdate(); // Initial check
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _checkForUpdate();
    // });
    // final updateViewModel = UpdateViewModel();
    // updateViewModel.checkForSuccessfulUpdate(context);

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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // CircleAvatar(
                //   backgroundImage: AssetImage('assets/images/Sanchalan1.png'),
                //   // radius: SizeConfig.adaptiveRadius(20),
                //   radius: SizeConfig.adaptiveRadius(MediaQuery.of(context).size.width * 0.1),
                //
                // ),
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
                        fontWeight: FontWeight.normal,
                        color: Colors.white,
                      ),
                    ),
                  ],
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
        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(10), horizontal: isSelected ? SizeConfig.adaptiveWidth(20) : SizeConfig.adaptiveWidth(10)),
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
                size: isSelected ? SizeConfig.adaptiveSize(30) : SizeConfig.adaptiveSize(24),
                color: isSelected ? Colors.blueAccent : Colors.grey,
              ),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(4)),
            AnimatedDefaultTextStyle(
              duration: Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: isSelected ? SizeConfig.adaptiveFontSize(16) : SizeConfig.adaptiveFontSize(14),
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




///old running code 14-07-2025
// class DashboardHomePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final List<String> items = [
//       'Master',
//       'Duties Allotment',
//       'Gate Activity',
//       'Fueling',
//       'Infraction',
//       'Penalty',
//       'Vehicle Availability',
//       'Fleet Status'
//       // 'Route Master',
//     ];
//
//     final List<IconData> icons = [
//       Icons.people,
//       Icons.account_tree_sharp,
//       Icons.business,
//       Icons.local_gas_station,
//       Icons.warning,
//       Icons.pending_actions_rounded,
//       Icons.bus_alert_rounded,
//       Icons.ad_units_rounded,
//       // Icons.map,
//     ];
//
//     final List<Gradient> gradients = [
//       LinearGradient(colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade400]),
//       LinearGradient(colors: [Colors.teal.shade700, Colors.teal.shade400]),
//       LinearGradient(colors: [Colors.blueAccent.shade700, Colors.blueAccent.shade400]),
//       LinearGradient(colors: [Colors.green.shade700, Colors.greenAccent.shade400]),
//       LinearGradient(colors: [Colors.deepOrange.shade700, Colors.deepOrangeAccent.shade400]),
//       LinearGradient(colors: [Colors.amber.shade700, Colors.amberAccent.shade400]),
//       LinearGradient(colors: [Colors.purple.shade700, Colors.purpleAccent.shade400]),
//       LinearGradient(colors: [Colors.yellow.shade700, Colors.yellowAccent.shade400]),
//       // LinearGradient(colors: [Colors.lightBlue.shade700, Colors.lightBlueAccent.shade400]),
//     ];
//
//     return Scaffold(
//       // appBar: AppBar(
//       //   title: Text(
//       //     'Dashboard',
//       //     style: TextStyle(
//       //       fontSize: SizeConfig.adaptiveFontSize(22),
//       //       fontWeight: FontWeight.bold,
//       //       color: Colors.black, // Changed to black for better contrast
//       //     ),
//       //   ),
//       //   centerTitle: true,
//       //   elevation: 0, // Keeps it flat
//       //   backgroundColor: Colors.transparent, // Removes the background color
//       // ),
//       body: Container(
//         padding: EdgeInsets.symmetric(
//           horizontal: SizeConfig.adaptiveWidth(16),
//           vertical: SizeConfig.adaptiveHeight(16),
//         ),
//
//         decoration: BoxDecoration(color: Colors.blueGrey.shade50),
//         child: GridView.builder(
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2,
//             crossAxisSpacing: 16,
//             mainAxisSpacing: 16,
//             childAspectRatio: 1,
//           ),
//           itemCount: items.length,
//           itemBuilder: (context, index) {
//             return GestureDetector(
//               onTap: () {
//                 final routes = [
//                   '/master',
//                   '/duties-allotment',
//                   '/gate-activity',
//                   '/fueling-activity',
//                   '/infraction-activity',
//                   '/penalty',
//                   '/spare',
//                   '/fleetstatus',
//                   // '/route-master',
//                 ];
//                 Navigator.pushNamed(context, routes[index]);
//
//                 // final selectedRoute = routes[index];
//                 //
//                 // if (selectedRoute == '/penalty') {
//                 //   showDialog(
//                 //     context: context,
//                 //     builder: (context) => AlertDialog(
//                 //       title: Text("Notice"),
//                 //       content: Text("This feature is currently under development."),
//                 //       actions: [
//                 //         TextButton(
//                 //           onPressed: () => Navigator.pop(context),
//                 //           child: Text("OK"),
//                 //         ),
//                 //       ],
//                 //     ),
//                 //   );
//                 // } else {
//                 //   Navigator.pushNamed(context, selectedRoute);
//                 // }
//               },
//               child: Container(
//                 decoration: BoxDecoration(
//                   gradient: gradients[index],
//                   borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.2),
//                       blurRadius: SizeConfig.adaptiveRadius(10),
//                       offset: Offset(0, 5),
//                     )
//                   ],
//                 ),
//                 child: Padding(
//                   padding: EdgeInsets.all(SizeConfig.adaptiveHeight(8)),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     mainAxisSize: MainAxisSize.min, // Add this
//                     children: [
//                       Flexible( // <-- wrap icon with Flexible
//                         child: Icon(
//                           icons[index],
//                           color: Colors.white,
//                           size: SizeConfig.adaptiveSize(50),
//                         ),
//                       ),
//                       SizedBox(height: SizeConfig.adaptiveHeight(8)),
//                       Flexible( // <-- wrap text too
//                         child: Text(
//                           items[index],
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             fontSize: SizeConfig.adaptiveFontSize(16),
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
///this code is live 31-07-2025
// class DashboardHomePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final List<String> items = [
//       'Master',
//       'Duties Allotment',
//       'Gate Activity',
//       'Fueling',
//       'Infraction',
//       'Penalty',
//       'Vehicle Availability',
//       'Fleet Status',
//       //'Reports',
//     ];
//
//     final List<IconData> icons = [
//       Icons.people,
//       Icons.account_tree_sharp,
//       Icons.business,
//       Icons.local_gas_station,
//       Icons.warning,
//       Icons.pending_actions_rounded,
//       Icons.bus_alert_rounded,
//       Icons.ad_units_rounded,
//      // Icons.bar_chart,
//     ];
//
//     final List<Gradient> gradients = [
//       LinearGradient(colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade400]),
//       LinearGradient(colors: [Colors.teal.shade700, Colors.teal.shade400]),
//       LinearGradient(colors: [Colors.blueAccent.shade700, Colors.blueAccent.shade400]),
//       LinearGradient(colors: [Colors.green.shade700, Colors.greenAccent.shade400]),
//       LinearGradient(colors: [Colors.deepOrange.shade700, Colors.deepOrangeAccent.shade400]),
//       LinearGradient(colors: [Colors.amber.shade700, Colors.amberAccent.shade400]),
//       LinearGradient(colors: [Colors.purple.shade700, Colors.purpleAccent.shade400]),
//       LinearGradient(colors: [Colors.yellow.shade700, Colors.yellowAccent.shade400]),
//       //LinearGradient(colors: [Colors.indigo.shade700, Colors.indigoAccent.shade400]),
//     ];
//
//     final List<String> routes = [
//       '/master',
//       '/duties-allotment',
//       '/gate-activity',
//       '/fueling-activity',
//       '/infraction-activity',
//       '/penalty',
//       '/spare',
//       '/fleetstatus',
//       //'/reports',
//     ];
//
//     return Scaffold(
//       backgroundColor: Colors.blueGrey.shade50,
//       body: Padding(
//         padding: EdgeInsets.symmetric(
//           horizontal: SizeConfig.adaptiveWidth(12),
//           vertical: SizeConfig.adaptiveHeight(12),
//         ),
//         child: GridView.builder(
//           itemCount: items.length,
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 3,
//             crossAxisSpacing: 14,
//             mainAxisSpacing: 14,
//             childAspectRatio: 0.95,
//           ),
//           itemBuilder: (context, index) {
//             return InkWell(
//               borderRadius: BorderRadius.circular(16),
//               onTap: () {
//                 Navigator.pushNamed(context, routes[index]);
//               },
//               child: Container(
//                 decoration: BoxDecoration(
//                   gradient: gradients[index],
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.15),
//                       blurRadius: 6,
//                       offset: Offset(0, 3),
//                     )
//                   ],
//                 ),
//                 padding: EdgeInsets.all(SizeConfig.adaptiveHeight(12)),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       icons[index],
//                       color: Colors.white,
//                       size: SizeConfig.adaptiveSize(34),
//                     ),
//                     SizedBox(height: SizeConfig.adaptiveHeight(10)),
//                     Text(
//                       items[index],
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: SizeConfig.adaptiveFontSize(13),
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

///circular cards dashboard 2025-07-25
// class DashboardHomePage extends StatefulWidget {
//   @override
//   _DashboardHomePageState createState() => _DashboardHomePageState();
// }
//
// class _DashboardHomePageState extends State<DashboardHomePage> {
//   int tappedIndex = -1;
//
//   @override
//   Widget build(BuildContext context) {
//     SizeConfig.init(context);
//
//     final List<String> items = [
//       'Master',
//       'Duties Allotment',
//       'Gate Activity',
//       'Fueling',
//       'Infraction',
//       'Penalty',
//       'Vehicle Availability',
//       'Fleet Status',
//     ];
//
//     final List<IconData> icons = [
//       Icons.people,
//       Icons.account_tree_sharp,
//       Icons.business,
//       Icons.local_gas_station,
//       Icons.warning,
//       Icons.pending_actions_rounded,
//       Icons.bus_alert_rounded,
//       Icons.ad_units_rounded,
//     ];
//
//     final List<Gradient> gradients = [
//       LinearGradient(colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade400]),
//       LinearGradient(colors: [Colors.teal.shade700, Colors.teal.shade400]),
//       LinearGradient(colors: [Colors.blueAccent.shade700, Colors.blueAccent.shade400]),
//       LinearGradient(colors: [Colors.green.shade700, Colors.greenAccent.shade400]),
//       LinearGradient(colors: [Colors.deepOrange.shade700, Colors.deepOrangeAccent.shade400]),
//       LinearGradient(colors: [Colors.amber.shade700, Colors.amberAccent.shade400]),
//       LinearGradient(colors: [Colors.purple.shade700, Colors.purpleAccent.shade400]),
//       LinearGradient(colors: [Colors.yellow.shade700, Colors.yellowAccent.shade400]),
//     ];
//
//     final List<String> routes = [
//       '/master',
//       '/duties-allotment',
//       '/gate-activity',
//       '/fueling-activity',
//       '/infraction-activity',
//       '/penalty',
//       '/spare',
//       '/fleetstatus',
//     ];
//
//     return Scaffold(
//       backgroundColor: Colors.blueGrey.shade50,
//       body: Padding(
//         padding: EdgeInsets.symmetric(
//           horizontal: SizeConfig.adaptiveWidth(12),
//           vertical: SizeConfig.adaptiveHeight(12),
//         ),
//         child: GridView.builder(
//           itemCount: items.length,
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 3,
//             crossAxisSpacing: 14,
//             mainAxisSpacing: 14,
//             childAspectRatio: 1.0,
//           ),
//           itemBuilder: (context, index) {
//             return GestureDetector(
//               onTapDown: (_) {
//                 setState(() => tappedIndex = index);
//               },
//               onTapUp: (_) {
//                 setState(() => tappedIndex = -1);
//                 Future.delayed(Duration(milliseconds: 120), () {
//                   Navigator.pushNamed(context, routes[index]);
//                 });
//               },
//               onTapCancel: () {
//                 setState(() => tappedIndex = -1);
//               },
//               child: AnimatedScale(
//                 scale: tappedIndex == index ? 0.93 : 1.0,
//                 duration: Duration(milliseconds: 120),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     gradient: gradients[index],
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.15),
//                         blurRadius: 8,
//                         offset: Offset(0, 3),
//                       ),
//                     ],
//                   ),
//                   padding: EdgeInsets.all(SizeConfig.adaptiveHeight(12)),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         icons[index],
//                         color: Colors.white,
//                         size: SizeConfig.adaptiveSize(32),
//                       ),
//                       SizedBox(height: SizeConfig.adaptiveHeight(10)),
//                       Text(
//                         items[index],
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           fontSize: SizeConfig.adaptiveFontSize(12),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }




///user permission wise dashboard page

class DashboardHomePage extends StatefulWidget {
  @override
  _DashboardHomePageState createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> with WidgetsBindingObserver {
  final List<String> items = [
    'Master', 'Duties Allotment', 'Gate Activity', 'Fueling', 'Infraction', 'Penalty', 'Vehicle Availability',
    'Fleet Status','Reports','Bus Stop Classification','Stoppage Planner'
  ];

  final List<IconData> icons = [
    Icons.people, Icons.account_tree_sharp, Icons.business,
    Icons.local_gas_station, Icons.warning, Icons.pending_actions_rounded, Icons.bus_alert_rounded,
    Icons.ad_units_rounded,Icons.bar_chart, Icons.location_pin, Icons.my_location_rounded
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

  ];

  final List<String> routes = [
    '/master', '/duties-allotment', '/gate-activity',
    '/fueling-activity', '/infraction-activity', '/penalty', '/spare',
    '/fleetstatus','/reports','/webstoppage','/stoppage'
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
                  padding: EdgeInsets.all(SizeConfig.adaptiveHeight(12)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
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
