// import 'package:animate_do/animate_do.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:provider/provider.dart';
// import 'package:qtloads_sanchalan/Utils/size_config.dart';
// import '../view_models/inAppUpdateViewModel.dart';
//
// class InAppUpdateScreen extends StatefulWidget {
//   const InAppUpdateScreen({super.key});
//
//   @override
//   State<InAppUpdateScreen> createState() => _InAppUpdateScreenState();
// }
//
// class _InAppUpdateScreenState extends State<InAppUpdateScreen> {
//   bool useFlexibleUpdate = true; // Toggle to switch update type (flexible/immediate)
//
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() {
//       final viewModel = Provider.of<InAppUpdateViewModel>(context, listen: false);
//       viewModel.checkAndUpdateApp();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final viewModel = Provider.of<InAppUpdateViewModel>(context);
//
//     return Scaffold(
//       backgroundColor: Colors.blueGrey.shade900,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: SizeConfig.adaptiveSize(20)),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           "Software Update",
//           style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
//         ),
//         actions: [
//           Padding(
//             padding: EdgeInsets.only(right: SizeConfig.adaptiveWidth(12)),
//             child: Row(
//               children: [
//                 Text(
//                   "Flexible",
//                   style: GoogleFonts.poppins(color: Colors.white70, fontSize: SizeConfig.adaptiveFontSize(14)),
//                 ),
//                 Switch(
//                   activeColor: Colors.tealAccent,
//                   value: useFlexibleUpdate,
//                   onChanged: (val) {
//                     setState(() {
//                       useFlexibleUpdate = val;
//                     });
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//
//
//       body: Column(
//         children: [
//           Expanded(
//             child: SingleChildScrollView(
//               padding: EdgeInsets.symmetric(
//                 horizontal: SizeConfig.adaptiveWidth(20.0),
//                 vertical: SizeConfig.adaptiveHeight(20.0),
//               ),
//               child: Center(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Hero(
//                       tag: "update_icon",
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 600),
//                         curve: Curves.easeInOut,
//                         padding: SizeConfig.adaptivePadding(20.0),
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           gradient: viewModel.updateInfo.isUpdateAvailable
//                               ? const LinearGradient(colors: [Colors.greenAccent, Colors.teal])
//                               : LinearGradient(colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade900]),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.2),
//                               blurRadius: SizeConfig.adaptiveRadius(10),
//                               spreadRadius: SizeConfig.adaptiveRadius(5),
//                             ),
//                           ],
//                         ),
//                         child: Icon(
//                           viewModel.updateInfo.isUpdateAvailable ? Icons.system_update : Icons.check_circle,
//                           size: SizeConfig.adaptiveSize(80),
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
//
//                     FadeInUp(
//                       duration: const Duration(milliseconds: 500),
//                       child: Container(
//                         padding: SizeConfig.adaptivePadding(20),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(20)),
//                           border: Border.all(color: Colors.white.withOpacity(0.2)),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Text(
//                               viewModel.updateInfo.isUpdateAvailable
//                                   ? "New Update Available! 🎉"
//                                   : "You're Up-to-Date ✅",
//                               style: GoogleFonts.poppins(
//                                 fontSize: SizeConfig.adaptiveFontSize(22),
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                             SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
//                             if (viewModel.updateInfo.message != null)
//                               Text(
//                                 viewModel.updateInfo.message!,
//                                 textAlign: TextAlign.center,
//                                 style: GoogleFonts.poppins(
//                                   fontSize: SizeConfig.adaptiveFontSize(16),
//                                   color: Colors.white70,
//                                 ),
//                               ),
//                             SizedBox(height: SizeConfig.adaptiveHeight(12)),
//                             Text(
//                               "Current Version: ${viewModel.updateInfo.currentVersion ?? 'N/A'}",
//                               style: GoogleFonts.poppins(
//                                 fontSize: SizeConfig.adaptiveFontSize(16),
//                                 color: Colors.white70,
//                               ),
//                             ),
//                             SizedBox(height: SizeConfig.adaptiveHeight(12)),
//                             Text(
//                               "Release Notes : \n ${viewModel.updateInfo.releaseNotes ?? 'N/A'}",
//                               style: GoogleFonts.poppins(
//                                 fontSize: SizeConfig.adaptiveFontSize(16),
//                                 color: Colors.white70,
//                               ),
//                             ),
//                             if (viewModel.updateInfo.isUpdateAvailable) ...[
//                               SizedBox(height: SizeConfig.adaptiveHeight(8)),
//                               Text(
//                                 "Latest Version: ${viewModel.updateInfo.latestVersion ?? 'N/A'}",
//                                 style: GoogleFonts.poppins(
//                                   fontSize: SizeConfig.adaptiveFontSize(16),
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.greenAccent,
//                                 ),
//                               ),
//                               SizedBox(height: SizeConfig.adaptiveHeight(8)),
//                               Text(
//                                 "Release Notes:",
//                                 style: GoogleFonts.poppins(
//                                   fontSize: SizeConfig.adaptiveFontSize(16),
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.white70,
//                                 ),
//                               ),
//                               SizedBox(height: SizeConfig.adaptiveHeight(4)),
//                               Text(
//                                 viewModel.updateInfo.releaseNotes ?? "No details available.",
//                                 textAlign: TextAlign.center,
//                                 style: GoogleFonts.poppins(
//                                   fontSize: SizeConfig.adaptiveFontSize(14),
//                                   color: Colors.white70,
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                       ),
//                     ),
//
//                     SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
//
//                     if (useFlexibleUpdate && viewModel.flexibleUpdateDownloaded)
//                       Padding(
//                         padding: EdgeInsets.only(bottom: SizeConfig.adaptiveHeight(100)),
//                         child: Column(
//                           children: [
//                             Padding(
//                               padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20)),
//                               child: Text(
//                                 "Update downloaded. Please restart the app to apply the update.",
//                                 textAlign: TextAlign.center,
//                                 style: GoogleFonts.poppins(
//                                   color: Colors.white70,
//                                   fontSize: SizeConfig.adaptiveFontSize(16),
//                                 ),
//                               ),
//                             ),
//                             SizedBox(height: SizeConfig.adaptiveHeight(20)),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//
//           // Fixed Button
//           Padding(
//             padding: EdgeInsets.only(
//               bottom: SizeConfig.adaptiveHeight(20),
//               left: SizeConfig.adaptiveWidth(20),
//               right: SizeConfig.adaptiveWidth(20),
//             ),
//             child: useFlexibleUpdate && viewModel.flexibleUpdateDownloaded
//                 ? ElevatedButton.icon(
//               onPressed: () {
//                 SystemNavigator.pop(); // Close the app
//               },
//               icon: const Icon(Icons.restart_alt, color: Colors.white),
//               label: Text(
//                 "Restart App",
//                 style: GoogleFonts.poppins(
//                   fontSize: SizeConfig.adaptiveFontSize(18),
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.teal,
//                 padding: EdgeInsets.symmetric(
//                   horizontal: SizeConfig.adaptiveWidth(40),
//                   vertical: SizeConfig.adaptiveHeight(15),
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(30)),
//                 ),
//               ),
//             )
//                 : BounceInUp(
//               duration: const Duration(milliseconds: 500),
//               child: AnimatedSwitcher(
//                 duration: const Duration(milliseconds: 500),
//                 child: viewModel.isLoading
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : viewModel.updateInfo.isUpdateAvailable
//                     ? ElevatedButton.icon(
//                   key: const ValueKey(1),
//                   icon: const Icon(Icons.download, color: Colors.white),
//                   label: Text(
//                     "Update Now",
//                     style: GoogleFonts.poppins(
//                       fontSize: SizeConfig.adaptiveFontSize(18.0),
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.teal,
//                     padding: EdgeInsets.symmetric(
//                       horizontal: SizeConfig.adaptiveWidth(40),
//                       vertical: SizeConfig.adaptiveHeight(15.0),
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(30)),
//                     ),
//                   ),
//                   onPressed: () {
//                     if (useFlexibleUpdate) {
//                       viewModel.startFlexibleUpdate(context);
//                     } else {
//                       viewModel.startImmediateUpdate();
//                     }
//                   },
//                 )
//                     : ElevatedButton.icon(
//                   key: const ValueKey(2),
//                   onPressed: () {
//                     viewModel.checkAndUpdateApp();
//                   },
//                   icon: const Icon(Icons.refresh, color: Colors.white),
//                   label: Text(
//                     "Check Again",
//                     style: GoogleFonts.poppins(
//                       fontSize: SizeConfig.adaptiveFontSize(18.0),
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blueGrey.shade600,
//                     padding: EdgeInsets.symmetric(
//                       horizontal: SizeConfig.adaptiveWidth(40),
//                       vertical: SizeConfig.adaptiveHeight(15.0),
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(30)),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//
//     );
//   }
// }
//


import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import '../view_models/inAppUpdateViewModel.dart';

class InAppUpdateScreen extends StatefulWidget {
  const InAppUpdateScreen({super.key});

  @override
  State<InAppUpdateScreen> createState() => _InAppUpdateScreenState();
}

class _InAppUpdateScreenState extends State<InAppUpdateScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final viewModel = Provider.of<InAppUpdateViewModel>(context, listen: false);
      viewModel.checkAndUpdateApp();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<InAppUpdateViewModel>(context);

    return Scaffold(
      backgroundColor: Colors.blueGrey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: SizeConfig.adaptiveSize(20)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Software Update",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: SizeConfig.adaptiveWidth(20.0),
                vertical: SizeConfig.adaptiveHeight(20.0),
              ),
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Hero(
                      tag: "update_icon",
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeInOut,
                        padding: SizeConfig.adaptivePadding(20.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: viewModel.updateInfo.isUpdateAvailable
                              ? const LinearGradient(colors: [Colors.greenAccent, Colors.teal])
                              : LinearGradient(colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade900]),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: SizeConfig.adaptiveRadius(10),
                              spreadRadius: SizeConfig.adaptiveRadius(5),
                            ),
                          ],
                        ),
                        child: Icon(
                          viewModel.updateInfo.isUpdateAvailable ? Icons.system_update : Icons.check_circle,
                          size: SizeConfig.adaptiveSize(80),
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(20.0)),

                    FadeInUp(
                      duration: const Duration(milliseconds: 500),
                      child: Container(
                        padding: SizeConfig.adaptivePadding(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(20)),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              viewModel.updateInfo.isUpdateAvailable
                                  ? "New Update Available! 🎉"
                                  : "You're Up-to-Date ✅",
                              style: GoogleFonts.poppins(
                                fontSize: SizeConfig.adaptiveFontSize(22),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: SizeConfig.adaptiveHeight(10.0)),
                            if (viewModel.updateInfo.message != null)
                              Text(
                                viewModel.updateInfo.message!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: SizeConfig.adaptiveFontSize(16),
                                  color: Colors.white70,
                                ),
                              ),
                            SizedBox(height: SizeConfig.adaptiveHeight(12)),
                            Text(
                              "Current Version: ${viewModel.updateInfo.currentVersion ?? 'N/A'}",
                              style: GoogleFonts.poppins(
                                fontSize: SizeConfig.adaptiveFontSize(16),
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: SizeConfig.adaptiveHeight(12)),
                            Text(
                              "Release Notes : \n ${viewModel.updateInfo.releaseNotes ?? 'N/A'}",
                              style: GoogleFonts.poppins(
                                fontSize: SizeConfig.adaptiveFontSize(16),
                                color: Colors.white70,
                              ),
                            ),
                            if (viewModel.updateInfo.isUpdateAvailable) ...[
                              SizedBox(height: SizeConfig.adaptiveHeight(8)),
                              Text(
                                "Latest Version: ${viewModel.updateInfo.latestVersion ?? 'N/A'}",
                                style: GoogleFonts.poppins(
                                  fontSize: SizeConfig.adaptiveFontSize(16),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.greenAccent,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: SizeConfig.adaptiveHeight(20.0)),
                  ],
                ),
              ),
            ),
          ),

          // Update Button
          Padding(
            padding: EdgeInsets.only(
              bottom: SizeConfig.adaptiveHeight(20),
              left: SizeConfig.adaptiveWidth(20),
              right: SizeConfig.adaptiveWidth(20),
            ),
            child: BounceInUp(
              duration: const Duration(milliseconds: 500),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: viewModel.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : viewModel.updateInfo.isUpdateAvailable
                    ? ElevatedButton.icon(
                  key: const ValueKey(1),
                  icon: const Icon(Icons.download, color: Colors.white),
                  label: Text(
                    "Update Now",
                    style: GoogleFonts.poppins(
                      fontSize: SizeConfig.adaptiveFontSize(18.0),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.adaptiveWidth(40),
                      vertical: SizeConfig.adaptiveHeight(15.0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(30)),
                    ),
                  ),
                  onPressed: () {
                    viewModel.startImmediateUpdate();
                  },
                )
                    : ElevatedButton.icon(
                  key: const ValueKey(2),
                  onPressed: () {
                    viewModel.checkAndUpdateApp();
                  },
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: Text(
                    "Check Again",
                    style: GoogleFonts.poppins(
                      fontSize: SizeConfig.adaptiveFontSize(18.0),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey.shade600,
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.adaptiveWidth(40),
                      vertical: SizeConfig.adaptiveHeight(15.0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(30)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
