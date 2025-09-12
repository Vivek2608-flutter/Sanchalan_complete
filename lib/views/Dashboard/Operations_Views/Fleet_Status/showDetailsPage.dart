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

  void showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.network(imageUrl),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final viewModel = Provider.of<FleetStatusViewModel>(context);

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
        child: ListView.builder(
          itemCount: viewModel.showDetails.length,
          itemBuilder: (context, index) {
            final VehicleDetails vehicle = viewModel.showDetails[index];
            final String registration = vehicle.vehicle.registration ?? "-";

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

            // final List<Infraction> infractions = vehicle.infractions
            //     .map((i) => Infraction.fromJson(i))
            //     .toList();

            final List<Infraction> infractions = vehicle.infractions;

            final today = widget.selectedDate;
            final todayInfraction =
            infractions.any((i) => i.date == today);
            final openInfractions = infractions.length;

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
                        const Icon(Icons.directions_bus,
                            color: Colors.indigo),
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
                            spareStatus != "-"
                                ? spareStatus
                                : "No held-up",
                            style: TextStyle(
                              color: spareStatus != "-"
                                  ? Colors.red
                                  : Colors.black,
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
                            color: openInfractions > 0
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                      ],
                    ),

                    /// Show Infraction Icon Buttons
                    if (infractions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: infractions
                              .where((i) => i.pointPicture != null)
                              .map<Widget>((i) {
                            return IconButton(
                              icon: const Icon(Icons.image,
                                  color: Colors.blue),
                              onPressed: () {
                                showImageDialog(i.pointPicture!);
                              },
                              tooltip: "View Infraction Image",
                            );
                          }).toList(),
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
