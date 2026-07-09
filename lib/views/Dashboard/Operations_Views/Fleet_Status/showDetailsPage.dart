import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/Dashboard/Operations_Model/Fleet_Status/fleetstatus_model.dart';
import '../../../../utils/size_config.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Fleet_Status/fleetstatus_viewmodel.dart';

class ShowDetailsPage extends StatefulWidget {
  final String selectedDate;

  const ShowDetailsPage({super.key, required this.selectedDate});

  @override
  State<ShowDetailsPage> createState() => _ShowDetailsPageState();
}

class _ShowDetailsPageState extends State<ShowDetailsPage> {
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FleetStatusViewModel>(context, listen: false)
          .fetchShowDetails(widget.selectedDate);
    });
  }

  Color getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'in sheded':
        return Colors.green;
      case 'out sheded':
        return Colors.orange;
      case '-':
      case null:
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  void showFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                panEnabled: false,
                minScale: 1.0,
                maxScale: 4.0,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                        child: Icon(Icons.broken_image, size: 50, color: Colors.white));
                  },
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const CircleAvatar(
                  backgroundColor: Colors.black54,
                  radius: 20,
                  child: Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showThumbnailPage(List<String> imageUrls) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF00559D),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              "Infraction Pictures",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: imageUrls.length,
            itemBuilder: (context, index) {
              final imageUrl = imageUrls[index];
              return GestureDetector(
                onTap: () => showFullImage(imageUrl),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: (imageUrl.isEmpty)
                        ? Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Text(
                          'Image Not Available',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                    )
                        : Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: Text(
                              'Image Not Available',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ),
                        );
                      },
                    ),

                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final viewModel = Provider.of<FleetStatusViewModel>(context);

    final filteredDetails = viewModel.showDetails.where((vehicle) {
      final reg = vehicle.vehicle.registration?.toLowerCase() ?? '';
      return reg.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00559D),
        title: Text(
          "Fleet Status - ${widget.selectedDate}",
          style: TextStyle(
            fontSize: SizeConfig.adaptiveFontSize(16),
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,
              color: Colors.white, size: SizeConfig.adaptiveIconSize(16)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: EdgeInsets.all(SizeConfig.padding(12)),
        child: Column(
          children: [
            /// 🔍 Search Field
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: "Search by Registration No.",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 16),

            /// Vehicle List
            Expanded(
              child: ListView.builder(
                itemCount: filteredDetails.length,
                itemBuilder: (context, index) {
                  final vehicle = filteredDetails[index];
                  final registration = vehicle.vehicle.registration ?? "-";

                  final morningDuty = vehicle.duties.firstWhere(
                        (duty) => duty.shift == 'Morning',
                    orElse: () => Duty(shift: '', dutyName: '', status: '', remarks: null),
                  );

                  final eveningDuty = vehicle.duties.firstWhere(
                        (duty) => duty.shift == 'Evening',
                    orElse: () => Duty(shift: '', dutyName: '', status: '', remarks: null),
                  );

                  final spareStatus = vehicle.spareInfo.isNotEmpty
                      ? vehicle.spareInfo.first.status ?? "-"
                      : "-";

                  final List<Infraction> infractions = vehicle.infractions;
                  final today = widget.selectedDate;
                  final todayInfraction = infractions.any((i) => i.date == today);
                  final openInfractions = infractions.length;

                  /// Only image URLs
                  final List<String> imageUrls = infractions
                      .where((i) => i.pointPicture != null)
                      .map((i) => i.pointPicture!)
                      .toList();

                  return Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Vehicle registration
                          Row(
                            children: [
                              const Icon(Icons.directions_bus, color: Colors.indigo),
                              const SizedBox(width: 8),
                              Text(
                                registration,
                                style: TextStyle(
                                  fontSize: SizeConfig.adaptiveFontSize(14),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          /// Morning Duty
                          if (morningDuty.shift.isNotEmpty)
                            Row(
                              children: [
                                const Text("Morning: "),
                                Text(morningDuty.dutyName),
                                const SizedBox(width: 8),
                                Chip(
                                  label: Text(morningDuty.status),
                                  backgroundColor: getStatusColor(morningDuty.status),
                                  labelStyle: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),

                          const SizedBox(height: 6),

                          /// Evening Duty
                          if (eveningDuty.shift.isNotEmpty)
                            Row(
                              children: [
                                const Text("Evening: "),
                                Text(eveningDuty.dutyName),
                                const SizedBox(width: 8),
                                Chip(
                                  label: Text(eveningDuty.status),
                                  backgroundColor: getStatusColor(eveningDuty.status),
                                  labelStyle: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),

                          const SizedBox(height: 6),

                          /// Spare / Held-up Reason
                          Row(
                            children: [
                              const Text("Held-up: "),
                              Expanded(
                                child: Text(
                                  spareStatus != "-" ? spareStatus : "No held-up",
                                  style: TextStyle(
                                    color: spareStatus != "-" ? Colors.red : Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          /// Today's Infraction
                          Row(
                            children: [
                              const Text("Today's Infraction: "),
                              Text(todayInfraction ? "Yes" : "No"),
                            ],
                          ),

                          const SizedBox(height: 6),

                          /// Till Date Open Infractions
                          Row(
                            children: [
                              const Text("Till Date Open Infractions: "),
                              Text(
                                openInfractions > 0
                                    ? "$openInfractions"
                                    : "No Open Infraction Found",
                                style: TextStyle(
                                  color: openInfractions > 0 ? Colors.red : Colors.green,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          /// Show Images Chip (click to go to thumbnail page)
                          if (imageUrls.isNotEmpty)
                            GestureDetector(
                              onTap: () => showThumbnailPage(imageUrls),
                              child: Chip(
                                label: Text("Images: ${imageUrls.length}"),
                                avatar: const Icon(Icons.image, color: Colors.blue),
                                backgroundColor: Colors.blue.shade50,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
