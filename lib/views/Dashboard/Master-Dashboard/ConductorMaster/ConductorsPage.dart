import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import '../../../../Utils/bottom_sheet_util.dart';
import '../../../../models/Dashboard/Masters_Model/ConductorModel.dart';
import '../../../../services/ApiErrorHandler.dart';
import '../../../../services/api_service.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Masters-ViewModel/ConductorMaster/ConductorViewModel.dart';
import '../../../../widgets/RefreshWidget.dart';

class ConductorsPage extends StatefulWidget {
  @override
  _ConductorsPageState createState() => _ConductorsPageState();
}

class _ConductorsPageState extends State<ConductorsPage> {
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'All'; // Default filter
  String _selectedSearchBy = 'Select Search By'; // Default to "Select Search By"
  String _searchQuery = ''; // Query for searching

  @override
  void initState() {
    super.initState();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<NetworkService>(context, listen: false).initialize(context);
    // });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ConductorViewModel>(context, listen: false).clearAllData();
      Provider.of<ConductorViewModel>(context, listen: false).fetchConductors();
    });
    final conductorViewModel = Provider.of<ConductorViewModel>(context, listen: false);
    if (conductorViewModel.conductors.isEmpty) {
      conductorViewModel.fetchConductors();
      _scrollController.addListener(_onScroll);
    }
    else{
      conductorViewModel.performRefresh();
      conductorViewModel.performFetch();
      _scrollController.addListener(_onScroll);
    }
  }

  void _onScroll() {
    final viewModel = Provider.of<ConductorViewModel>(context, listen: false);
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100 &&
        !viewModel.isLoading &&
        viewModel.hasMoreConductors) {
      viewModel.fetchNextPage();
    }
  }

  /// Build the verification badge icon (check-circle for Verified, error for Unverified).
  Widget _buildVerificationBadge(String status) {
    final isVerified = (status.toLowerCase() == 'verified');
    return Positioned(
      top: 8.0,
      right: 8.0,
      child: Icon(
        isVerified ? Icons.check_circle : Icons.error,
        color: isVerified ? Colors.green : Colors.red,
        size: 24.0,
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   final conductorViewModel = Provider.of<ConductorViewModel>(context);
  //
  //   print("Filtered Conductors count: ${conductorViewModel.filteredConductors.length}");
  //
  //   // Statistics
  //   final totalConductors = conductorViewModel.filteredConductors.length;
  //   final totalVerified = conductorViewModel.filteredConductors
  //       .where((conductor) => conductor.conductorVerification.toLowerCase() == 'verified')
  //       .length;
  //   final totalUnverified = totalConductors - totalVerified;
  //   final totalAlloted = conductorViewModel.filteredConductors
  //       .where((conductor) => conductor.conductorAllotment?.toLowerCase() == 'allotted')
  //       .length;
  //   final totalUnalloted = totalConductors - totalAlloted;
  //   final totalTerminated = conductorViewModel.filteredConductors
  //       .where((conductor) => conductor.conductorStatus.toLowerCase() == 'terminate')
  //       .length;
  //
  //   return Scaffold(
  //     appBar: AppBar(
  //       title: Text('Conductors', style: TextStyle(color: Colors.white)),
  //       backgroundColor: Color(0xFF00559D),
  //       leading: IconButton(
  //         icon: Icon(Icons.arrow_back_ios, color: Colors.white),
  //         onPressed: () => Navigator.pop(context),
  //       ),
  //     ),
  //     // body: RefreshWidget(
  //     //   onRefresh: () async {
  //     //     await conductorViewModel.fetchConductors();
  //     //   },
  //     body: RefreshIndicator(
  //       onRefresh: () async {
  //         try {
  //           await conductorViewModel.fetchConductors();
  //         } catch (e) {
  //           print("Error fetching conductors: $e");
  //         }
  //         //await conductorViewModel.fetchConductors();
  //       },
  //       // onRefresh: conductorViewModel.performRefresh,
  //       child: SingleChildScrollView(
  //         physics: AlwaysScrollableScrollPhysics(),
  //         child: Column(
  //           children: [
  //             _buildSearchField(conductorViewModel),
  //             _buildStatistics(totalConductors, totalVerified, totalUnverified, totalAlloted, totalUnalloted, totalTerminated),
  //             Padding(
  //               padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
  //               child: Text(
  //                 _getFilterMessage(),
  //                 style: TextStyle(fontSize: 16, color: Colors.blue),
  //               ),
  //             ),
  //             // Show loading spinner based on loading state
  //             conductorViewModel.isLoading || conductorViewModel.isFiltering || conductorViewModel.isSearching
  //                 ? Center(child: CircularProgressIndicator())
  //                 : conductorViewModel.errorMessage.isNotEmpty
  //                 ? Center(child: Text(conductorViewModel.errorMessage))
  //                 : _buildConductorList(conductorViewModel),
  //           ],
  //         ),
  //       ),
  //     ),
  //     floatingActionButton: FloatingActionButton(
  //       onPressed: () {
  //          Navigator.pushNamed(context, '/conductor-verification');
  //         // Navigator.pushNamed(context, '/add-conductor');
  //       },
  //       backgroundColor: Color(0xFF00559D),
  //       child: Icon(Icons.add, color: Colors.white),
  //     ),
  //   );
  // }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     appBar: AppBar(title: Text('Conductor List')),
  //     body: Consumer<ConductorViewModel>(
  //       builder: (context, conductorViewModel, child) {
  //         if (conductorViewModel.isLoading && conductorViewModel.filteredConductors.isEmpty) {
  //           return Center(child: CircularProgressIndicator());
  //         }
  //
  //         if (conductorViewModel.errorMessage.isNotEmpty) {
  //           return Center(child: Text(conductorViewModel.errorMessage, style: TextStyle(color: Colors.red)));
  //         }
  //
  //         if (conductorViewModel.filteredConductors.isEmpty) {
  //           return Center(child: Text("No conductors found."));
  //         }
  //
  //         return Column(
  //           children: [
  //             _buildSearchField(conductorViewModel),
  //             _buildStatistics(
  //               conductorViewModel.filteredConductors.length,
  //               conductorViewModel.filteredConductors.where((c) => c.conductorVerification.toLowerCase() == 'verified').length,
  //               conductorViewModel.filteredConductors.where((c) => c.conductorVerification.toLowerCase() != 'verified').length,
  //               conductorViewModel.filteredConductors.where((c) => c.conductorAllotment?.toLowerCase() == 'allotted').length,
  //               conductorViewModel.filteredConductors.where((c) => c.conductorAllotment?.toLowerCase() != 'allotted').length,
  //               conductorViewModel.filteredConductors.where((c) => c.conductorStatus.toLowerCase() == 'terminate').length,
  //             ),
  //             Container(
  //               width: double.infinity,
  //               padding: EdgeInsets.all(10),
  //               color: Colors.blue.shade50,
  //               child: Text(
  //                 "Total Conductors: ${conductorViewModel.totalConductors}",
  //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
  //                 textAlign: TextAlign.center,
  //               ),
  //             ),
  //             Expanded(
  //               child: RefreshIndicator(
  //                 onRefresh: () async {
  //                   await conductorViewModel.performRefresh();
  //                 },
  //                 child: ListView.builder(
  //                   controller: _scrollController,
  //                   itemCount: conductorViewModel.filteredConductors.length + (conductorViewModel.hasMoreConductors ? 1 : 0),
  //                   itemBuilder: (context, index) {
  //                     if (index == conductorViewModel.filteredConductors.length) {
  //                       return conductorViewModel.hasMoreConductors
  //                           ? Center(
  //                         child: Padding(
  //                           padding: EdgeInsets.all(10),
  //                           child: CircularProgressIndicator(),
  //                         ),
  //                       )
  //                           : Center(
  //                         child: Padding(
  //                           padding: EdgeInsets.all(10),
  //                           child: Text(
  //                             "No more conductors to load",
  //                             style: TextStyle(color: Colors.grey, fontSize: 16),
  //                           ),
  //                         ),
  //                       );
  //                     }
  //                     final conductor = conductorViewModel.filteredConductors[index];
  //                     return Card(
  //                       margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  //                       elevation: 3,
  //                       child: ListTile(
  //                         title: Text(conductor.conductorName ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.bold)),
  //                         subtitle: Text('Status: ${conductor.conductorStatus}', style: TextStyle(color: Colors.grey[600])),
  //                         trailing: Icon(Icons.chevron_right, color: Colors.blue),
  //                         onTap: () {},
  //                       ),
  //                     );
  //                   },
  //                 ),
  //               ),
  //             ),
  //           ],
  //         );
  //       },
  //     ),
  //     floatingActionButton: FloatingActionButton(
  //       onPressed: () {
  //         Navigator.pushNamed(context, '/conductor-verification');
  //       },
  //       backgroundColor: Color(0xFF00559D),
  //       child: Icon(Icons.add, color: Colors.white),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final conductorViewModel = Provider.of<ConductorViewModel>(context);

    print("Filtered Conductors count: ${conductorViewModel.filteredConductors.length}");

    // Statistics
    final totalConductors = conductorViewModel.filteredConductors.length;
    final totalVerified = conductorViewModel.filteredConductors
        .where((conductor) => conductor.conductorVerification.toLowerCase() == 'verified')
        .length;
    final totalUnverified = totalConductors - totalVerified;
    final totalAlloted = conductorViewModel.filteredConductors
        .where((conductor) => conductor.conductorAllotment?.toLowerCase() == 'allotted')
        .length;
    final totalUnalloted = totalConductors - totalAlloted;
    final totalTerminated = conductorViewModel.filteredConductors
        .where((conductor) => conductor.conductorStatus.toLowerCase() == 'terminate')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Conductors', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF00559D),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // body: Consumer<ConductorViewModel>(
      //   builder: (context, viewModel, child) {
      //     if (viewModel.isLoading && viewModel.pagedConductors.isEmpty) {
      //       return Center(child: CircularProgressIndicator());
      //     }
      //
      //     if (viewModel.errorMessage.isNotEmpty) {
      //       return Center(child: Text(viewModel.errorMessage, style: TextStyle(color: Colors.red)));
      //     }
      //
      //     if (viewModel.pagedConductors.isEmpty) {
      //       return Center(child: Text("No conductors found."));
      //     }
      //
      //     return Column(
      //       children: [
      //         _buildSearchField(viewModel),
      //         _buildStatistics(totalConductors, totalVerified, totalUnverified, totalAlloted, totalUnalloted, totalTerminated, viewModel),
      //         Expanded(
      //           child: RefreshIndicator(
      //             onRefresh: () async {
      //               await viewModel.performRefresh();
      //             },
      //             child: ListView.builder(
      //               controller: _scrollController,
      //               itemCount: viewModel.pagedConductors.length + (viewModel.hasMoreConductors ? 1 : 0),
      //               itemBuilder: (context, index) {
      //                 if (index == viewModel.pagedConductors.length && _searchQuery.isEmpty) {
      //                   return viewModel.hasMoreConductors
      //                       ? Center(
      //                     child: Padding(
      //                       padding: EdgeInsets.all(10),
      //                       child: CircularProgressIndicator(),
      //                     ),
      //                   )
      //                       : Center(
      //                     child: Padding(
      //                       padding: EdgeInsets.all(10),
      //                       child: Text(
      //                         "No more conductors to load",
      //                         style: TextStyle(color: Colors.grey, fontSize: 16),
      //                       ),
      //                     ),
      //                   );
      //                 }
      //                 final conductor = viewModel.pagedConductors[index];
      //                // return _buildConductorListItem(conductor);
      //                 return _buildConductorCard(context, conductor);
      //               },
      //             ),
      //           ),
      //         ),
      //       ],
      //     );
      //   },
      // ),

      body: Consumer<ConductorViewModel>(
        builder: (context, viewModel, child) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!viewModel.hasFetchedData) {
              viewModel.clearAllData(); // Clear data when entering the page
              await viewModel.performRefresh(); // Fetch fresh data only once
              viewModel.hasFetchedData = true; // Prevent continuous refreshing
            }
          });

          return RefreshIndicator(
            onRefresh: () async {
              _searchQuery = ""; // Clear search query on manual refresh
              viewModel.clearAllData();
              await viewModel.performRefresh(); // Manually fetch fresh data
            },
            child: viewModel.isLoading && viewModel.pagedConductors.isEmpty
                ? Center(child: CircularProgressIndicator())
                : viewModel.errorMessage.isNotEmpty
                ? ListView(
              physics: AlwaysScrollableScrollPhysics(),
              children: [
                Center(
                  child: Padding(
                    padding: SizeConfig.adaptivePadding(16.0),
                    child: Text(viewModel.errorMessage, style: TextStyle(color: Colors.red)),
                  ),
                ),
              ],
            )
                : viewModel.pagedConductors.isEmpty
                ? ListView(
              physics: AlwaysScrollableScrollPhysics(),
              children: [
                Center(
                  child: Padding(
                    padding: SizeConfig.adaptivePadding(16.0),
                    child: Text("No Conductors found."),
                  ),
                ),
              ],
            )
                : Column(
              children: [
                _buildSearchField(viewModel),
                _buildStatistics(totalConductors, totalVerified, totalUnverified, totalAlloted, totalUnalloted, totalTerminated, viewModel),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: viewModel.pagedConductors.length + (viewModel.hasMoreConductors ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == viewModel.pagedConductors.length && _searchQuery.isEmpty) {
                        return viewModel.hasMoreConductors
                            ? Center(
                          child: Padding(
                            padding:SizeConfig.adaptivePadding(10.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                            : Center(
                          child: Padding(
                            padding: SizeConfig.adaptivePadding(10.0),
                            child: Text(
                              "No more Drivers to load",
                              style: TextStyle(color: Colors.grey, fontSize: SizeConfig.adaptiveFontSize(16.0)),
                            ),
                          ),
                        );
                      }
                      final conductor = viewModel.pagedConductors[index];
                      // return _buildConductorListItem(conductor);
                      return _buildConductorCard(context, conductor);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/conductor-verification');
        },
        backgroundColor: Color(0xFF00559D),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }


  /// Build the search field with a dropdown for selection
  // Widget _buildSearchField(ConductorViewModel viewModel) {
  //   return Padding(
  //     padding: const EdgeInsets.all(8.0),
  //     child: Card(
  //       elevation: 2,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
  //       child: Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
  //         child: Row(
  //           children: [
  //             Expanded(
  //               child: TextField(
  //                 decoration: InputDecoration(
  //                   labelText: 'Search Conductors',
  //                   border: InputBorder.none,
  //                   prefixIcon: Icon(Icons.search),
  //                 ),
  //                 onChanged: (query) {
  //                   setState(() {
  //                     _searchQuery = query;
  //                   });
  //                   viewModel.setSearchQuery(query);
  //
  //                   if (_selectedSearchBy != 'Select Search By') {
  //                     final searchCriteriaMap = {
  //
  //                       'Conductor Name': 'name',
  //                       'Conductor Mobile No': 'mobile',
  //                       'Conductor Aadhaar No': 'adhar_card',
  //                       'Conductor License No': 'conductor_licence_no',
  //                       'conductor Token No' : 'token_no',
  //                       'Unselect': null,
  //                     };
  //                     final searchByKey = searchCriteriaMap[_selectedSearchBy];
  //
  //                     if (searchByKey != null && query.isNotEmpty) {
  //                       viewModel.setSearchCriteria(searchByKey);
  //                       // viewModel.performFetch(); // Fetch both APIs if search criteria is selected
  //                       viewModel.debounceSearch(query);
  //                     }else{
  //                        viewModel.setSearchQuery(query); // Local search
  //
  //                     }
  //                   }
  //                 },
  //               ),
  //             ),
  //             IconButton(
  //               icon: Icon(Icons.filter_list),
  //               onPressed: () {
  //                 _showSearchByDropdown();
  //               },
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSearchField(ConductorViewModel viewModel) {
    return Padding(
      padding: EdgeInsets.all(SizeConfig.padding(8.0)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: SizeConfig.adaptiveWidth(MediaQuery.of(context).size.width)), // Ensure it takes full width
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8.0))),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(8.0), vertical: SizeConfig.adaptiveHeight(4.0)),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: _selectedSearchBy == 'Select Search By'
                          ? 'Search Conductors'
                          : 'Search by $_selectedSearchBy',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: Color(0xFF00559D)),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                        icon: Icon(Icons.clear, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _searchQuery = "";
                            _selectedSearchBy = 'Select Search By';
                          });
                          viewModel.setSearchQuery("");
                          viewModel.setSearchCriteria(null);
                          viewModel.performRefresh();
                        },
                      )
                          : null,
                    ),
                    onChanged: (query) {
                      setState(() {
                        _searchQuery = query;
                      });

                      if (query.isEmpty) {
                        setState(() {
                          _selectedSearchBy = 'Select Search By';
                        });
                        viewModel.setSearchQuery("");
                        viewModel.setSearchCriteria(null);
                        viewModel.performRefresh();
                      } else {
                        viewModel.setSearchQuery(query);
                        if (_selectedSearchBy != 'Select Search By') {
                          viewModel.fetchConductorsBySearchCriteria(
                              _getSearchKey(_selectedSearchBy), query);
                        } else {
                          viewModel.debounceSearch(query);
                        }
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.filter_list, color: Color(0xFF00559D)),
                  onPressed: _showSearchByDropdown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



  /// Show the search by dropdown on filter icon click
  // void _showSearchByDropdown() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: Text('Search By'),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ...['Select Search By', 'Conductor Name', 'Conductor Mobile No', 'Conductor Aadhaar No', 'Conductor License No', 'conductor Token No']
  //               .map((value) => RadioListTile<String>(
  //             title: Text(value),
  //             value: value,
  //             groupValue: _selectedSearchBy,
  //             onChanged: (newValue) {
  //               setState(() {
  //                 _selectedSearchBy = newValue!;
  //               });
  //               Navigator.of(context).pop();
  //             },
  //           ))
  //               .toList(),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // void _showSearchByDropdown() {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (context) {
  //       return Consumer<ConductorViewModel>(
  //         builder: (context, viewModel, child) {
  //           return Container(
  //             padding: EdgeInsets.all(10),
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 Text('Search By', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  //                 Divider(),
  //                 ...['Conductor Name', 'Conductor Mobile No', 'Conductor Aadhaar No', 'Conductor License No', 'Conductor Token No']
  //                     .map((value) => RadioListTile<String>(
  //                   title: Text(value),
  //                   value: value,
  //                   groupValue: _selectedSearchBy,
  //                   onChanged: (newValue) {
  //                     setState(() {
  //                       _selectedSearchBy = newValue!;
  //                     });
  //                     Navigator.of(context).pop();
  //                   },
  //                 ))
  //                     .toList(),
  //               ],
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  void _showSearchByDropdown() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Consumer<ConductorViewModel>(
          builder: (context, viewModel, child) {
            return Container(
              padding: SizeConfig.adaptivePadding(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Search By', style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18), fontWeight: FontWeight.bold)),
                  Divider(),
                  ...[
                    'Conductor Name',
                    'Conductor Mobile No',
                    'Conductor Aadhaar No',
                    'Conductor License No',
                    'Conductor Token No'
                  ].map((value) => RadioListTile<String>(
                    title: Text(value),
                    value: value,
                    groupValue: _selectedSearchBy,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedSearchBy = newValue!;
                      });
                      viewModel.setSearchCriteria(_getSearchKey(newValue!));
                      if (_searchQuery.isNotEmpty) {
                        viewModel.fetchConductorsBySearchCriteria(
                            _getSearchKey(newValue!), _searchQuery);
                      }
                      Navigator.of(context).pop();
                    },
                  )),
                ],
              ),
            );
          },
        );
      },
    );
  }


  String? _getSearchKey(String criteria) {
    const searchCriteriaMap = {
      'Conductor Name': 'name',
      'Conductor Mobile No': 'mobile',
      'Conductor Aadhaar No': 'adhar_card',
      'Conductor License No': 'conductor_licence_no',
      'Conductor Token No': 'token_no',
    };
    return searchCriteriaMap[criteria];
  }

  /// Helper method to create filter option buttons
  Widget _buildFilterOption(String label, int count) {
    return ListTile(
      title: Text('$label: $count'),
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
        final conductorViewModel = Provider.of<ConductorViewModel>(context, listen: false);
        conductorViewModel.setFilter(_selectedFilter);
        Navigator.pop(context); // Close dialog after selection
      },
    );
  }


  /// Build the statistics section with two rows.
  // Widget _buildStatistics(int total, int verified, int unverified, int allotted, int unallotted, int terminated, ConductorViewModel viewModel) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
  //     child: Column(
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             // Left: Verified and Allotted
  //             Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 _buildChip('Verified', verified, Colors.green.withOpacity(0.2), Colors.green, 'Verified', ),
  //                 const SizedBox(height: 8.0), // Add spacing between chips
  //                 _buildChip('Allotted', allotted, Colors.teal.withOpacity(0.2), Colors.teal, 'Allotted'),
  //               ],
  //             ),
  //             // Center: Total Conductors
  //             Expanded(
  //               child: Center(
  //                 child: _buildChip('Total Conductors', total, Colors.blue.withOpacity(0.2), Colors.blue, 'All'),
  //               ),
  //             ),
  //             // Right: Unverified, Unallotted, and Terminated
  //             Column(
  //               crossAxisAlignment: CrossAxisAlignment.end,
  //               children: [
  //                 _buildChip('Unverified', unverified, Colors.red.withOpacity(0.2), Colors.red, 'Unverified'),
  //                 const SizedBox(height: 8.0), // Add spacing between chips
  //                 _buildChip('Unallotted', unallotted, Colors.brown.withOpacity(0.2), Colors.brown, 'Unallotted'),
  //                 const SizedBox(height: 8.0), // Add spacing between chips
  //                 // _buildChip('Terminated', terminated, Colors.blueGrey.withOpacity(0.2), Colors.blueGrey, 'Terminated'),
  //               ],
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }
  //
  // Widget _buildChip(String label, int count, Color fillColor, Color borderColor, String filter) {
  //   bool isSelected = _selectedFilter == filter;
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _selectedFilter = filter;
  //       });
  //       final conductorViewModel = Provider.of<ConductorViewModel>(context, listen: false);
  //       conductorViewModel.setFilter(_selectedFilter);
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
  //       margin: const EdgeInsets.only(right: 8.0), // Space between chips
  //       decoration: BoxDecoration(
  //         color: isSelected ? borderColor : fillColor, // Fill color for the chip
  //         borderRadius: BorderRadius.circular(16.0), // Rounded corners
  //         border: Border.all(color: borderColor, width: 1.5), // Border with specified color and width
  //       ),
  //       child: Row(
  //         mainAxisSize: MainAxisSize.min, // Makes the chip size adapt to its content
  //         children: [
  //           Text(
  //             label,
  //             style: TextStyle(
  //               color: isSelected ? Colors.white : borderColor,
  //               fontWeight: FontWeight.bold,
  //               fontSize: 14.0,
  //             ),
  //           ),
  //           const SizedBox(width: 8.0), // Space between label and count
  //           Text(
  //             count.toString(),
  //             style: TextStyle(
  //               color: isSelected ? Colors.white : borderColor,
  //               fontSize: 14.0,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  //
  // Widget _buildBadge(String value, Color fillColor, Color borderColor) {
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
  //     margin: const EdgeInsets.only(right: 8.0), // Space between badges if displayed side by side
  //     decoration: BoxDecoration(
  //       color: fillColor, // Background color of the badge
  //       borderRadius: BorderRadius.circular(12.0), // Rounded corners
  //       border: Border.all(color: borderColor, width: 1.5), // Border color and thickness
  //     ),
  //     child: Text(
  //       value,
  //       style: TextStyle(
  //         color: borderColor, // Text color matches the border
  //         fontWeight: FontWeight.bold,
  //         fontSize: 14.0, // Adjust font size as needed
  //       ),
  //       textAlign: TextAlign.center,
  //     ),
  //   );
  // }

  //String _selectedFilter = 'All'; // Default filter

  // Widget _buildStatistics(
  //     int total, int verified, int unverified, int allotted, int unallotted,int terminated, ConductorViewModel viewModel) {
  //   return Padding(
  //     padding: SizeConfig.adaptivePadding(8.0),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         // Left Column: Verified and Allotted
  //         Expanded(
  //           flex: 2,
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               _buildChip('Verified', verified, Colors.green.withOpacity(0.2), Colors.green, 'Verified', viewModel),
  //               SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
  //               _buildChip('Allotted', allotted, Colors.teal.withOpacity(0.2), Colors.teal, 'Allotted', viewModel),
  //             ],
  //           ),
  //         ),
  //         // Center Column: Total Conductors
  //         Expanded(
  //           flex: 3,
  //           child: Center(
  //             child: FittedBox(
  //               fit: BoxFit.scaleDown,
  //               child: _buildChip('Total Conductors', total, Colors.blue.withOpacity(0.2), Colors.blue, 'All', viewModel),
  //             ),
  //           ),
  //         ),
  //         // Right Column: Unverified and Unallotted
  //         Expanded(
  //           flex: 2,
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.end,
  //             children: [
  //               _buildChip('Unverified', unverified, Colors.red.withOpacity(0.2), Colors.red, 'Unverified', viewModel),
  //               SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
  //               _buildChip('Unallotted', unallotted, Colors.brown.withOpacity(0.2), Colors.brown, 'Unallotted', viewModel),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildStatistics(
      int total,
      int verified,
      int unverified,
      int allotted,
      int unallotted,
      int terminated,
      ConductorViewModel viewModel,
      ) {
    double screenWidth = SizeConfig.screenWidth;

    return Container(
      width: screenWidth,
      padding: SizeConfig.adaptivePadding(12.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double spacing = SizeConfig.adaptiveWidth(8.0);

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column (Verified, Allotted)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildChip('Verified', verified, Colors.green.withOpacity(0.2), Colors.green, 'Verified', viewModel),
                  SizedBox(height: spacing),
                  _buildChip('Allotted', allotted, Colors.teal.withOpacity(0.2), Colors.teal, 'Allotted', viewModel),
                ],
              ),

              // Center (Total Conductors)
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _buildChip(
                      'Total Conductors',
                      total,
                      Colors.blue.withOpacity(0.2),
                      Colors.blue,
                      'All',
                      viewModel,
                    ),
                  ),
                ),
              ),

              // Right column (Unverified, Unallotted)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildChip('Unverified', unverified, Colors.red.withOpacity(0.2), Colors.red, 'Unverified', viewModel),
                  SizedBox(height: spacing),
                  _buildChip('Unallotted', unallotted, Colors.brown.withOpacity(0.2), Colors.brown, 'Unallotted', viewModel),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildChip(String label, int count, Color fillColor, Color borderColor, String filter, ConductorViewModel viewModel) {
    bool isSelected = _selectedFilter == filter;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });

        // Update filter in ViewModel
        Future.delayed(Duration(milliseconds: 50), () {
          viewModel.setFilter(_selectedFilter);
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10.0), vertical: SizeConfig.adaptiveHeight(8.0)),
        margin: EdgeInsets.only(right: SizeConfig.adaptiveWidth(8.0)),
        decoration: BoxDecoration(
          color: isSelected ? borderColor : fillColor,
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
          border: Border.all(color: borderColor, width: SizeConfig.adaptiveWidth(1.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : borderColor,
                fontWeight: FontWeight.bold,
                fontSize: SizeConfig.adaptiveFontSize(14.0),
              ),
            ),
            SizedBox(width: SizeConfig.adaptiveWidth(6.0)),
            Text(
              count.toString(),
              style: TextStyle(
                color: isSelected ? Colors.white : borderColor,
                fontSize: SizeConfig.adaptiveFontSize(14.0),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildBadge(String value, Color fillColor, Color borderColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12.0), vertical: SizeConfig.adaptiveHeight(6.0)),
      margin: EdgeInsets.only(right: SizeConfig.adaptiveWidth(8.0)),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
        border: Border.all(color: borderColor, width: SizeConfig.adaptiveWidth(1.5)),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: borderColor,
          fontWeight: FontWeight.bold,
          fontSize: SizeConfig.adaptiveFontSize(14.0),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  ///Build the New conductor List view.

  // Widget _buildConductorCard(BuildContext context, Conductor conductor) {
  //   final conductorAllotment = conductor.conductorAllotment.toLowerCase();
  //   final allotmentColor = conductorAllotment == 'allotted' ? Colors.green : Colors.red;
  //   final isVerified = conductor.conductorVerification.toLowerCase() == 'verified';
  //   final conductorStatus = conductor.conductorStatus.toLowerCase();
  //   final statusColor = conductorStatus == 'active'
  //       ? Colors.green
  //       : conductorStatus == 'terminate'
  //       ? Colors.blueGrey
  //       : Colors.red;
  //
  //   return Card(
  //     margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
  //     child: Stack(
  //       children: [
  //         Column(
  //           children: [
  //             ListTile(
  //               onTap: () {
  //                 Navigator.pushNamed(context, '/conductor-detail', arguments: conductor);
  //               },
  //               title: Text(
  //                 conductor.conductorName,
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.bold,
  //                   fontSize: 20,
  //                   color: isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
  //                 ),
  //               ),
  //               subtitle: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   _buildInfoRow('License No', conductor.conductorLicenseNo),
  //                   _buildInfoRow('Token No', conductor.conductorTokenNumber),
  //                   _buildInfoRow('Aadhaar No', conductor.aadhaarCard),
  //                   _buildInfoRow('Mobile No', conductor.conductorMobile),
  //                   Padding(
  //                     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //                     child: Row(
  //                       children: [
  //                         _buildBadge(conductor.conductorStatus, statusColor.withOpacity(0.2), statusColor),
  //                         _buildBadge(conductor.conductorAllotment, allotmentColor.withOpacity(0.2), allotmentColor),
  //                       ],
  //                     ),
  //                   ),
  //                   Padding(
  //                     padding: const EdgeInsets.only(top: 8.0),
  //                     child: Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         ElevatedButton(
  //                           onPressed: () {
  //                             String statusMessage = conductor.conductorStatus == 'Active'
  //                                 ? 'Are you sure you want to change status to Inactive?'
  //                                 : 'Are you sure you want to change status to Active?';
  //                             showCustomBottomSheet(
  //                               context: context,
  //                               message: statusMessage,
  //                               onConfirm: () async {
  //                                 await _changeConductorStatus(context, conductor);
  //                               },
  //                               onCancel: () => Navigator.pop(context),
  //                             );
  //                           },
  //                           style: ElevatedButton.styleFrom(
  //                             backgroundColor: const Color(0xFF00559D),
  //                             shape: RoundedRectangleBorder(
  //                               borderRadius: BorderRadius.circular(10.0),
  //                             ),
  //                           ),
  //                           child: Text(
  //                             _getLeftButtonLabel(conductor),
  //                             style: const TextStyle(color: Colors.white),
  //                           ),
  //                         ),
  //                         ElevatedButton(
  //                           onPressed: () {
  //                             _handleRightButtonAction(context, conductor);
  //                           },
  //                           style: ElevatedButton.styleFrom(
  //                             foregroundColor: Colors.white,
  //                             backgroundColor: _getRightButtonLabel(conductor).buttonColor,
  //                           ),
  //                           child: Row(
  //                             children: [
  //                               Text(
  //                                 _getRightButtonLabel(conductor).label,
  //                                 style: TextStyle(color: Colors.white),
  //                               ),
  //                               if (_getRightButtonLabel(conductor).hasPendingBadge)
  //                                 Padding(
  //                                   padding: const EdgeInsets.only(left: 8.0),
  //                                   child: Container(
  //                                     padding: EdgeInsets.all(4.0),
  //                                     decoration: BoxDecoration(
  //                                       color: Colors.red,
  //                                       shape: BoxShape.circle,
  //                                     ),
  //                                     child: Icon(
  //                                       Icons.error,
  //                                       color: Colors.white,
  //                                       size: 18.0,
  //                                     ),
  //                                   ),
  //                                 ),
  //                             ],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               trailing: Icon(Icons.arrow_forward_ios, color: Colors.blue),
  //             ),
  //           ],
  //         ),
  //         Positioned(
  //           top: 8,
  //           right: 8,
  //           child: _buildVerificationBadge(conductor.conductorVerification),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildConductorCard(BuildContext context, Conductor conductor) {
    final conductorAllotment = conductor.conductorAllotment.toLowerCase();
    final allotmentColor = conductorAllotment == 'allotted' ? Colors.green : Colors.red;
    final isVerified = conductor.conductorVerification.toLowerCase() == 'verified';
    final conductorStatus = conductor.conductorStatus.toLowerCase();
    final statusColor = conductorStatus == 'active'
        ? Colors.green
        : conductorStatus == 'terminate'
        ? Colors.blueGrey
        : Colors.red;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/conductor-detail', arguments: conductor);
      },
      child: Card(
        margin: EdgeInsets.all(SizeConfig.margin(10.0)),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(SizeConfig.padding(10.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (conductor.photoFile != null && conductor.photoFile!.isNotEmpty) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return Dialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                height: SizeConfig.height(0.7 * 812),
                                child: Stack(
                                  children: [
                                    Image.network(
                                      conductor.photoFile!,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) {
                                        return _buildPlaceholderImage();
                                      },
                                    ),
                                    Positioned(
                                      top: SizeConfig.height(8.0),
                                      right: SizeConfig.width(8.0),
                                      child: IconButton(
                                        icon: Icon(Icons.close, color: Colors.red),
                                        onPressed: () => Navigator.of(context).pop(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }
                    },
                    child: CircleAvatar(
                      radius: SizeConfig.radius(40),
                      backgroundColor: Colors.grey[300],
                      backgroundImage: conductor.photoFile != null && conductor.photoFile!.isNotEmpty
                          ? NetworkImage(conductor.photoFile!)
                          : null,
                      child: conductor.photoFile == null || conductor.photoFile!.isEmpty
                          ? Icon(Icons.person, size: SizeConfig.iconSize(40), color: Colors.white)
                          : null,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: SizeConfig.padding(8.0)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          conductor.conductorName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: SizeConfig.fontSize(20.0),
                            color: isVerified ? Colors.teal : Colors.red.withOpacity(0.6),
                          ),
                        ),
                        SizedBox(height: SizeConfig.height(6.0)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildBadge(conductor.conductorStatus, statusColor.withOpacity(0.2), statusColor),
                            SizedBox(width: SizeConfig.width(6.0)),
                            _buildBadge(conductor.conductorAllotment, allotmentColor.withOpacity(0.2), allotmentColor),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildInfoRow('License No', conductor.conductorLicenseNo),
                  _buildInfoRow('Token No', conductor.conductorTokenNumber),
                  _buildInfoRow('Aadhaar No', conductor.aadhaarCard),
                  _buildInfoRow('Mobile No', conductor.conductorMobile),
                  Padding(
                    padding: EdgeInsets.only(top: SizeConfig.padding(10.0)),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              String statusMessage = conductor.conductorStatus == 'active'
                                  ? 'Are you sure you want to change status to Inactive?'
                                  : 'Are you sure you want to change status to Active?';
                              showCustomBottomSheet(
                                context: context,
                                message: statusMessage,
                                onConfirm: () async {
                                  await _changeConductorStatus(context, conductor);
                                },
                                onCancel: () => Navigator.pop(context),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00559D),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(SizeConfig.radius(10.0)),
                              ),
                            ),
                            child: FittedBox(
                              child: Text(
                                _getLeftButtonLabel(conductor),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: SizeConfig.width(8.0)),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              _handleRightButtonAction(context, conductor);
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: _getRightButtonLabel(conductor).buttonColor,
                            ),
                            child: FittedBox(
                              child: Row(
                                children: [
                                  Text(
                                    _getRightButtonLabel(conductor).label,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  if (_getRightButtonLabel(conductor).hasPendingBadge)
                                    Padding(
                                      padding: EdgeInsets.only(left: SizeConfig.padding(3.0)),
                                      child: Container(
                                        padding: EdgeInsets.all(SizeConfig.padding(2.0)),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.error,
                                          color: Colors.white,
                                          size: SizeConfig.iconSize(16.0).clamp(12.0, 24.0),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: SizeConfig.height(8),
              right: SizeConfig.width(8),
              child: _buildVerificationBadge(conductor.conductorVerification),
            ),
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: SizeConfig.width(12.0)),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.blue,
                    size: SizeConfig.iconSize(24.0),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildPlaceholderImage() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person, size: SizeConfig.iconSize(100), color: Colors.grey),
          SizedBox(height: SizeConfig.height(10.0)),
          Text(
            'No image available',
            style: TextStyle(fontSize: SizeConfig.fontSize(16), color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Future<void> _changeConductorStatus(BuildContext context, Conductor conductor) async {
    try {
      Navigator.pop(context);
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }
      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'changeStatus.php',
        body: {
          'type': 'conductor',
          'id': conductor.conductorId,
          'update': 'status',
          'token': token,
        },
        onSuccess: (data) => data,
      );
      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status updated successfully!')),
        );
        final viewModel = Provider.of<ConductorViewModel>(context, listen: false);
        await viewModel.performRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: ${response['message'] ?? 'Unknown error'}')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update status. Please try again later.')),
      );
    }
  }

  void _handleRightButtonAction(BuildContext context, Conductor conductor) {
    if (conductor.conductorAllotment.toLowerCase() == 'allotted' &&
        conductor.conductorVerification.toLowerCase() == 'verified') {
      String allotmentMessage = 'Are you sure! you want to Deallocate the Conductor?';
      showCustomBottomSheet(
        context: context,
        message: allotmentMessage,
        onConfirm: () async {
          _deallocateConductor(conductor);
        },
        onCancel: () => Navigator.pop(context),
      );
      //_deallocateConductor(conductor);
    } else if (_getRightButtonLabel(conductor).label == 'Update Details') {
      Navigator.pushNamed(context, '/conductor-detail', arguments: conductor);
    } else {
      _verifyConductor(context, conductor);
    }

  }




  /// Build an info row for conductor details.
  // Widget _buildInfoRow(String label, String value,
  //     {Color textColor = Colors.black, bool bordered = false}) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 4.0),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Text(label, style: TextStyle(color: Colors.black)),
  //         Container(
  //           decoration: bordered
  //               ? BoxDecoration(
  //             border: Border.all(color: textColor),
  //             borderRadius: BorderRadius.circular(4.0),
  //           )
  //               : null,
  //           padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
  //           child: Text(
  //             value,
  //             style: TextStyle(
  //               fontWeight: FontWeight.bold,
  //               color: textColor,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildInfoRow(String label, String value,
      {Color textColor = Colors.black, bool bordered = false}) {
    return Padding(
      padding: EdgeInsets.only(
        right: SizeConfig.adaptiveWidth(30.0),
        top: SizeConfig.adaptiveHeight(4.0),
        bottom: SizeConfig.adaptiveHeight(4.0),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: bordered
              ? Border(bottom: BorderSide(color: Colors.grey.shade300, width: SizeConfig.adaptiveWidth(1.0)))
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor, // Make label bold
                fontSize: SizeConfig.adaptiveFontSize(18.0), // Font size for label
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: Colors.grey.shade600, // Greyish color for the label
                fontSize: SizeConfig.adaptiveFontSize(18.0), // Font size for value
              ),
            ),
          ],
        ),
      ),
    );
  }


  /// Get the filter message for display
  String _getFilterMessage() {
    switch (_selectedFilter) {
      case 'Verified':
        return 'Showing Verified Conductors';
      case 'Unverified':
        return 'Showing Unverified Conductors';
      case 'Allotted':
        return 'Showing Allotted Conductors';
      case 'Unallotted':
        return 'Showing Unallotted Conductors';
      case 'Terminated':
        return 'Showing Terminated Conductors';
      default:
        return 'Showing All Conductors';
    }
  }

  String _getLeftButtonLabel(conductor) {
    if (conductor.conductorStatus == 'Active') {
      return 'Inactivate Status';
    } else if (conductor.conductorStatus == 'InActive') {
      return 'Activate Status';
    }
    return '';
  }

  ButtonDetails _getRightButtonLabel(Conductor conductor) {
    // List of required fields
    List<String> requiredFields = [
      conductor.aadhaarCard ?? '', // Use '' if it's null
      conductor.conductorMobile ?? '', // Use '' if it's null
      conductor.conductorLicenseNo ?? '', // Use '' if it's null
      conductor.conductorTokenNumber ?? '', // Use '' if it's null
      conductor.conductorBranchName ?? '', // Use '' if it's null
    ];

    // Check if any field is empty
    bool hasPendingDetails = requiredFields.any((field) => field.isEmpty);

    // Debugging: Print individual driver details
    print('conductor Details:');
    print('Adhar Card: ${conductor.aadhaarCard}');
    print('Conductor Mobile: ${conductor.conductorMobile}');
    print('Conductor License No: ${conductor.conductorLicenseNo}');
    print('Conductor Token No: ${conductor.conductorTokenNumber}');
    print('Conductor Name: ${conductor.conductorName}');
    print('Is OTP Verified: ${conductor.isOtpVerified}');
    print('Has Pending Details: $hasPendingDetails');

    // Determine button text, badge, and color
    if (conductor.conductorAllotment == 'Allotted' && conductor.conductorVerification.toLowerCase() == 'verified') {
      return ButtonDetails(
        label: 'Deallocate Conductor',
        hasPendingBadge: false,
        hasVerifyBadge: false,
        buttonColor: Color(0xFF00559D), // Color for deallocate
      );
    } else if (conductor.conductorAllotment != 'Allotted' &&
        conductor.conductorVerification != 'verified' &&
        !hasPendingDetails) {
      return ButtonDetails(
        label: 'Verify Conductor',
        hasPendingBadge: false,
        hasVerifyBadge: true,
        buttonColor: Colors.teal, // Color for verify
      );
    } else if (hasPendingDetails) {
      return ButtonDetails(
        label: 'Update Details',
        hasPendingBadge: true,// Pending badge is shown
        hasVerifyBadge: false,
        buttonColor: Colors.orange, // Color for pending update
      );
    }

    return ButtonDetails(
      label: '',
      hasPendingBadge: false,
      hasVerifyBadge: false,
      buttonColor: Colors.grey, // Default color
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _verifyConductor(BuildContext context, Conductor conductor) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final requestBody = {
        'type': 'conductor',
        'id': conductor.conductorId,
        'update': 'conductor_verification',
        'token': token,
      };
      print('Request body: $requestBody');

      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'changeStatus.php',
        body: requestBody,
        onSuccess: (data) => data,
      );

      print('API Response: $response');

      if (response['status'] == 'success') {
        messenger.showSnackBar(
          const SnackBar(content: Text('Conductor Verified successfully!'),
              backgroundColor: Colors.green),
        );

        // Refresh conductor data
        final viewModel = Provider.of<ConductorViewModel>(
            context, listen: false);
        await viewModel.performRefresh();
      } else {
        // Handle server errors (like status code 500 with JSON error)
        final errorMessage = response['message'] ?? 'Unknown error occurred.';
        messenger.showSnackBar(
          SnackBar(content: Text('Failed to verify: $errorMessage'),
              backgroundColor: Colors.red),
        );
      }
    }catch (error) {
      final msg = error.toString().replaceAll('Exception:', '').trim();

      messenger.showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red,
        ),
      );
    }
    // } catch (error) {
    //   print('Caught error: $error');
    //
    //   // Check if error contains server response (like status 500 with JSON body)
    //   if (error is Exception && error.toString().contains('status code 500')) {
    //     try {
    //       final errorJson = RegExp(r'({.*})').firstMatch(error.toString())?.group(0);
    //       if (errorJson != null) {
    //         final errorResponse = json.decode(errorJson);
    //         messenger.showSnackBar(
    //           SnackBar(content: Text('${errorResponse['message']}'),backgroundColor: Colors.red),
    //         );
    //         return;
    //       }
    //     } catch (e) {
    //       print('Failed to parse error JSON: $e');
    //     }
    //   }
    //
    //   // Fallback for unexpected errors
    //   messenger.showSnackBar(
    //     SnackBar(content: Text('Unexpected error: ${error.toString()}')),
    //   );
    // }
  }

  Future<void> _deallocateConductor(Conductor conductor) async {
    Navigator.pop(context);
    try {
      final token = await ApiService().getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token available. Please log in again.');
      }

      final response = await ApiService().postRequest<Map<String, dynamic>>(
        'changeStatus.php',
        body: {
          'type': 'conductor',
          'id': conductor.conductorId,
          'update': 'conductor_allotment',
          'token': token,
        },
        onSuccess: (data) => data,
      );

      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Conductor Deallocated successfully')),
        );

        // Refresh conductor data
        final viewModel = Provider.of<ConductorViewModel>(context, listen: false);
        await viewModel.performRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to deallocate: ${response['message'] ?? 'Unknown error'}')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${error.toString()}')),
      );
    }
  }
}
