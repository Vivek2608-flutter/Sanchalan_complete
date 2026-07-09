import 'dart:async';

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';

import '../../../../Utils/size_config.dart';
import '../../../../models/Dashboard/Operations_Model/Stoppage List/StoppageListModel.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage List/StoppageList_ViewModel.dart';
import 'StoppageMapScreen.dart';

class StoppageListPage extends StatefulWidget {
  const StoppageListPage({super.key});

  @override
  State<StoppageListPage> createState() => _StoppageListPageState();
}

class _StoppageListPageState extends State<StoppageListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _lastSearchText = "";
  String _selectedFilter = "all";

  @override
  void initState() {
    super.initState();
    final vm = context.read<StoppageListViewModel>();

    // Fetch initial data after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      vm.fetchStoppages();
    });

    // Auto-scroll pagination
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !vm.isLoading &&
          vm.hasMore) {
        vm.fetchStoppages();
      }
    });

    // Search input with debounce — single listener, no duplicate in onChanged
    _searchController.addListener(() {
      final query = _searchController.text.trim();

      // Only trigger if query actually changed
      if (query == _lastSearchText) return;
      _lastSearchText = query;

      if (_debounce?.isActive ?? false) _debounce!.cancel();

      _debounce = Timer(const Duration(milliseconds: 500), () {
        if (query.isEmpty) {
          setState(() => _selectedFilter = "all");
          vm.clearSearch();
        } else {
          vm.searchStoppages(query);
        }
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();

    // ✅ Back jaane pe — search bar empty hai tabhi clearSearch call karo
    final vm = context.read<StoppageListViewModel>();
    if (_searchController.text.trim().isEmpty) {
      vm.clearSearch();
    }

    _searchController.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════
  // SELECTOR CARDS
  // ═══════════════════════════════════════
  Widget _buildSelectorCards(StoppageListViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSelectorCard(
          label: "Total",
          count: vm.totalStoppages,
          isSelected: _selectedFilter == "all",
          onTap: () {
            setState(() => _selectedFilter = "all");
            // ✅ Sirf filters clear karo, search query preserve rahegi
            vm.applyFilters(
              approvalStatus: null,
              surveyStatus: null,
              bqsType: null,
              stoppageStatus: null,
            );
          },
        ),
        SizedBox(width: SizeConfig.adaptiveWidth(20)),
        _buildSelectorCard(
          label: "Active",
          count: vm.totalActiveStoppages,
          isSelected: _selectedFilter == "active",
          onTap: () {
            setState(() => _selectedFilter = "active");
            // ✅ Search query preserve rahegi + Active filter lagega
            vm.applyFilters(
              approvalStatus: "Approved",
              stoppageStatus: "Active",
            );
          },
        ),
        SizedBox(width: SizeConfig.adaptiveWidth(20)),
        _buildSelectorCard(
          label: "Inactive",
          count: vm.totalInactiveStoppages,
          isSelected: _selectedFilter == "inactive",
          onTap: () {
            setState(() => _selectedFilter = "inactive");
            // ✅ Search query preserve rahegi + Inactive filter lagega
            vm.applyFilters(
              stoppageStatus: "InActive",
              approvalStatus: "Pending",
            );
          },
        ),
      ],
    );
  }

  Widget _buildSelectorCard({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: SizeConfig.adaptiveWidth(100),
        height: SizeConfig.adaptiveHeight(100),
        padding: EdgeInsets.symmetric(
          vertical: SizeConfig.adaptiveHeight(10),
          horizontal: SizeConfig.adaptiveWidth(10),
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(25)),
          border: Border.all(
            color: isSelected ? const Color(0xFF4EA8F0) : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(12),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? const Color(0xFF1A5FA8)
                    : const Color(0xFF555555),
              ),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(6)),
            Container(
              width: SizeConfig.adaptiveWidth(50),
              height: SizeConfig.adaptiveWidth(50),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4EA8F0)
                      : Colors.grey.shade400,
                ),
              ),
              child: Center(
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF1A1A2E)
                        : const Color(0xFF333333),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernCard({
    required IconData icon,
    required String title,
    List<Widget>? children,
    Widget? trailing,
    Color startColor = Colors.blueAccent,
    Color endColor = Colors.lightBlueAccent,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16))),
      margin: EdgeInsets.symmetric(
        vertical: SizeConfig.adaptiveHeight(10),
        horizontal: SizeConfig.adaptiveWidth(16),
      ),
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(18)),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(2, 2),
            ),
          ],
        ),
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    color: Colors.white, size: SizeConfig.adaptiveIconSize(28)),
                SizedBox(width: SizeConfig.adaptiveWidth(12)),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(18),
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
                if (trailing != null) trailing,
              ],
            ),
            if (children != null) ...[
              SizedBox(height: SizeConfig.adaptiveHeight(12)),
              ...children
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String value, {IconData? icon}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(4)),
      child: Row(
        children: [
          if (icon != null)
            Padding(
              padding: EdgeInsets.only(right: SizeConfig.adaptiveWidth(8)),
              child: Icon(icon,
                  size: SizeConfig.adaptiveIconSize(16), color: Colors.white70),
            ),
          Expanded(
            flex: 2,
            child: Text(
              key,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(14),
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(14),
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Search field — NO onChanged debounce (handled in initState listener)
  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.adaptiveWidth(16),
        vertical: SizeConfig.adaptiveHeight(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search Stoppage...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              // ✅ NO onChanged here — listener in initState handles debounce
            ),
          ),
          SizedBox(width: SizeConfig.adaptiveWidth(8)),
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: () => _openFilterBottomSheet(context),
          ),
        ],
      ),
    );
  }

  void _openFilterBottomSheet(BuildContext context) {
    final vm = context.read<StoppageListViewModel>();

    String? approvalStatus = vm.selectedApprovalStatus;
    String? surveyStatus = vm.selectedSurveyStatus;
    String? bqsType = vm.selectedBqsType;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            // ✅ StatefulBuilder wraps dropdowns so selection reflects visually
            return StatefulBuilder(
              builder: (context, setModalState) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(SizeConfig.adaptiveWidth(8)),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: SizeConfig.adaptiveWidth(8),
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.adaptiveWidth(16),
                    vertical: SizeConfig.adaptiveHeight(16),
                  ),
                  child: ListView(
                    controller: scrollController,
                    shrinkWrap: true,
                    children: [
                      // Drag indicator
                      Center(
                        child: Container(
                          width: SizeConfig.adaptiveWidth(60),
                          height: SizeConfig.adaptiveHeight(6),
                          margin: EdgeInsets.only(
                              bottom: SizeConfig.adaptiveHeight(16)),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(
                                SizeConfig.adaptiveWidth(3)),
                          ),
                        ),
                      ),

                      // Header
                      Text(
                        "Filter Options",
                        style: TextStyle(
                          fontSize: SizeConfig.adaptiveFontSize(18),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(24)),

                      // Approval Status
                      DropdownButtonFormField<String>(
                        value: approvalStatus,
                        decoration: InputDecoration(
                          labelText: "Approval Status",
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          labelStyle:
                              const TextStyle(color: Colors.white70),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                SizeConfig.adaptiveWidth(12)),
                            borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                SizeConfig.adaptiveWidth(12)),
                            borderSide:
                                const BorderSide(color: Colors.white),
                          ),
                        ),
                        dropdownColor: Colors.deepPurple,
                        style: const TextStyle(color: Colors.white),
                        items: ["Approved", "Pending"]
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (val) =>
                            setModalState(() => approvalStatus = val),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(16)),

                      // Survey Status
                      DropdownButtonFormField<String>(
                        value: surveyStatus,
                        decoration: InputDecoration(
                          labelText: "Survey Status",
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          labelStyle:
                              const TextStyle(color: Colors.white70),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                SizeConfig.adaptiveWidth(12)),
                            borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                SizeConfig.adaptiveWidth(12)),
                            borderSide:
                                const BorderSide(color: Colors.white),
                          ),
                        ),
                        dropdownColor: Colors.deepPurple,
                        style: const TextStyle(color: Colors.white),
                        items: ["Surveyed", "Pending"]
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (val) =>
                            setModalState(() => surveyStatus = val),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(16)),

                      // BQS Type
                      DropdownButtonFormField<String>(
                        value: bqsType,
                        decoration: InputDecoration(
                          labelText: "BQS Type",
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          labelStyle:
                              const TextStyle(color: Colors.white70),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                SizeConfig.adaptiveWidth(12)),
                            borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                SizeConfig.adaptiveWidth(12)),
                            borderSide:
                                const BorderSide(color: Colors.white),
                          ),
                        ),
                        dropdownColor: Colors.deepPurple,
                        style: const TextStyle(color: Colors.white),
                        items: ["BQS", "Plate"]
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (val) =>
                            setModalState(() => bqsType = val),
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(24)),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: Colors.white70),
                                padding: EdgeInsets.symmetric(
                                  vertical:
                                      SizeConfig.adaptiveHeight(14),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      SizeConfig.adaptiveWidth(12)),
                                ),
                              ),
                              onPressed: () {
                                setState(() => _selectedFilter = "all");
                                vm.applyFilters(
                                  approvalStatus: null,
                                  surveyStatus: null,
                                  bqsType: null,
                                  stoppageStatus: null,
                                );
                                Navigator.pop(context);
                              },
                              child: const Text(
                                "Reset",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          SizedBox(width: SizeConfig.adaptiveWidth(16)),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  vertical:
                                      SizeConfig.adaptiveHeight(14),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      SizeConfig.adaptiveWidth(12)),
                                ),
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.deepPurple,
                              ),
                              onPressed: () {
                                vm.applyFilters(
                                  approvalStatus: approvalStatus,
                                  surveyStatus: surveyStatus,
                                  bqsType: bqsType,
                                );
                                Navigator.pop(context);
                              },
                              child: const Text(
                                "Apply",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: SizeConfig.adaptiveHeight(16)),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        // ✅ Android back button pe bhi reset + pop
        final vm = context.read<StoppageListViewModel>();
        _searchController.clear();
        _lastSearchText = '';
        setState(() => _selectedFilter = "all");
        vm.clearSearch();
        Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: "Stoppage List",
        ),
      // appBar: AppBar(
      //   backgroundColor: const Color(0xFF00559D),
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
      //     onPressed: () {
      //       // ✅ Back jaane se pehle search + filter reset karo
      //       final vm = context.read<StoppageListViewModel>();
      //       _searchController.clear();
      //       _lastSearchText = '';
      //       setState(() => _selectedFilter = "all");
      //       vm.clearSearch();
      //       Navigator.of(context).pop();
      //     },
      //   ),
      //   title: const Text(
      //     "Stoppage List",
      //     style: TextStyle(
      //       color: Colors.white,
      //       fontWeight: FontWeight.bold,
      //     ),
      //   ),
      // ),
      body: Column(
        children: [
          // Search field — outside Consumer (no rebuild needed)
          _buildSearchField(context),
          SizedBox(height: SizeConfig.adaptiveHeight(8)),

          // Selector cards — inside Consumer for count updates
          Consumer<StoppageListViewModel>(
            builder: (context, vm, _) => _buildSelectorCards(vm),
          ),
          SizedBox(height: SizeConfig.adaptiveHeight(12)),

          // List — inside Consumer for data updates
          Expanded(
            child: Consumer<StoppageListViewModel>(
              builder: (context, vm, _) {
                if (vm.isLoading && vm.stoppages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (vm.errorMessage != null && vm.stoppages.isEmpty) {
                  return Center(
                      child: Text('Error: ${vm.errorMessage}'));
                }

                return RefreshIndicator(
                  onRefresh: vm.refreshStoppages,
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount:
                        vm.stoppages.length + (vm.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= vm.stoppages.length) {
                        return Padding(
                          padding:
                              EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
                          child: const Center(
                              child: CircularProgressIndicator()),
                        );
                      }

                      final stoppage = vm.stoppages[index];
                      return GestureDetector(
                        onTap: () {
                          if (stoppage.latitude != null &&
                              stoppage.longitude != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StoppageMapScreen(
                                  latitude: stoppage.latitude!,
                                  longitude: stoppage.longitude!,
                                  name: stoppage.name,
                                  approvalStatus: stoppage.approvalStatus,
                                  surveyStatus: stoppage.surveyStatus,
                                  radius: stoppage.radius,
                                  allStoppages: vm.stoppages
                                      .map((s) => {
                                            'latitude': s.latitude,
                                            'longitude': s.longitude,
                                            'name': s.name,
                                            'approvalStatus':
                                                s.approvalStatus,
                                            'surveyStatus': s.surveyStatus,
                                            'radius': s.radius,
                                          })
                                      .toList(),
                                ),
                              ),
                            ).then((_) {
                              // ✅ StoppageMapScreen se wapas aane pe
                              // search clear karo aur data refresh karo
                              if (!mounted) return;
                              final vm = context.read<StoppageListViewModel>();
                              _searchController.clear();
                              _lastSearchText = '';
                              setState(() => _selectedFilter = "all");
                              vm.clearSearch();
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text("Coordinates not available")),
                            );
                          }
                        },
                        child: _buildModernCard(
                          icon: Icons.location_on,
                          title: stoppage.name,
                          trailing: Text(
                            stoppage.suffix ?? '',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: SizeConfig.adaptiveFontSize(16),
                              color: Colors.white,
                            ),
                          ),
                          startColor: _getCardStartColor(stoppage),
                          endColor: _getCardEndColor(stoppage),
                          children: [
                            _buildKeyValueRow(
                                "Stoppage Code", stoppage.stoppageCode,
                                icon: Icons.code),
                            _buildKeyValueRow(
                              "Coordinates",
                              "${stoppage.latitude}, ${stoppage.longitude}",
                              icon: Icons.location_on,
                            ),
                            _buildKeyValueRow(
                                "District", stoppage.districtRegion,
                                icon: Icons.location_city),
                            _buildKeyValueRow(
                                "District Code", stoppage.districtCode,
                                icon: Icons.receipt_long_rounded),
                            _buildKeyValueRow("State", stoppage.stateCode,
                                icon: Icons.map),
                            _buildKeyValueRow(
                                "BQS Type", stoppage.bqsType ?? '-',
                                icon: Icons.straighten),
                            _buildKeyValueRow("No of BQS",
                                '${stoppage.noOfBqs ?? 0}',
                                icon: Icons.format_list_numbered),
                            _buildKeyValueRow("Approval Status",
                                stoppage.approvalStatus ?? '-',
                                icon: Icons.verified),
                            _buildKeyValueRow("Survey Status",
                                stoppage.surveyStatus ?? '-',
                                icon: Icons.assignment_turned_in),
                            _buildKeyValueRow("Directions",
                                stoppage.towardsDirections ?? '-',
                                icon: Icons.directions),
                            _buildKeyValueRow("Description",
                                stoppage.stoppageDescription ?? '-',
                                icon: Icons.description),
                            SizedBox(height: SizeConfig.adaptiveHeight(12)),
                            if (stoppage.images != null &&
                                stoppage.images!.isNotEmpty)
                              SizedBox(
                                height: SizeConfig.adaptiveHeight(100),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: SizeConfig.adaptiveWidth(80),
                                      child: Text(
                                        "Images",
                                        style: TextStyle(
                                          fontSize:
                                              SizeConfig.adaptiveFontSize(16),
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                        width:
                                            SizeConfig.adaptiveWidth(12)),
                                    Expanded(
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: stoppage.images!.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(
                                                width: SizeConfig
                                                    .adaptiveWidth(8)),
                                        itemBuilder: (context, index) {
                                          final imageUrl =
                                              stoppage.images![index];

                                          // Safe timestamp parsing
                                          String timestamp = 'Unknown';
                                          try {
                                            final uriParts = imageUrl
                                                .split('/')
                                                .last
                                                .split('_');
                                            final dateStr = uriParts[0];
                                            final timeStr = uriParts[1];
                                            final formattedDate =
                                                "${dateStr.substring(0, 4)}-${dateStr.substring(4, 6)}-${dateStr.substring(6, 8)}";
                                            final formattedTime =
                                                "${timeStr.substring(0, 2)}:${timeStr.substring(2, 4)}:${timeStr.substring(4, 6)}";
                                            timestamp =
                                                "$formattedDate $formattedTime";
                                          } catch (_) {
                                            timestamp = 'Unknown';
                                          }

                                          final latitude = stoppage.latitude
                                                  ?.toStringAsFixed(6) ??
                                              "N/A";
                                          final longitude = stoppage
                                                  .longitude
                                                  ?.toStringAsFixed(6) ??
                                              "N/A";

                                          return GestureDetector(
                                            onTap: () => _showImageDialog(
                                              stoppage.images!,
                                              initialIndex: index,
                                              timestamp: timestamp,
                                              latitude: latitude,
                                              longitude: longitude,
                                            ),
                                            child: Stack(
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          SizeConfig
                                                              .adaptiveRadius(
                                                                  12)),
                                                  child: Image.network(
                                                    imageUrl,
                                                    width: SizeConfig
                                                        .adaptiveWidth(120),
                                                    height: SizeConfig
                                                        .adaptiveHeight(100),
                                                    fit: BoxFit.cover,
                                                    loadingBuilder: (context,
                                                        child, progress) {
                                                      if (progress == null)
                                                        return child;
                                                      return const Center(
                                                          child:
                                                              CircularProgressIndicator());
                                                    },
                                                    errorBuilder: (context,
                                                            error,
                                                            stackTrace) =>
                                                        Container(
                                                      color: Colors.grey,
                                                      child: const Icon(
                                                          Icons.broken_image,
                                                          color:
                                                              Colors.white),
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  bottom: 4,
                                                  left: 4,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withOpacity(0.5),
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(4),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          "Lat: $latitude, Long: $longitude",
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                Colors.white,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                        Text(
                                                          "Timestamp: $timestamp",
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                Colors.white,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ), // Scaffold
    ); // PopScope
  }

  Color _getCardStartColor(StoppageList stoppage) {
    if ((stoppage.approvalStatus ?? '').toLowerCase() == 'approved') {
      return Colors.green.shade700;
    } else if ((stoppage.surveyStatus ?? '').toLowerCase() == 'surveyed') {
      return Colors.amber.shade700;
    } else if ((stoppage.approvalStatus ?? '').toLowerCase() == 'pending' &&
        (stoppage.surveyStatus ?? '').toLowerCase() == 'pending') {
      return Colors.black87;
    }
    return Colors.blueAccent;
  }

  Color _getCardEndColor(StoppageList stoppage) {
    if ((stoppage.approvalStatus ?? '').toLowerCase() == 'approved') {
      return Colors.green.shade400;
    } else if ((stoppage.surveyStatus ?? '').toLowerCase() == 'surveyed') {
      return Colors.amber.shade400;
    } else if ((stoppage.approvalStatus ?? '').toLowerCase() == 'pending' &&
        (stoppage.surveyStatus ?? '').toLowerCase() == 'pending') {
      return Colors.black54;
    }
    return Colors.lightBlueAccent;
  }

  void _showImageDialog(
    List<String> images, {
    int initialIndex = 0,
    required String timestamp,
    required String latitude,
    required String longitude,
  }) {
    final PageController pageController =
        PageController(initialPage: initialIndex);
    int currentIndex = initialIndex;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: Stack(
                children: [
                  PhotoViewGallery.builder(
                    pageController: pageController,
                    itemCount: images.length,
                    onPageChanged: (index) {
                      setDialogState(() => currentIndex = index);
                    },
                    builder: (context, index) {
                      return PhotoViewGalleryPageOptions(
                        imageProvider: NetworkImage(images[index]),
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.covered * 3.0,
                      );
                    },
                    loadingBuilder: (context, progress) =>
                        const Center(child: CircularProgressIndicator()),
                  ),
                  // Close button
                  Positioned(
                    top: 40,
                    right: 20,
                    child: IconButton(
                      icon: const Icon(Icons.close,
                          color: Colors.red, size: 28),
                      onPressed: () {
                        pageController.dispose();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  // Bottom overlay — updates with currentIndex
                  Positioned(
                    bottom: 40,
                    left: 20,
                    right: 20,
                    child: Builder(builder: (_) {
                      // Parse metadata for current image
                      String currentTimestamp = 'Unknown';
                      try {
                        final uriParts = images[currentIndex]
                            .split('/')
                            .last
                            .split('_');
                        final dateStr = uriParts[0];
                        final timeStr = uriParts[1];
                        currentTimestamp =
                            "${dateStr.substring(0, 4)}-${dateStr.substring(4, 6)}-${dateStr.substring(6, 8)} "
                            "${timeStr.substring(0, 2)}:${timeStr.substring(2, 4)}:${timeStr.substring(4, 6)}";
                      } catch (_) {
                        currentTimestamp = timestamp;
                      }

                      return Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Lat: $latitude, Long: $longitude",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                            ),
                            Text(
                              "Timestamp: $currentTimestamp",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                            ),
                            Text(
                              "${currentIndex + 1} / ${images.length}",
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() => pageController.dispose());
  }
}