import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../models/Dashboard/Operations_Model/Penalty/penalty_model.dart';
import '../../../../utils/size_config.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../services/globalImageEditorplus.dart';
import '../../../view_models/Dashboard/Opeartions_ViewModel/Penalty/penalty_viewmodel.dart';

class PenaltyDetailScreen extends StatelessWidget {
  final PenaltyPoint penalty;

  const PenaltyDetailScreen({super.key, required this.penalty});

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00559D),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Penalty Details',
              style: AppTextStyles.titleMedium(context, color: Colors.white),
            ),
            Flexible(
              child: Text(
                penalty.depot,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(16)),
        child: ListView(
          children: [
            _buildGroupedDetailCard(context, 'ID', penalty.id.toString(), 'Vehicle', penalty.vehicle),
            _buildGroupedDetailCard(context, 'Date', penalty.date, 'Closing Date/Time', penalty.closingDatetime.isNotEmpty ? penalty.closingDatetime : 'Not Available'),
            _buildSingleDetailCard(context, 'Incident', penalty.incidentName),
            _buildGroupedDetailCard(context, 'Type', penalty.type, 'Remark', penalty.Remark.isNotEmpty ? penalty.Remark : 'Not Available'),
            _buildGroupedDetailCard(context, 'Point Remark', penalty.pointsRemark.isNotEmpty ? penalty.pointsRemark : 'Not Available', 'Closing remark', penalty.closingRemark.isNotEmpty ? penalty.closingRemark : 'Not Available'),
            _buildGroupedDetailCard(context, 'Resolve in days', penalty.resolvedDays.isNotEmpty ? penalty.resolvedDays : 'Not Available', 'Penalty Status', penalty.penaltyStatus),

            SizedBox(height: SizeConfig.adaptiveHeight(16.0)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildEvidenceCard(context, "Evidence", penalty.pointPicture),
                _buildEvidenceCard(context, "Closing Evidence", penalty.closingDoc),
              ],
            ),
          ],
        ),
      ),
      // bottomNavigationBar: Padding(
      //   padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12.0)),
      //   child: SizedBox(
      //     width: double.infinity,
      //     height: SizeConfig.adaptiveHeight(48),
      //     child: ElevatedButton(
      //       style: ElevatedButton.styleFrom(
      //         backgroundColor: const Color(0xFF00559D),
      //         shape: RoundedRectangleBorder(
      //           borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8)),
      //         ),
      //       ),
      //       onPressed: () => _showActionSheet(context),
      //       child: Text(
      //         "Close Penalty",
      //         style: TextStyle(
      //           color: Colors.white,
      //           fontSize: SizeConfig.adaptiveWidth(16),
      //         ),
      //       ),
      //     ),
      //   ),
      // ),
      bottomNavigationBar: penalty.penaltyStatus.toLowerCase() == 'open'
          ? Padding(
        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12.0)),
        child: SizedBox(
          width: double.infinity,
          height: SizeConfig.adaptiveHeight(48),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00559D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SizeConfig.adaptiveWidth(8)),
              ),
            ),
            onPressed: () => _showActionSheet(context),
            child: Text(
              "Close Penalty",
              style: TextStyle(
                color: Colors.white,
                fontSize: SizeConfig.adaptiveWidth(16),
              ),
            ),
          ),
        ),
      )
          : null,
    );
  }

  Widget _buildSingleDetailCard(BuildContext context, String label, String value) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: SizeConfig.adaptiveHeight(12.0),
          horizontal: SizeConfig.adaptiveWidth(16.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.label(context)),
            SizedBox(height: SizeConfig.adaptiveHeight(4.0)),
            Text(value, style: AppTextStyles.value(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupedDetailCard(BuildContext context, String label1, String value1, String label2, String value2) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(6.0)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12.0)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: SizeConfig.adaptiveHeight(12.0),
          horizontal: SizeConfig.adaptiveWidth(16.0),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildDetailColumn(context, label1, value1)),
              if (label2.isNotEmpty && value2.isNotEmpty)
                SizedBox(width: SizeConfig.adaptiveWidth(16)),
              if (label2.isNotEmpty && value2.isNotEmpty)
                Expanded(child: _buildDetailColumn(context, label2, value2)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailColumn(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label(context)),
        SizedBox(height: SizeConfig.adaptiveHeight(4.0)),
        Text(value, style: AppTextStyles.value(context)),
      ],
    );
  }

  Widget _buildEvidenceCard(BuildContext context, String role, String? imageUrl) {
    final defaultAsset = 'assets/images/missing_evidence.png';

    return GestureDetector(
      onTap: () {
        if (imageUrl != null && imageUrl.isNotEmpty) {
          _showFullImageDialog(context, imageUrl, role);
        }
      },
      child: Column(
        children: [
          Container(
            width: SizeConfig.adaptiveWidth(90),
            height: SizeConfig.adaptiveHeight(90),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade400, width: 2),
            ),
            child: ClipOval(
              child: (imageUrl != null && imageUrl.isNotEmpty)
                  ? CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                errorWidget: (context, url, error) => _buildImageNotAvailable(defaultAsset),
              )
                  : _buildImageNotAvailable(defaultAsset),
            ),
          ),
          const SizedBox(height: 6),
          Text(role, style: AppTextStyles.label(context, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildImageNotAvailable(String assetPath) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(assetPath, fit: BoxFit.cover),
        Container(
          color: Colors.black.withOpacity(0.4),
          alignment: Alignment.center,
          child: const Text(
            'Evidence\nNot Available',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  void _showFullImageDialog(BuildContext context, String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 80, color: Colors.white70),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SizeConfig.adaptiveWidth(16)),
        ),
      ),
      builder: (context) {
        return Builder(
          builder: (scaffoldContext) {
            return Padding(
              padding: EdgeInsets.all(SizeConfig.adaptiveWidth(20)),
              child: Wrap(
                runSpacing: SizeConfig.adaptiveHeight(16),
                children: [
                  if (penalty.project == 1) ...[
                    /// ADD PENALTY
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final viewModel = Provider.of<PenaltyViewModel>(scaffoldContext, listen: false);

                          await viewModel.submitPenalty(
                            id: penalty.id,
                            project: 1,
                            action: 'Penalty',
                            onSuccess: () {
                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                SnackBar(content: Text('✅ Penalty submitted successfully')),
                              );
                              Navigator.pop(scaffoldContext); // Pop current
                              Navigator.pop(scaffoldContext); // Pop current
                              Navigator.pop(scaffoldContext, true);
                            },
                            onError: (error) {
                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                SnackBar(content: Text('❌ Failed: $error')),
                              );
                            },
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.deepOrangeAccent,
                          padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
                        ),
                        child: Text(
                          "Add Penalty",
                          style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
                        ),
                      ),
                    ),

                    /// IGNORE
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () async {
                          final viewModel = Provider.of<PenaltyViewModel>(scaffoldContext, listen: false);

                          await viewModel.submitPenalty(
                            id: penalty.id,
                            project: 1,
                            action: 'Ignore',
                            onSuccess: () {
                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                SnackBar(content: Text('🚫 Infraction ignored')),
                              );

                              Navigator.pop(scaffoldContext); // Pop current
                              Navigator.pop(scaffoldContext); // Pop current
                              Navigator.pop(scaffoldContext, true); // Pop to previous and return `true`

                              // Navigator.pop(scaffoldContext, true);
                            },
                            onError: (error) {
                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                SnackBar(content: Text('❌ Failed to ignore: $error')),
                              );
                            },
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
                          side: BorderSide(color: Colors.grey.shade400),
                        ),
                        child: Text(
                          "Ignore",
                          style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
                        ),
                      ),
                    ),
                  ] else if (penalty.project == 2 || penalty.project == 3) ...[
                    /// CLOSE
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          _showClosePenaltySheet(scaffoldContext);
                        },
                        icon: Icon(Icons.check_circle_outline, size: SizeConfig.adaptiveWidth(20)),
                        label: Text(
                          "Close",
                          style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
                        ),
                      ),
                    ),

                    /// IGNORE
                    // SizedBox(
                    //   width: double.infinity,
                    //   child: OutlinedButton.icon(
                    //     onPressed: () async {
                    //       final viewModel = Provider.of<PenaltyViewModel>(scaffoldContext, listen: false);
                    //
                    //       await viewModel.submitPenalty(
                    //         id: penalty.id,
                    //         project: 2,
                    //         action: 'Ignore',
                    //         onSuccess: () {
                    //           ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                    //             SnackBar(content: Text("🚫 Infraction ignored")),
                    //           );
                    //           Navigator.pop(scaffoldContext);
                    //         },
                    //         onError: (err) {
                    //           ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                    //             SnackBar(content: Text("❌ Error: $err")),
                    //           );
                    //         },
                    //       );
                    //     },
                    //     icon: Icon(Icons.close, size: SizeConfig.adaptiveWidth(20)),
                    //     label: Text(
                    //       "Ignore",
                    //       style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16)),
                    //     ),
                    //     style: OutlinedButton.styleFrom(
                    //       foregroundColor: Colors.grey.shade700,
                    //       padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
                    //       side: BorderSide(color: Colors.grey.shade400),
                    //     ),
                    //   ),
                    // ),
                  ]
                ],
              ),
            );
          },
        );
      },
    );
  }



  void _showClosePenaltySheet(BuildContext scaffoldContext) {
    TextEditingController remarkController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    File? closingDoc;

    showModalBottomSheet(
      context: scaffoldContext,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SizeConfig.adaptiveRadius(20))),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: SizeConfig.adaptiveWidth(20),
            right: SizeConfig.adaptiveWidth(20),
            top: SizeConfig.adaptiveHeight(20),
            bottom: MediaQuery.of(context).viewInsets.bottom + SizeConfig.adaptiveHeight(20),
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "📌 Close Infraction",
                      style: TextStyle(
                        fontSize: SizeConfig.adaptiveFontSize(20),
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: SizeConfig.adaptiveHeight(16)),

                    /// REMARK FIELD INSIDE CARD
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(SizeConfig.adaptiveWidth(12)),
                        child: TextField(
                          controller: remarkController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter closing remark...",
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: SizeConfig.adaptiveHeight(20)),

                    /// DATE PICKER
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: SizeConfig.adaptiveIconSize(20), color: Colors.grey),
                        SizedBox(width: SizeConfig.adaptiveWidth(12)),
                        Text("Closing Date:", style: TextStyle(fontWeight: FontWeight.w500)),
                        SizedBox(width: SizeConfig.adaptiveWidth(12)),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2023),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setModalState(() => selectedDate = picked);
                            }
                          },
                          child: Text(
                            "${selectedDate.toLocal()}".split(' ')[0],
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: SizeConfig.adaptiveHeight(20)),

                    /// IMAGE BUTTONS
                    Text("Closing Image", style: TextStyle(fontWeight: FontWeight.w600)),
                    SizedBox(height: SizeConfig.adaptiveHeight(12)),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () async {
                              final result = await GlobalImageEditorPlus.pickAndEditImageAsync(context, fromCamera: true);
                              if (result != null && result['path'] != null) {
                                setModalState(() {
                                  closingDoc = File(result['path']);
                                });
                              }
                            },
                            icon: Icon(Icons.camera_alt_outlined),
                            label: Text("Camera"),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(14)),
                            ),
                          ),
                        ),
                        SizedBox(width: SizeConfig.adaptiveWidth(12)),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () async {
                              final result = await GlobalImageEditorPlus.pickAndEditImageAsync(context, fromCamera: false);
                              if (result != null && result['path'] != null) {
                                setModalState(() {
                                  closingDoc = File(result['path']);
                                });
                              }
                            },
                            icon: Icon(Icons.photo_library_outlined),
                            label: Text("Gallery"),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.indigo.shade500,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(14)),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (closingDoc != null) ...[
                      SizedBox(height: SizeConfig.adaptiveHeight(8)),
                      Text("✅ Image selected", style: TextStyle(color: Colors.green)),
                    ],

                    SizedBox(height: SizeConfig.adaptiveHeight(28)),

                    /// SUBMIT + CANCEL BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              final viewModel = Provider.of<PenaltyViewModel>(scaffoldContext, listen: false);

                              await viewModel.submitPenalty(
                                id: penalty.id,
                                project: 2,
                                action: 'Closed',
                                closingRemark: remarkController.text,
                                closingDate: selectedDate.toIso8601String().split("T").first,
                                closingDoc: closingDoc,
                                onSuccess: () {
                                  ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                    SnackBar(content: Text("✅ Infraction closed Successfully")),
                                  );
                                  Navigator.pop(scaffoldContext); // Pop current
                                  Navigator.pop(scaffoldContext); // Pop current
                                  Navigator.pop(scaffoldContext, true); // Pop to previous and return `true`

                                },
                                onError: (err) {
                                  ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                    SnackBar(content: Text("❌ Error: $err")),
                                  );
                                },
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
                            ),
                            child: Text("Close"),
                          ),
                        ),
                        SizedBox(width: SizeConfig.adaptiveWidth(12)),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey.shade700,
                              padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(16)),
                              side: BorderSide(color: Colors.grey.shade400),
                            ),
                            child: Text("Cancel"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }


}



