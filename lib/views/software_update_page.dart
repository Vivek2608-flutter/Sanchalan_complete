import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import '../view_models/InApp Update/UpdateViewModel.dart';


class SoftwareUpdatePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.blueGrey.shade900,
      backgroundColor: Colors.blueGrey.shade900,
      appBar: AppBar(
        automaticallyImplyLeading: false, // Disable default back button.
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: SizeConfig.adaptiveSize(20)), // iOS-style back button
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Software Update",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: Consumer<UpdateViewModel>(
        builder: (context, viewModel, child) {
          return FutureBuilder<bool>(
            future: viewModel.isUpdateAvailable(),
            builder: (context, snapshot) {
              bool updateAvailable = snapshot.data ?? false;

              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20.0)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animated Update Icon
                      Hero(
                        tag: "update_icon",
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 600),
                          curve: Curves.easeInOut,
                          padding: SizeConfig.adaptivePadding(20.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: updateAvailable
                                ? LinearGradient(colors: [Colors.greenAccent, Colors.teal])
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
                            updateAvailable ? Icons.system_update : Icons.check_circle,
                            size: SizeConfig.adaptiveSize(80),
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(20.0)),

                      // Update Status Card
                      FadeInUp(
                        duration: Duration(milliseconds: 500),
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
                                updateAvailable ? "New Update Available! 🎉" : "You're Up-to-Date ✅",
                                style: GoogleFonts.poppins(fontSize: SizeConfig.adaptiveFontSize(22), fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              SizedBox(height: SizeConfig.adaptiveHeight(10.0)),

                              FutureBuilder(
                                future: viewModel.checkForUpdate(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return CircularProgressIndicator(color: Colors.white);
                                  }

                                  final updateInfo = snapshot.data;
                                  if (updateInfo == null) {
                                    return Text("Failed to check for updates", style: TextStyle(color: Colors.red));
                                  }

                                  return Column(
                                    children: [
                                      Text(
                                        "Latest Version: ${updateInfo.latestVersion}",
                                        style: GoogleFonts.poppins(fontSize: SizeConfig.adaptiveFontSize(16.0), color: Colors.white70),
                                      ),
                                      SizedBox(height: SizeConfig.adaptiveHeight(15)),

                                      // "What's New" Section
                                      if (updateInfo.whatsNew.isNotEmpty) ...[
                                        Text(
                                          "🔹 What's New",
                                          style: GoogleFonts.poppins(fontSize: SizeConfig.adaptiveFontSize(18), fontWeight: FontWeight.bold, color: Colors.white),
                                        ),
                                        SizedBox(height: SizeConfig.adaptiveHeight(10.0)),

                                        Container(
                                          height: SizeConfig.adaptiveHeight(250),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                                          ),
                                          child: ListView.builder(
                                            padding: SizeConfig.adaptivePadding(10.0),
                                            itemCount: updateInfo.whatsNew.length,
                                            itemBuilder: (context, index) {
                                              return Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Icon(Icons.circle, size: SizeConfig.adaptiveSize(8), color: Colors.white70),
                                                  SizedBox(width: SizeConfig.adaptiveWidth(8)),
                                                  Expanded(
                                                    child: Text(
                                                      updateInfo.whatsNew[index],
                                                      style: GoogleFonts.poppins(fontSize: SizeConfig.adaptiveFontSize(15), color: Colors.white70),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        ),

                                        SizedBox(height: SizeConfig.adaptiveHeight(15.0)),
                                      ],
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(20)),

                      // Action Button with Smooth Animation
                      BounceInUp(
                        duration: Duration(milliseconds: 500),
                        child: AnimatedSwitcher(
                          duration: Duration(milliseconds: 500),
                          child: updateAvailable
                              ? ElevatedButton.icon(
                            key: ValueKey(1),
                            icon: Icon(Icons.download, color: Colors.white),
                            label: Text("Update Now", style: GoogleFonts.poppins(fontSize: SizeConfig.adaptiveFontSize(18.0), fontWeight: FontWeight.bold,color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(40), vertical: SizeConfig.adaptiveHeight(15.0)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(30))),
                            ),
                            onPressed: () => viewModel.triggerUpdate(context),
                          )
                          //     : ElevatedButton(
                          //   key: ValueKey(2),
                          //    onPressed: () => viewModel.checkForSuccessfulUpdate(context),
                          //   child: Text("Check Again", style: GoogleFonts.poppins(fontSize: SizeConfig.adaptiveFontSize(18.0), fontWeight: FontWeight.bold,color: Colors.white)),
                          //   style: ElevatedButton.styleFrom(
                          //     backgroundColor: Colors.blueGrey.shade600,
                          //     padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(40), vertical: SizeConfig.adaptiveHeight(15.0)),
                          //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(30))),
                          //   ),
                          //
                          // ),
                              : ElevatedButton(
                            key: ValueKey(2),
                            onPressed: () async {
                              bool isUpdateNowAvailable =
                              await viewModel.isUpdateAvailable(); // Re-check update
                              if (isUpdateNowAvailable) {
                                // Trigger UI rebuild to show "Update Now" button
                                viewModel.notifyListeners();
                              } else {
                                // Show snackbar message
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "You're already up-to-date ✅",
                                      style: GoogleFonts.poppins(
                                          fontSize: SizeConfig.adaptiveFontSize(16),
                                          fontWeight: FontWeight.w500),
                                    ),
                                    backgroundColor: Colors.green,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            child: Text(
                              "Check Again",
                              style: GoogleFonts.poppins(
                                  fontSize: SizeConfig.adaptiveFontSize(18.0),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueGrey.shade600,
                              padding: EdgeInsets.symmetric(
                                  horizontal: SizeConfig.adaptiveWidth(40),
                                  vertical: SizeConfig.adaptiveHeight(15.0)),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(SizeConfig.adaptiveRadius(30))),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
