// import 'package:flutter/material.dart';
// import 'package:qtloads_sanchalan/Utils/size_config.dart';
//
// class MasterPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     SizeConfig.init(context);
//
//     final List<String> items = ['Driver', 'Conductor'];
//
//     final List<Color> cardColors = [
//       Colors.redAccent.shade200,
//       Colors.greenAccent,
//     ];
//
//     final List<IconData> icons = [
//       Icons.directions_car_filled,
//       Icons.people,
//     ];
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Master Dashboard',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: SizeConfig.adaptiveFontSize(22.0),
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         backgroundColor: Color(0xFF00559D),
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Container(
//         padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Text(
//             //   "Manage Data",
//             //   style: TextStyle(
//             //     fontSize: SizeConfig.adaptiveFontSize(24),
//             //     fontWeight: FontWeight.bold,
//             //     color: Colors.black,
//             //   ),
//             // ),
//             SizedBox(height: SizeConfig.adaptiveHeight(10)),
//             Expanded(
//               child: GridView.builder(
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 16,
//                   mainAxisSpacing: 16,
//                   childAspectRatio: 1,
//                 ),
//                 itemCount: items.length,
//                 itemBuilder: (context, index) {
//                   return InkWell(
//                     onTap: () {
//                       final routes = ['/driver', '/conductor'];
//                       Navigator.pushNamed(context, routes[index]);
//                     },
//                     borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
//                     child: Container(
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [cardColors[index].withOpacity(0.9), cardColors[index].withOpacity(0.7)],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.2),
//                             blurRadius: 10,
//                             offset: Offset(0, 5),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             icons[index],
//                             color: Colors.white,
//                             size: SizeConfig.adaptiveSize(50),
//                           ),
//                           SizedBox(height: SizeConfig.adaptiveHeight(12)),
//                           Text(
//                             items[index],
//                             style: TextStyle(
//                               fontSize: SizeConfig.adaptiveFontSize(18),
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//

import 'package:flutter/material.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';

class MasterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    final List<String> items = ['Driver', 'Conductor'];

    final List<Color> cardColors = [
      Colors.redAccent.shade200,
      Colors.greenAccent,
    ];

    final List<IconData> icons = [
      Icons.directions_car_filled,
      Icons.people,
    ];

    final List<String> routes = ['/driver', '/conductor'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Master Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontSize: SizeConfig.adaptiveFontSize(22.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Color(0xFF00559D),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
        color: Colors.blueGrey.shade50,
        child: GridView.builder(
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pushNamed(context, routes[index]);
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      cardColors[index].withOpacity(0.9),
                      cardColors[index].withOpacity(0.7)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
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
                      icons[index],
                      color: Colors.white,
                      size: SizeConfig.adaptiveSize(36),
                    ),
                    SizedBox(height: SizeConfig.adaptiveHeight(10)),
                    Text(
                      items[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: SizeConfig.adaptiveFontSize(14),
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
    );
  }
}
