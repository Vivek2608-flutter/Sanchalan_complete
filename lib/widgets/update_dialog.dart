// import 'package:flutter/material.dart';
// import '../models/InApp Update/UpdateModel.dart';
// import '../view_models/InApp Update/UpdateViewModel.dart';
//
// class UpdateDialog {
//   static void showUpdateDialog(
//       BuildContext context, UpdateModel updateInfo, UpdateViewModel updateViewModel) {
//     if (!context.mounted) return; // Ensure context is still valid
//
//     showDialog(
//       context: context,
//       barrierDismissible: !updateInfo.forceUpdate,
//       builder: (dialogContext) => AlertDialog(
//         title: Text(updateInfo.forceUpdate ? "Mandatory Update" : "Update Available"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("A new version (${updateInfo.latestVersion}) is available."),
//             const SizedBox(height: 10),
//             if (updateInfo.whatsNew.isNotEmpty) ...[
//               Text("🔹 What's New?", style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 5),
//               Card(
//                 color: Colors.grey[200],
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 child: Padding(
//                   padding: const EdgeInsets.all(10.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: updateInfo.whatsNew.map((item) =>
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text("✅ ", style: TextStyle(fontSize: 16)),
//                             Expanded(child: Text(item, style: TextStyle(fontSize: 14))),
//                           ],
//                         )
//                     ).toList(),
//                   ),
//                 ),
//               ),
//             ],
//           ],
//         ),
//         actions: [
//           if (!updateInfo.forceUpdate)
//             TextButton(
//               onPressed: () {
//                 if (dialogContext.mounted) {
//                   Navigator.pop(dialogContext);
//                 }
//               },
//               child: Text("Later"),
//             ),
//           TextButton(
//             onPressed: () async {
//               if (dialogContext.mounted) {
//                 Navigator.pop(dialogContext); // Close the dialog first
//               }
//               await Future.delayed(Duration(milliseconds: 300)); // Small delay for smooth transition
//               if (context.mounted) {
//                 await updateViewModel.triggerUpdate(context);
//               }
//             },
//             child: Text("Update Now"),
//           ),
//         ],
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import '../models/InApp Update/UpdateModel.dart';
// import '../view_models/InApp Update/UpdateViewModel.dart';
//
// class UpdateDialog {
//   static void showUpdateDialog(
//       BuildContext context, UpdateModel updateInfo, UpdateViewModel updateViewModel) {
//     if (!context.mounted) return; // Ensure context is still valid
//
//     print("Update Info: ${updateInfo.whatsNew}"); // Debugging
//
//     showDialog(
//       context: context,
//       barrierDismissible: !updateInfo.forceUpdate,
//       builder: (dialogContext) => AlertDialog(
//         title: Text(updateInfo.forceUpdate ? "Mandatory Update" : "Update Available"),
//         content: SingleChildScrollView(  // Added ScrollView in case of large content
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text("A new version (${updateInfo.latestVersion}) is available."),
//               const SizedBox(height: 10),
//               if (updateInfo.whatsNew.isNotEmpty) ...[
//                 Text("🔹 What's New?", style: TextStyle(fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 5),
//                 Padding(
//                   padding: const EdgeInsets.all(10.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: updateInfo.whatsNew.map((item) =>
//                         Padding(
//                           padding: const EdgeInsets.symmetric(vertical: 4.0),
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text("🔹 ", style: TextStyle(fontSize: 16)),
//                               Expanded(child: Text(item, style: TextStyle(fontSize: 14))),
//                             ],
//                           ),
//                         )
//                     ).toList(),
//                   ),
//                 ),
//
//               ],
//             ],
//           ),
//         ),
//         actions: [
//           if (!updateInfo.forceUpdate)
//             TextButton(
//               onPressed: () {
//                 if (dialogContext.mounted) {
//                   Navigator.pop(dialogContext);
//                 }
//               },
//               child: Text("Later"),
//             ),
//           TextButton(
//             onPressed: () async {
//               if (dialogContext.mounted) {
//                 Navigator.pop(dialogContext); // Close the dialog first
//               }
//               await Future.delayed(Duration(milliseconds: 300)); // Small delay for smooth transition
//               if (context.mounted) {
//                 await updateViewModel.triggerUpdate(context);
//               }
//             },
//             child: Text("Update Now"),
//           ),
//         ],
//       ),
//     );
//   }
// }
//

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import '../models/InApp Update/UpdateModel.dart';
import '../view_models/InApp Update/UpdateViewModel.dart';

class UpdateDialog {
  static void showUpdateBottomSheet(
      BuildContext context, UpdateModel updateInfo, UpdateViewModel updateViewModel) {
    if (!context.mounted) return;

    print("Update Info: ${updateInfo.whatsNew}");

    showModalBottomSheet(
      context: context,
      isDismissible: !updateInfo.forceUpdate,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SizeConfig.adaptiveRadius(16)),
        ),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: SizeConfig.adaptiveWidth(20),
          right: SizeConfig.adaptiveWidth(20),
          top: SizeConfig.adaptiveHeight(20),
          bottom: MediaQuery.of(context).viewInsets.bottom + SizeConfig.adaptiveHeight(20),
        ),
        child: Wrap(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Indicator
                Center(
                  child: Container(
                    width: SizeConfig.adaptiveWidth(40),
                    height: SizeConfig.adaptiveHeight(5),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(10)),
                    ),
                  ),
                ),
                SizedBox(height: SizeConfig.adaptiveHeight(15)),

                // Title with Icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      updateInfo.forceUpdate ? LucideIcons.alertTriangle : LucideIcons.download,
                      color: updateInfo.forceUpdate ? Colors.redAccent : Colors.teal,
                      size: SizeConfig.adaptiveFontSize(24),
                    ),
                    SizedBox(width: SizeConfig.adaptiveWidth(10)),
                    Text(
                      updateInfo.forceUpdate ? "Mandatory Update" : "Update Available",
                      style: TextStyle(
                        fontSize: SizeConfig.adaptiveFontSize(20),
                        fontWeight: FontWeight.bold,
                        color: updateInfo.forceUpdate ? Colors.redAccent : Colors.teal,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(10)),
                Text(
                  "A new version (${updateInfo.latestVersion}) is available.",
                  style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18)),
                ),

                SizedBox(height: SizeConfig.adaptiveHeight(15)),

                // What's New Section
                if (updateInfo.whatsNew.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(LucideIcons.sparkles, color: Colors.amber, size: SizeConfig.adaptiveFontSize(22)),
                      SizedBox(width: SizeConfig.adaptiveWidth(8)),
                      Text(
                        "What's New?",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: SizeConfig.adaptiveFontSize(18)),
                      ),
                    ],
                  ),
                  SizedBox(height: SizeConfig.adaptiveHeight(5)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: updateInfo.whatsNew.map((item) => Padding(
                        padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4.0)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(LucideIcons.checkCircle, color: Colors.green, size: SizeConfig.adaptiveFontSize(16)),
                            SizedBox(width: SizeConfig.adaptiveWidth(6)),
                            Expanded(
                              child: Text(item, style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16))),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                ],

                SizedBox(height: SizeConfig.adaptiveHeight(20)),

                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     if (!updateInfo.forceUpdate)
                //       FilledButton.tonal(
                //         onPressed: () => Navigator.pop(sheetContext),
                //         style: FilledButton.styleFrom(
                //           padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20), vertical: SizeConfig.adaptiveHeight(10)),
                //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12))),
                //         ),
                //         child: Row(
                //           children: [
                //             Icon(LucideIcons.xCircle, color: Colors.grey, size: SizeConfig.adaptiveFontSize(18)),
                //             SizedBox(width: SizeConfig.adaptiveWidth(6)),
                //             Text(
                //               "Later",
                //               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.grey),
                //             ),
                //           ],
                //         ),
                //       ),
                //     // SizedBox(width: SizeConfig.adaptiveWidth(10)),
                //     FilledButton(
                //       onPressed: () async {
                //         if (sheetContext.mounted) {
                //           Navigator.pop(sheetContext);
                //         }
                //         await Future.delayed(Duration(milliseconds: 300));
                //         if (context.mounted) {
                //           await updateViewModel.triggerUpdate(context);
                //         }
                //       },
                //       style: FilledButton.styleFrom(
                //         backgroundColor: Colors.teal,
                //         padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(20), vertical: SizeConfig.adaptiveHeight(10)),
                //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12))),
                //       ),
                //       child: Row(
                //         children: [
                //           Icon(LucideIcons.download, color: Colors.white, size: SizeConfig.adaptiveFontSize(18)),
                //           SizedBox(width: SizeConfig.adaptiveWidth(6)),
                //           Text(
                //             "Update Now",
                //             style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.white),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ],
                // ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center, // Center align buttons
                  children: [
                    SizedBox(
                      width: SizeConfig.adaptiveWidth(140), // Ensure both buttons have the same width
                      child: FilledButton.tonal(
                        onPressed: () => Navigator.pop(sheetContext),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: SizeConfig.adaptiveHeight(12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center, // Center content inside button
                          children: [
                            Icon(LucideIcons.xCircle, color: Colors.grey, size: SizeConfig.adaptiveFontSize(18)),
                            SizedBox(width: SizeConfig.adaptiveWidth(6)),
                            Text(
                              "Later",
                              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(width: SizeConfig.adaptiveWidth(16)), // Space between buttons

                    SizedBox(
                      width: SizeConfig.adaptiveWidth(140), // Ensure both buttons have the same width
                      child: FilledButton(
                        onPressed: () async {
                          if (sheetContext.mounted) {
                            Navigator.pop(sheetContext);
                          }
                          await Future.delayed(Duration(milliseconds: 300));
                          if (context.mounted) {
                            await updateViewModel.triggerUpdate(context);
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: EdgeInsets.symmetric(
                            vertical: SizeConfig.adaptiveHeight(12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center, // Center content inside button
                          children: [
                            Icon(LucideIcons.download, color: Colors.white, size: SizeConfig.adaptiveFontSize(18)),
                            SizedBox(width: SizeConfig.adaptiveWidth(6)),
                            Text(
                              "Update Now",
                              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16), color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ],
        ),
      ),
    );
  }
}
