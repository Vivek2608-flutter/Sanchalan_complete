import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../view_models/Dashboard/Opeartions_ViewModel/RouteViewModel.dart';
import '../../../view_models/RefreshViewModel.dart';
import '../../../widgets/RefreshWidget.dart';


class RouteMasterPage extends StatefulWidget {
  @override
  _RouteMasterPageState createState() => _RouteMasterPageState();
}

class _RouteMasterPageState extends State<RouteMasterPage> {
  TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<RouteViewModel>(context, listen: false);
      viewModel.fetchRoutes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<RouteViewModel>(context);
    final refreshViewModel = Provider.of<RefreshViewModel>(context);

    final filteredRoutes = viewModel.routes.where((route) {
      return route.routeName.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00559D),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Route Master', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => viewModel.fetchRoutes(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 4.0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => searchQuery = value),
                        decoration: const InputDecoration(
                          labelText: 'Search Routes',
                          border: InputBorder.none,
                          hintText: 'Enter route name',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () {
                        if (_searchController.text.isNotEmpty) {
                          setState(() => searchQuery = _searchController.text);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshWidget(
              onRefresh: () async => viewModel.fetchRoutes(),
              child: viewModel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : viewModel.errorMessage.isNotEmpty
                  ? Center(child: Text(viewModel.errorMessage))
                  : filteredRoutes.isEmpty
                  ? const Center(child: Text('No routes found'))
                  : ListView.builder(
                itemCount: filteredRoutes.length,
                itemBuilder: (context, index) {
                  final route = filteredRoutes[index];
                  return GestureDetector(
                    onTap: () => print('Tapped on ${route.routeName}'),
                    child: Card(
                      margin: const EdgeInsets.all(10),
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              route.routeName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Source: ${route.source}'),
                                    Text('Destination: ${route.destination}'),
                                  ],
                                ),
                                Text('${route.numberOfStops} stops'),
                              ],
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (){
          print('Add new route');
        },
        // onPressed: () => Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => AddNewRoutePage()),
        // ),
        backgroundColor: const Color(0xFF00559D),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
