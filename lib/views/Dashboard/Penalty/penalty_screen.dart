import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../Utils/app_text_styles.dart';
import '../../../view_models/Dashboard/Opeartions_ViewModel/Penalty/penalty_viewmodel.dart';
import 'PenaltyDetailScreen.dart';

class PenaltyScreen extends StatelessWidget {
  const PenaltyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color paletteColor = Colors.blue.shade50;
    return ChangeNotifierProvider(
      create: (_) => PenaltyViewModel()..fetchPenalties(),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Penalty", style: AppTextStyles.titleMedium(context, color: Colors.white)), // 👈 Use global style
          backgroundColor: const Color(0xFF00559D),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),

          ///working code
          //           actions: [
          //             Consumer<PenaltyViewModel>(
          //               builder: (context, viewModel, _) => GestureDetector(
          //                 onTap: () async {
          //                   final picked = await showDateRangePicker(
          //                     context: context,
          //                     firstDate: DateTime(2023),
          //                     lastDate: DateTime.now(),
          //                     initialDateRange: viewModel.selectedDateRange,
          //                   );
          //                   if (picked != null) {
          //                     viewModel.updateDateRange(picked);
          //                   }
          //                 },
          //                 child: Row(
          //                   children: [
          //                     Text(
          //                       "${DateFormat('dd MMM').format(viewModel.selectedDateRange.start)} - ${DateFormat('dd MMM').format(viewModel.selectedDateRange.end)}",
          //                       style: AppTextStyles.label(context, color: Colors.white),
          //                     ),
          //                     const SizedBox(width: 6),
          //                     Icon(Icons.date_range, color: Colors.white, size: SizeConfig.adaptiveIconSize(16)),
          //                     const SizedBox(width: 10),
          //                   ],
          //                 ),
          //               ),
          //             )
          //           ],

          actions: [
            Consumer<PenaltyViewModel>(
              builder: (context, viewModel, _) {
                return GestureDetector(
                  onTap: () => showModernDateRangePicker(context, viewModel),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(10), vertical: SizeConfig.adaptiveHeight(6)),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha((0.3 * 255).round()), // replaces withOpacity(0.3)
                      borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: Colors.white, size: SizeConfig.adaptiveIconSize(16)),
                        SizedBox(width: SizeConfig.adaptiveWidth(6)),
                        Text(
                          "${DateFormat('dd MMM').format(viewModel.selectedDateRange.start)} - ${DateFormat('dd MMM').format(viewModel.selectedDateRange.end)}",
                          style: TextStyle(color: Colors.white),
                        ),
                        Icon(Icons.arrow_drop_down, color: Colors.white),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],


        ),
        body: Consumer<PenaltyViewModel>(
          builder: (context, viewModel, _) {
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (viewModel.error.isNotEmpty) {
              return Center(child: Text(viewModel.error));
            }

            final filteredList = viewModel.penalties.where((item) {
              final search = viewModel.searchQuery.toLowerCase();
              // return item.vehicle.toLowerCase().contains(search);
              final matchesSearch = item.vehicle.toLowerCase().contains(search);
              final matchesStatus = viewModel.selectedStatusFilter == null
                  || (item.penaltyStatus?.toLowerCase() == viewModel.selectedStatusFilter!.toLowerCase());
              return matchesSearch && matchesStatus;
            }).toList();
            ///working code 30-01-2026
            // final project = viewModel.penalties.isNotEmpty ? viewModel.penalties.first.project : 0;


            return Column(
              children: [
                Padding(
                  padding: SizeConfig.adaptivePadding(12.0, symmetric: true),
                  child: Row(
                    children: [
                      /// Filter dropdown
                      Expanded(
                        flex: 2,
                        child: Card(
                          color: paletteColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: SizeConfig.adaptiveWidth(10),
                              vertical: SizeConfig.adaptiveHeight(8),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: viewModel.type,
                                isExpanded: true,
                                style: AppTextStyles.label(context, color: Colors.blueGrey.shade600),
                                iconEnabledColor: Colors.blueGrey.shade600,
                                dropdownColor: paletteColor,
                                borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
                                items: ['all', 'infraction', 'deduction','auto']
                                    .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e.capitalize(), style: AppTextStyles.label(context, color: Colors.blueGrey.shade600)),
                                ))
                                    .toList(),
                                onChanged: (val) => viewModel.updateType(val!),
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: SizeConfig.adaptiveWidth(12)),

                      /// Search bar
                      Expanded(
                        flex: 5,
                        child: Card(
                          color: paletteColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: SizeConfig.adaptiveWidth(12),
                              vertical: SizeConfig.adaptiveHeight(6),
                            ),
                            child: TextField(
                              style: AppTextStyles.label(context),
                              decoration: InputDecoration(
                                hintText: 'Search by vehicle...',
                                border: InputBorder.none,
                                hintStyle: AppTextStyles.hint(context),
                              ),
                              onChanged: (query) {
                                viewModel.updateSearchQuery(query);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Padding(
                //   padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12), vertical: 6),
                //   child: SingleChildScrollView(
                //     scrollDirection: Axis.horizontal,
                //     child: Row(
                //       children: [
                //         _buildStatusCard(context, 'All', null, viewModel),
                //
                //         if (project != 2) // show Penalty only for project != 2
                //           _buildStatusCard(context, 'Penalty', 'penalty', viewModel),
                //
                //         if (project != 1) // show Closed only for project != 1
                //           _buildStatusCard(context, 'Closed', 'closed', viewModel),
                //
                //         _buildStatusCard(context, 'Ignore', 'ignore', viewModel),
                //         _buildStatusCard(context, 'Open', 'open', viewModel),
                //       ],
                //     ),
                //   ),
                // ),
                ///working code for project 1,2,3 (30-1-2026)
                // Padding(
                //   padding: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(12), vertical: SizeConfig.adaptiveHeight(6)),
                //   child: SingleChildScrollView(
                //     scrollDirection: Axis.horizontal,
                //     child: Row(
                //       children: [
                //         _buildStatusCard(context, 'All', null, viewModel),
                //
                //         // Show 'Penalty' only if project is NOT 2 or 3
                //         if (viewModel.penalties.isNotEmpty &&
                //             viewModel.penalties.first.project != 2 &&
                //             viewModel.penalties.first.project != 3)
                //           _buildStatusCard(context, 'Penalty', 'penalty', viewModel),
                //
                //         // Show 'Closed' only if project is NOT 1
                //         if (viewModel.penalties.isNotEmpty &&
                //             viewModel.penalties.first.project != 1)
                //           _buildStatusCard(context, 'Closed', 'closed', viewModel),
                //
                //         _buildStatusCard(context, 'Ignore', 'ignore', viewModel),
                //         _buildStatusCard(context, 'Open', 'open', viewModel),
                //       ],
                //     ),
                //   ),
                // ),

                ///end 30-01-2026

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.adaptiveWidth(12),
                    vertical: SizeConfig.adaptiveHeight(6),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildStatusCard(context, 'All', null, viewModel),

                        if (viewModel.isProject1)
                          _buildStatusCard(context, 'Penalty', 'penalty', viewModel),

                        if (viewModel.isProject2Plus)
                          _buildStatusCard(context, 'Closed', 'closed', viewModel),

                        _buildStatusCard(context, 'Ignore', 'ignore', viewModel),
                        _buildStatusCard(context, 'Open', 'open', viewModel),
                      ],
                    ),
                  ),
                ),
                /// Penalty List
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => viewModel.fetchPenalties(),
                    child: filteredList.isEmpty
                        ? Center(
                      child: Text(
                        'No details found',
                        style: AppTextStyles.subtitle(context).copyWith(color: Colors.grey),
                      ),
                    )
                    :ListView.builder(
                      itemCount: filteredList.length + 1,
                      itemBuilder: (context, index) {
                        if (index == filteredList.length) {
                          return filteredList.length >= 10
                              ? Padding(
                            padding: EdgeInsets.symmetric(vertical: SizeConfig.adaptiveHeight(8)),
                            child: Center(
                              child: TextButton(
                                onPressed: () => viewModel.loadMore(),
                                child: const Text('See More'),
                              ),
                            ),
                          )
                              : const SizedBox.shrink();
                        }

                        final item = filteredList[index];
                        return Card(
                          margin: EdgeInsets.symmetric(
                              horizontal: SizeConfig.adaptiveWidth(10),
                              vertical: SizeConfig.adaptiveHeight(6)),
                          elevation: 3,
                          child: Padding(
                            padding: SizeConfig.adaptivePadding(12, symmetric: true),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.blue.shade100,
                                      child: Text('${index + 1}'),
                                    ),
                                    SizedBox(width: SizeConfig.adaptiveWidth(10)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          /// VEHICLE + ID
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.vehicle,
                                                  style: AppTextStyles.subtitle(context),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                'ID: ${item.id}',
                                                style: AppTextStyles.label(context),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: SizeConfig.adaptiveHeight(6)),

                                          /// DEPOT + TYPE
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              RichText(
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: 'Depot: ',
                                                      style: AppTextStyles.label(context),
                                                    ),
                                                    TextSpan(
                                                      text: item.depot,
                                                      style: AppTextStyles.value(context),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              RichText(
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: 'Type: ',
                                                      style: AppTextStyles.label(context),
                                                    ),
                                                    TextSpan(
                                                      text: item.type.capitalize(),
                                                      style: AppTextStyles.value(context),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: SizeConfig.adaptiveHeight(6)),

                                          /// INCIDENT
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              RichText(
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: 'Project: ',
                                                      style: AppTextStyles.label(context),
                                                    ),
                                                    TextSpan(
                                                      text: item.project.toString(),
                                                      style: AppTextStyles.value(context),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              RichText(
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: 'Date: ',
                                                      style: AppTextStyles.label(context),
                                                    ),
                                                    TextSpan(
                                                      text: item.date,
                                                      style: AppTextStyles.value(context),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: SizeConfig.adaptiveHeight(10)),

                                          /// INCIDENT
                                          RichText(
                                            text: TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: 'Incident: ',
                                                  style: AppTextStyles.label(context),
                                                ),
                                                TextSpan(
                                                  text: item.incidentName,
                                                  style: AppTextStyles.value(context),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: SizeConfig.adaptiveHeight(10)),

                                          /// CHIP + See More

                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Chip(
                                                label: Text(
                                                  item.penaltyStatus ?? 'Unknown',
                                                  style: AppTextStyles.chipText(context),
                                                ),
                                                backgroundColor: _getChipColor(item.penaltyStatus),
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: SizeConfig.adaptiveWidth(10),
                                                  vertical: SizeConfig.adaptiveHeight(2),
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16)),
                                                ),
                                              ),
                                              TextButton(
                                                // onPressed: () {
                                                //   Navigator.push(
                                                //     context,
                                                //     MaterialPageRoute(
                                                //       builder: (_) => PenaltyDetailScreen(penalty: item),
                                                //     ),
                                                //   );
                                                // },
                                                onPressed: () async {
                                                  final result = await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => PenaltyDetailScreen(penalty: item),
                                                    ),
                                                  );

                                                    // if (result == true && context.mounted) {
                                                    //   Provider.of<PenaltyViewModel>(context, listen: false).fetchPenalties();
                                                    // }
                                                  if (result == true && context.mounted) {
                                                    await Provider.of<PenaltyViewModel>(
                                                      context,
                                                      listen: false,
                                                    ).fetchPenalties();
                                                  }
                                                },

                                                child: const Text('See More'),
                                              ),
                                            ],
                                          ),


                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
      ),
    );
  }

  // Widget _buildStatusCard(BuildContext context, String label, String? statusKey, PenaltyViewModel viewModel) {
  //   int count = 0;
  //   switch (statusKey) {
  //     case 'penalty':
  //       count = viewModel.totalPenalty;
  //       break;
  //     case 'closed':
  //       count = viewModel.totalClosed;
  //       break;
  //     case 'ignore':
  //       count = viewModel.totalIgnore;
  //       break;
  //     case 'open':
  //       count = viewModel.totalOpen;
  //       break;
  //     default:
  //       count = viewModel.penalties.length;
  //   }
  //
  //   final isSelected = viewModel.selectedStatusFilter == statusKey;
  //
  //   return GestureDetector(
  //     onTap: () {
  //       viewModel.updateStatusFilter(statusKey);
  //     },
  //     child: Card(
  //       color: isSelected ? Colors.blue.shade100 : Colors.white,
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
  //         side: BorderSide(color: Colors.blue.shade200),
  //       ),
  //       margin: EdgeInsets.only(right: SizeConfig.adaptiveWidth(8)),
  //       child: Padding(
  //         padding: EdgeInsets.symmetric(
  //           horizontal: SizeConfig.adaptiveWidth(16),
  //           vertical: SizeConfig.adaptiveHeight(10),
  //         ),
  //         child: Column(
  //           children: [
  //             Text(label, style: AppTextStyles.label(context, color: Colors.blueGrey.shade700)),
  //             const SizedBox(height: 4),
  //             Text('$count', style: AppTextStyles.subtitle(context)),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildStatusCard(
      BuildContext context, String label, String? statusKey, PenaltyViewModel viewModel) {

    // Determine count based on status
    int count = 0;
    switch (statusKey) {
      case 'penalty':
        count = viewModel.totalPenalty;
        break;
      case 'closed':
        count = viewModel.totalClosed;
        break;
      case 'ignore':
        count = viewModel.totalIgnore;
        break;
      case 'open':
        count = viewModel.totalOpen;
        break;
      default:
        count = viewModel.penalties.length;
    }

    final isSelected = viewModel.selectedStatusFilter == statusKey;

    // Soft palette colors
    final cardColor = isSelected ? Colors.blue.shade50 : Colors.grey.shade100;
    final borderColor = isSelected ? Colors.blue.shade300 : Colors.grey.shade300;
    final labelColor = isSelected ? Colors.blue.shade700 : Colors.blueGrey.shade700;

    return GestureDetector(
      onTap: () => viewModel.updateStatusFilter(statusKey),
      child: Card(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(14)),
          side: BorderSide(color: borderColor, width: SizeConfig.adaptiveWidth(1)),
        ),
        margin: EdgeInsets.only(right: SizeConfig.adaptiveWidth(10)),
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.adaptiveWidth(16),
            vertical: SizeConfig.adaptiveHeight(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.label(context, color: labelColor)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: SizeConfig.adaptiveHeight(6)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.adaptiveWidth(12),
                  vertical: SizeConfig.adaptiveHeight(6),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(12)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '$count',
                  style: AppTextStyles.subtitle(context)
                      .copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getChipColor(String? status) {
    final normalized = (status ?? 'open').toLowerCase();

    if (normalized == 'ignore') {
      return Colors.red.shade400;
    } else if (normalized == 'closed' || normalized == 'penalty') {
      return Colors.green.shade400;
    } else {
      return Colors.amber.shade400; // Treat null or 'pending' as pending
    }
  }

}



Future<void> showModernDateRangePicker(
    BuildContext context, PenaltyViewModel viewModel) async {
  final DateTimeRange? picked = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2023),
    lastDate: DateTime.now(),
    initialDateRange: viewModel.selectedDateRange,
    saveText: "Apply",
    helpText: "Select Date Range",
    builder: (context, child) {
      return Theme(
        data: ThemeData.light(useMaterial3: true).copyWith(
          colorScheme: ColorScheme.light(
            primary: Colors.blue.shade700,        // header
            onPrimary: Colors.white,              // header text
            onSurface: Colors.blueGrey.shade900, // day text
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue.shade700,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          dialogBackgroundColor: Colors.white,
        ),
        child: Builder(
          builder: (context) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: SizeConfig.adaptiveRadius(20),
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: child,
          ),
        ),
      );
    },
  );

  if (picked != null) {
    viewModel.updateDateRange(picked);
  }
}



///working code
// Future<void> showModernAnimatedDateRangePicker(
//     BuildContext context, PenaltyViewModel viewModel) async {
//   DateTime? tempStart = viewModel.selectedDateRange.start;
//   DateTime? tempEnd = viewModel.selectedDateRange.end;
//
//   final DateTimeRange? picked = await showDialog<DateTimeRange>(
//     context: context,
//     builder: (context) {
//       return Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         child: StatefulBuilder(
//           builder: (context, setState) {
//             return Container(
//               padding: EdgeInsets.all(16),
//               constraints: BoxConstraints(
//                 maxHeight: MediaQuery.of(context).size.height * 0.6,
//                 maxWidth: MediaQuery.of(context).size.width * 0.9,
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     "Select Date Range",
//                     style: TextStyle(
//                       fontSize: SizeConfig.adaptiveFontSize(20),
//                       fontWeight: FontWeight.bold,
//                       color: Colors.blue.shade700,
//                     ),
//                   ),
//                   SizedBox(height: SizeConfig.adaptiveHeight(16)),
//
//                   /// Modern TableCalendar
//                   Expanded(
//                     child: TableCalendar(
//                       firstDay: DateTime(2023),
//                       lastDay: DateTime.now(),
//                       focusedDay: tempStart ?? DateTime.now(),
//                       selectedDayPredicate: (day) {
//                         if (tempStart != null && tempEnd != null) {
//                           return !day.isBefore(tempStart!) && !day.isAfter(tempEnd!);
//                         } else if (tempStart != null) {
//                           return day.isAtSameMomentAs(tempStart!);
//                         }
//                         return false;
//                       },
//                       onDaySelected: (selectedDay, focusedDay) {
//                         setState(() {
//                           // Start a new range if nothing selected or range complete
//                           if (tempStart == null || (tempStart != null && tempEnd != null)) {
//                             tempStart = selectedDay;
//                             tempEnd = null;
//                           } else {
//                             if (selectedDay.isBefore(tempStart!)) {
//                               tempEnd = tempStart;
//                               tempStart = selectedDay;
//                             } else {
//                               tempEnd = selectedDay;
//                             }
//                           }
//                         });
//                       },
//                       calendarStyle: CalendarStyle(
//                         rangeHighlightColor: Colors.blue.shade100,
//                         rangeStartDecoration: BoxDecoration(
//                           color: Colors.blue.shade400,
//                           shape: BoxShape.circle,
//                         ),
//                         rangeEndDecoration: BoxDecoration(
//                           color: Colors.blue.shade400,
//                           shape: BoxShape.circle,
//                         ),
//                         todayDecoration: BoxDecoration(
//                           color: Colors.blue.shade200,
//                           shape: BoxShape.circle,
//                         ),
//                         selectedDecoration: BoxDecoration(
//                           color: Colors.blue.shade400,
//                           shape: BoxShape.circle,
//                         ),
//                         outsideDaysVisible: false, // hide extra days
//                       ),
//                       headerStyle: HeaderStyle(
//                         formatButtonVisible: false,
//                         titleCentered: true,
//                         leftChevronIcon: Icon(Icons.chevron_left, color: Colors.blue.shade700),
//                         rightChevronIcon: Icon(Icons.chevron_right, color: Colors.blue.shade700),
//                         titleTextStyle: TextStyle(
//                           color: Colors.blue.shade700,
//                           fontSize: SizeConfig.adaptiveFontSize(18),
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       availableCalendarFormats: const {CalendarFormat.month: 'Month'},
//                       calendarFormat: CalendarFormat.month,
//                     ),
//                   ),
//
//                   SizedBox(height: SizeConfig.adaptiveHeight(16)),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       TextButton(
//                         child: Text("Cancel", style: TextStyle(color: Colors.red.shade400)),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                       SizedBox(width: SizeConfig.adaptiveWidth(8)),
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue.shade700, // button background
//                           foregroundColor: Colors.white,         // text color
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: Text("Apply"),
//                         onPressed: () {
//                           if (tempStart != null && tempEnd != null) {
//                             Navigator.pop(context, DateTimeRange(start: tempStart!, end: tempEnd!));
//                           } else {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(content: Text("Please select a start and end date")),
//                             );
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );
//     },
//   );
//
//   if (picked != null) {
//     viewModel.updateDateRange(picked);
//   }
// }


extension StringExt on String {
  String capitalize() => isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : '';
}
