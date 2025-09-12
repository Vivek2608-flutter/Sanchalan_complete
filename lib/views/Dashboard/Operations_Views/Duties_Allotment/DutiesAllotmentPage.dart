// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:provider/provider.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
//
// import '../../../../services/network_service.dart';
// import '../../../../view_models/Dashboard/Opeartions_ViewModel/Duties_Allotment/DutiesAllotmentViewModel.dart';
// import 'DutiesAllotmentDetailPage.dart';
//
// class DutiesAllotmentPage extends StatefulWidget {
//   @override
//   _DutiesAllotmentPageState createState() => _DutiesAllotmentPageState();
// }
//
// class _DutiesAllotmentPageState extends State<DutiesAllotmentPage> {
//   TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) {
//         Provider.of<DutiesAllotmentViewModel>(context, listen: false).fetchData("duty");
//         Provider.of<NetworkService>(context, listen: false).initialize(context);
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Duties Allotment", style: TextStyle(color: Colors.white)),
//         backgroundColor: Color(0xFF00559D),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Consumer<DutiesAllotmentViewModel>(
//         builder: (context, viewModel, child) {
//           // Filter duties based on search query
//           final filteredDuties = viewModel.dutyList
//               .where((duty) => duty.dutyName
//               .toLowerCase()
//               .contains(_searchQuery.toLowerCase()))
//               .toList();
//
//           // Sort duties: Morning shift first, then Evening shift
//           filteredDuties.sort((a, b) {
//             if (a.shift == 'Morning' && b.shift == 'Evening') return -1;
//             if (a.shift == 'Evening' && b.shift == 'Morning') return 1;
//             return 0;
//           });
//
//           return Column(
//             children: [
//               // Search Bar
//               Card(
//                 margin: EdgeInsets.all(12),
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 10),
//                   child: TextField(
//                     controller: _searchController,
//                     decoration: InputDecoration(
//                       hintText: "Search duty...",
//                       border: InputBorder.none,
//                       icon: Icon(Icons.search, color: Colors.grey),
//                     ),
//                     onChanged: (query) {
//                       setState(() {
//                         _searchQuery = query;
//                       });
//                     },
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: RefreshIndicator(
//                   onRefresh: () async {
//                     await viewModel.fetchData("duty");
//                   },
//                   child: viewModel.isLoading
//                       ? Center(child: CircularProgressIndicator())
//                       : filteredDuties.isEmpty
//                       ? Center(child: Text("No duties found"))
//                       : ListView.builder(
//                     itemCount: filteredDuties.length,
//                     itemBuilder: (context, index) {
//                       final duty = filteredDuties[index];
//                       final isMorning = duty.shift == 'Morning';
//
//                       return Card(
//                         margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                         child: ListTile(
//                           contentPadding: EdgeInsets.all(12),
//                           title: Text(
//                             duty.dutyName,
//                             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                           ),
//                           subtitle: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               SizedBox(height: 5),
//                               Text("Shift: ${duty.shift ?? 'N/A'}", style: TextStyle(fontSize: 16)),
//                               Text("Status: ${duty.status ?? 'Pending'}", style: TextStyle(fontSize: 16)),
//                               Text("KM: ${duty.km ?? '0'} km", style: TextStyle(fontSize: 16)),
//                             ],
//                           ),
//                           trailing: Icon(Icons.assignment, color: Colors.blueAccent),
//                             // leading: SvgPicture.asset(
//                             //   isMorning ? 'assets/svg/sun.svg' : 'assets/svg/moon.svg',
//                             //   colorFilter: ColorFilter.mode(
//                             //     isMorning ? Colors.orange : Colors.purple,
//                             //     BlendMode.srcIn,
//                             //   ),
//                             //   height: 28,
//                             // ),
//                           leading: Icon(
//                             isMorning ? FontAwesomeIcons.cloudSun : FontAwesomeIcons.cloudMoon,
//                             color: isMorning ? Colors.orange : Colors.purple,
//                             size: 28,
//                           ),
//                           onTap: () {
//                             if (duty != null) {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => DutiesAllotmentDetailPage(dutyDetails: duty.toJson()),
//                                 ),
//                               );
//                             } else {
//                               print("Error: Duty data is null.");
//                             }
//                           },
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../Utils/size_config.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Duties_Allotment/DutiesAllotmentViewModel.dart';
import 'DutiesAllotmentDetailPage.dart';

class DutiesAllotmentPage extends StatefulWidget {
  @override
  _DutiesAllotmentPageState createState() => _DutiesAllotmentPageState();
}

class _DutiesAllotmentPageState extends State<DutiesAllotmentPage> {
  TextEditingController _searchController = TextEditingController();
  TextEditingController _dateController = TextEditingController(
    text: DateTime.now().toIso8601String().split('T')[0],
  );
  String _searchQuery = '';

  bool _initialLoad = true;




  // @override
  // void initState() {
  //   super.initState();
  //   _searchController = TextEditingController();
  //   _dateController = TextEditingController(
  //     text: DateTime.now().toIso8601String().split('T')[0],
  //   );
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (mounted) {
  //       Provider.of<DutiesAllotmentViewModel>(context, listen: false)
  //           .fetchData("duty", operationDate: _dateController.text);
  //     }
  //   });
  // }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _dateController = TextEditingController(
      text: DateTime.now().toIso8601String().split('T')[0],
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await Provider.of<DutiesAllotmentViewModel>(context, listen: false)
            .fetchData("duty", operationDate: _dateController.text);
        if (mounted) {
          setState(() {
            _initialLoad = false;
          });
        }
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Duties Allotment", style: TextStyle(color: Colors.white,fontSize: SizeConfig.adaptiveFontSize(20))),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Consumer<DutiesAllotmentViewModel>(
        builder: (context, viewModel, child) {
          final filteredDuties = viewModel.dutyList
              .where((duty) =>
              duty.dutyName.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();

          filteredDuties.sort((a, b) {
            if (a.shift == 'Morning' && b.shift == 'Evening') return -1;
            if (a.shift == 'Evening' && b.shift == 'Morning') return 1;
            return 0;
          });

          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Card(
                      margin: EdgeInsets.all(SizeConfig.adaptiveHeight(12.0)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0)),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: "Search duty...",
                            border: InputBorder.none,
                            icon: Icon(Icons.search, color: Color(0xFF00559D)),
                          ),
                          onChanged: (query) {
                            setState(() {
                              _searchQuery = query;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: SizeConfig.adaptiveWidth(10.0)),
                  Expanded(
                    child: Card(
                      margin: EdgeInsets.all(SizeConfig.adaptiveHeight(12.0)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0)),
                        child: TextField(
                          controller: _dateController,
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: "Select date",
                            border: InputBorder.none,
                            icon: Icon(Icons.calendar_today, color: Color(0xFF00559D)),
                          ),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );

                            if (pickedDate != null) {
                              setState(() {
                                _dateController.text = pickedDate.toIso8601String().split('T')[0];
                              });
                              Provider.of<DutiesAllotmentViewModel>(context, listen: false)
                                  .fetchData("duty", operationDate: _dateController.text);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Expanded(
                // child: RefreshIndicator(
                //   onRefresh: () async {
                //     final viewModel = Provider.of<DutiesAllotmentViewModel>(context, listen: false);
                //     await viewModel.fetchData("duty", operationDate: _dateController.text);
                //   },
                //   child: _initialLoad || viewModel.isLoading
                //       ? Center(child: CircularProgressIndicator())
                //       : filteredDuties.isEmpty
                //       ? ListView(
                //     physics: AlwaysScrollableScrollPhysics(),
                //     children: [
                //       SizedBox(height: 200),
                //       Center(child: Text("No Assigned duties found")),
                //     ],
                //   )
                child: RefreshIndicator(
                    onRefresh: () async {
                      final viewModel = Provider.of<DutiesAllotmentViewModel>(context, listen: false);
                      await viewModel.fetchData("duty", operationDate: _dateController.text);
                    },
                    child: _initialLoad || viewModel.isLoading
                        ? ListView(
                      physics: AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 200),
                        Center(child: CircularProgressIndicator()),
                      ],
                    )
                        : filteredDuties.isEmpty
                        ? ListView(
                      physics: AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 200),
                        Center(child: Text("No Assigned duties found")),
                      ],
                    )
                      : ListView.builder(
                    itemCount: filteredDuties.length,
                    itemBuilder: (context, index) {
                      final duty = filteredDuties[index];
                      final isMorning = duty.shift == 'Morning';

                      return Card(
                        margin: EdgeInsets.symmetric(
                          horizontal: SizeConfig.adaptiveWidth(12.0),
                          vertical: SizeConfig.adaptiveHeight(6.0),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DutiesAllotmentDetailPage(
                                  dutyDetails: duty.toJson(),
                                ),
                              ),
                            );
                            // 👇 Re-fetch after coming back from detail page
                            Provider.of<DutiesAllotmentViewModel>(context, listen: false)
                                .fetchData("duty", operationDate: _dateController.text);
                          },
                          child: Container(
                            padding: SizeConfig.adaptivePadding(16.0),
                            constraints: BoxConstraints(
                              minHeight: SizeConfig.adaptiveHeight(100),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Duty Name and Shift
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        duty.dutyName,
                                        style: TextStyle(
                                          fontSize: SizeConfig.adaptiveFontSize(20.0),
                                          fontWeight: FontWeight.bold,
                                          color: isMorning ? Colors.teal : Colors.blue,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: SizeConfig.adaptiveWidth(8.0),
                                          vertical: SizeConfig.adaptiveHeight(4.0),
                                        ),
                                        decoration: BoxDecoration(
                                          color: isMorning
                                              ? Colors.lightBlue.withOpacity(0.2)
                                              : Colors.blueGrey.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            SizeConfig.adaptiveRadius(8.0),
                                          ),
                                        ),
                                        child: Text(
                                          duty.shift ?? 'N/A',
                                          style: TextStyle(
                                            color: isMorning ? Colors.lightBlue : Colors.blueGrey,
                                            fontWeight: FontWeight.w600,
                                            fontSize: SizeConfig.adaptiveFontSize(16),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Shift Icon
                                Expanded(
                                  flex: 2,
                                  child: Center(
                                    child: Icon(
                                      isMorning
                                          ? FontAwesomeIcons.cloudSun
                                          : FontAwesomeIcons.cloudMoon,
                                      color: isMorning ? Colors.orange : Colors.purple,
                                      size: SizeConfig.adaptiveSize(28),
                                    ),
                                  ),
                                ),
                                // Status and KM
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: SizeConfig.adaptiveWidth(8.0),
                                          vertical: SizeConfig.adaptiveHeight(4.0),
                                        ),
                                        decoration: BoxDecoration(
                                          color: duty.status == 'Alloted'
                                              ? Colors.green
                                              : Colors.blueAccent,
                                          borderRadius: BorderRadius.circular(
                                            SizeConfig.adaptiveRadius(8.0),
                                          ),
                                        ),
                                        child: Text(
                                          duty.status ?? 'Pending',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: SizeConfig.adaptiveSize(16),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
                                      Text(
                                        "KM: ${duty.km ?? '0'} km",
                                        style: TextStyle(
                                          fontSize: SizeConfig.adaptiveFontSize(16.0),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

            ],
          );
        },
      ),
    );
  }
}
