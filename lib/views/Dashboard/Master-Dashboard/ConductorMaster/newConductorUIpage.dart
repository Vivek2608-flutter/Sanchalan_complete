import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../services/network_service.dart';
import '../../../../view_models/Masters-ViewModel/ConductorMaster/newConductorViewModel.dart';

class NewConductorUIPage extends StatefulWidget {
  @override
  _NewConductorUIPageState createState() => _NewConductorUIPageState();
}

class _NewConductorUIPageState extends State<NewConductorUIPage> {
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = "";
  String _selectedSearchBy = 'Select Search By';

  @override
  void initState() {
    super.initState();
    final viewModel = Provider.of<NewConductorViewModel>(context, listen: false);
    viewModel.fetchConductors();
    _scrollController.addListener(_onScroll);

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<NetworkService>(context, listen: false).initialize(context);
    // });
  }

  void _onScroll() {
    final viewModel = Provider.of<NewConductorViewModel>(context, listen: false);
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100 &&
        !viewModel.isLoading &&
        viewModel.hasMoreConductors) {
      viewModel.fetchNextPage();
    }
  }

  Widget _buildSearchField(NewConductorViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Search Conductors',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (query) {
                    viewModel.setSearchQuery(query);

                    if (_selectedSearchBy != 'Select Search By') {
                      final searchCriteriaMap = {
                        'Conductor Name': 'name',
                        'Conductor Mobile No': 'mobile',
                        'Conductor Aadhaar No': 'adhar_card',
                        'Conductor License No': 'conductor_licence_no',
                        'Conductor Token No': 'token_no',
                      };

                      final searchByKey = searchCriteriaMap[_selectedSearchBy];
                      if (searchByKey != null && query.isNotEmpty) {
                        viewModel.setSearchCriteria(searchByKey);
                        viewModel.performFetch();
                      }
                    }
                  },
                ),
              ),
              IconButton(
                icon: Icon(Icons.filter_list),
                onPressed: () {
                  _showSearchByDropdown();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _showSearchByDropdown() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Consumer<NewConductorViewModel>(
          builder: (context, viewModel, child) {
            return Container(
              padding: EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text('Conductor Name'),
                    onTap: () => _selectSearchBy('Conductor Name'),
                  ),
                  ListTile(
                    title: Text('Conductor Mobile No'),
                    onTap: () => _selectSearchBy('Conductor Mobile No'),
                  ),
                  ListTile(
                    title: Text('Conductor Aadhaar No'),
                    onTap: () => _selectSearchBy('Conductor Aadhaar No'),
                  ),
                  ListTile(
                    title: Text('Conductor License No'),
                    onTap: () => _selectSearchBy('Conductor License No'),
                  ),
                  ListTile(
                    title: Text('Conductor Token No'),
                    onTap: () => _selectSearchBy('Conductor Token No'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _selectSearchBy(String searchBy) {
    setState(() {
      _selectedSearchBy = searchBy;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Conductor List')),
      body: Consumer<NewConductorViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.pagedConductors.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage.isNotEmpty) {
            return Center(child: Text(viewModel.errorMessage, style: TextStyle(color: Colors.red)));
          }

          if (viewModel.pagedConductors.isEmpty) {
            return Center(child: Text("No conductors found."));
          }

          return Column(
            children: [
              _buildSearchField(viewModel),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(10),
                color: Colors.blue.shade50,
                child: Text(
                  "Total Conductors: ${viewModel.totalConductors}",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await viewModel.performRefresh();
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: viewModel.pagedConductors.length + (viewModel.hasMoreConductors ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == viewModel.pagedConductors.length) {
                        return viewModel.hasMoreConductors
                            ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(),
                          ),
                        )
                            : Center(
                          child: Padding(
                            padding: EdgeInsets.all(10),
                            child: Text(
                              "No more conductors to load",
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ),
                        );
                      }
                      final conductor = viewModel.pagedConductors[index];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        elevation: 3,
                        child: ListTile(
                          title: Text(conductor.conductorName ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Status: ${conductor.conductorStatus}', style: TextStyle(color: Colors.grey[600])),
                          trailing: Icon(Icons.chevron_right, color: Colors.blue),
                          onTap: () {},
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
