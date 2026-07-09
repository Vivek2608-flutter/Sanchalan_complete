import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:printing/printing.dart';

import '../../../../../models/Dashboard/Operations_Model/Reports/ScheduleMemo/scheduleMemo_model.dart';


class ScheduleMemoPdfGenerator {
  static Future<void> saveAndOpenPdf({required Duty duty, required String selectedDate}) async {
    final pdf = await generateMemo(duty: duty, selectedDate: selectedDate);
//    final formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(selectedDate));

    final output = await getTemporaryDirectory();
    final filePath = '${output.path}/schedule_memo_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);

    await file.writeAsBytes(await pdf.save());
    await OpenFile.open(filePath);
  }

  // static Future<pw.Document> generateMemo({required Duty duty, required String selectedDate}) async {
  //   final pdf = pw.Document();
  //   final font = await PdfGoogleFonts.nunitoRegular();
  //   final boldFont = await PdfGoogleFonts.nunitoBold();
  //
  //   final trips = duty.trips ?? [];
  //   //final date = DateFormat('dd-MM-yyyy').format(DateTime.now());
  //   final dateTimePrinted = DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());
  //
  //   final filteredTrips = trips.where((t) => t.tripName?.toLowerCase() != 'rest').toList();
  //
  //   final image = pw.MemoryImage(
  //     (await rootBundle.load('assets/images/dtc.png')).buffer.asUint8List(),
  //   );
  //
  //   pdf.addPage(
  //     pw.MultiPage(
  //       // Use PdfPageFormat.a4.landscape and manually set margins
  //       pageFormat: PdfPageFormat.a4.landscape,
  //       footer: (context) {
  //         return pw.Container(
  //           margin: const pw.EdgeInsets.only(top: 10),
  //           child: pw.Row(
  //             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
  //             children: [
  //               pw.Text('Printed on: $dateTimePrinted', style: pw.TextStyle(font: font, fontSize: 8)),
  //               pw.Text(
  //                 'https://dtc.qtloads.com',
  //                 style: pw.TextStyle(
  //                   font: font,
  //                   fontSize: 8,
  //                   color: PdfColors.blue,
  //                 ),
  //               ),
  //               pw.Text('Page ${context.pageNumber} of ${context.pagesCount}', style: pw.TextStyle(font: font, fontSize: 8)),
  //             ],
  //           ),
  //         );
  //       },
  //       build: (context) => [
  //
  //         pw.Row(
  //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
  //           crossAxisAlignment: pw.CrossAxisAlignment.center,
  //           children: [
  //             // Left: Image
  //             pw.Image(image, width: 80, height: 40),
  //
  //             // Center: Depot Name + Memo vertically
  //             pw.Column(
  //               mainAxisSize: pw.MainAxisSize.min,
  //               children: [
  //                 pw.Text('${duty.depotName}', style: pw.TextStyle(font: boldFont, fontSize: 12)),
  //                 pw.Text(
  //                   'Memo',
  //                   style: pw.TextStyle(
  //                     font: boldFont,
  //                     fontSize: 14,
  //                     decoration: pw.TextDecoration.underline,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //
  //             // Right: Date
  //             pw.Text('Date: $selectedDate', style: pw.TextStyle(font: font, fontSize: 10)),
  //           ],
  //         ),
  //         pw.SizedBox(height: 16),
  //
  //
  //         // Table with fixed column widths (no wrapping)
  //         pw.TableHelper.fromTextArray(
  //           headers: [
  //             'Duty Id', 'Bus', 'Conductor', 'Driver', 'Sc Km', 'Sc Trips', 'Shift',
  //             'Depot', 'Rpt Time', 'OS Time', 'In Time','Duration',
  //
  //           ],
  //           data: [
  //             [
  //               duty.dutyName,
  //               duty.bus.busNo,
  //               '${duty.conductor.name} (${duty.conductor.tokenNo})',
  //               '${duty.driver.name} (${duty.driver.code})',
  //               '${duty.ScheduleKM}',
  //               '${duty.totalTrips}',
  //               duty.shift,
  //               duty.depot,
  //               _formatTime(duty.reportTime),
  //               _formatTime(duty.scheduledDeparture),
  //               _formatTime(duty.scheduledArrival),
  //               duty.Totalduration,
  //             ]
  //           ],
  //           border: pw.TableBorder.all(width: 0.5),
  //           headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
  //           cellStyle: pw.TextStyle(fontSize: 8),
  //           cellPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 2),
  //           cellAlignment: pw.Alignment.centerLeft,
  //           headerAlignment: pw.Alignment.center,
  //           columnWidths: {
  //             0: pw.FixedColumnWidth(60), // Duty Id
  //             1: pw.FixedColumnWidth(60), // Bus
  //             2: pw.FixedColumnWidth(80), // Conductor
  //             3: pw.FixedColumnWidth(80), // Driver
  //             4: pw.FixedColumnWidth(60), // Sc Km
  //             5: pw.FixedColumnWidth(60), // Sc Trips
  //             6: pw.FixedColumnWidth(60), // Shift
  //             7: pw.FixedColumnWidth(60), // Depot
  //             8: pw.FixedColumnWidth(60), // Rpt Time
  //             9: pw.FixedColumnWidth(60), // OS Time
  //             10: pw.FixedColumnWidth(60), // In Time
  //             11: pw.FixedColumnWidth(60), // Duration
  //
  //           },
  //         ),
  //
  //         pw.SizedBox(height: 10),
  //
  //         // Second Table with filtered trips
  //         pw.TableHelper.fromTextArray(
  //           // headers: [
  //           //   'S.No', 'Trip', 'Sch Dep.', 'Act Dep.', 'Diff. Dep.', 'Sch Arr.',
  //           //   'Act Arr.', 'Diff. Arr.', 'Missed stops',  'Halt', 'Stops / Route Type / Route Code',
  //           //   'GPS Km.', 'Sch. KMs', 'Missed Km.', 'Approved KMs'
  //           // ],
  //
  //           headers: [
  //             'Trip No', 'Trip Name', 'Sch Dep.', '', 'Sch Arr.','',
  //              'Halt', 'Sch. KMs /Stops / Route Type / Route Code',
  //              'Approved KMs / Remark'
  //           ],
  //           data: List.generate(filteredTrips.length, (i) {
  //             final t = filteredTrips[i];
  //             return [
  //               '${i + 1} ',
  //               t.tripName ?? '-',
  //               t.departure ?? '-',
  //               '',
  //               t.arrival ?? '-',
  //               '',
  //               t.halt ?? '-',
  //               '${t.scheduledKm ?? '-'} / ${t.totalStoppages} / ${t.routeType} / ${t.routeCode}',
  //               '${t.approvedKm ?? '-'} / ${t.tripRemark?.isNotEmpty == true ? t.tripRemark : 'Not Available'}',
  //             ];
  //           }),
  //           border: pw.TableBorder.all(width: 0.5),
  //           headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
  //           cellStyle: pw.TextStyle(fontSize: 8),
  //           cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
  //           cellAlignment: pw.Alignment.centerLeft,
  //           headerAlignment: pw.Alignment.center,
  //           columnWidths: {
  //             0: pw.FixedColumnWidth(1), // Trip No
  //             1: pw.FixedColumnWidth(3), // Trip Name
  //             2: pw.FixedColumnWidth(1.5), // Sch Dep.
  //             3: pw.FixedColumnWidth(1.5), // Sch Dep.
  //             4: pw.FixedColumnWidth(1.5), // Sch Arr.
  //             5: pw.FixedColumnWidth(1.5), // Sch Arr.
  //             6: pw.FixedColumnWidth(1.5), // Halt
  //             7: pw.FixedColumnWidth(3), // Stops/Route
  //             8: pw.FixedColumnWidth(1.5), // Approved KMs
  //
  //           },
  //         ),
  //
  //       //   pw.SizedBox(height: 10),
  //       //   pw.Text('Out Shedding Odometer:  ',
  //       //       style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#FF0000'))),
  //       //
  //       //
  //       //   pw.SizedBox(height: 5),
  //       //   pw.Text('In Shedding Odometer:  ',
  //       //       style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#FFA500'))),
  //       //
  //       //   // pw.SizedBox(height: 10),
  //       //   // pw.Text('Energy Charged: ${duty.batteryPerSoc} ',
  //       //   //     style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#28a745'))),
  //       //   //
  //       //   // pw.SizedBox(height: 10),
  //       //   // pw.Text('SOC Difference Across Charge (%): ${duty.ChargingSocConsumed} ',
  //       //   //     style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#fd7e14'))),
  //       // if (duty.bus.type?.toLowerCase() == 'electric') ...[
  //       //   pw.SizedBox(height: 5),
  //       //   pw.Text('Out Shedding SOC%: ',
  //       //       style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#8aa9bd'))),
  //       //
  //       //   pw.SizedBox(height: 5),
  //       //   pw.Text('In Shedding SOC%: ',
  //       //       style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#8aa9bd'))),
  //       //
  //       //   pw.SizedBox(height: 5),
  //       //   pw.Text('Out Shedding Temp: ',
  //       //       style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#8aa9bd'))),
  //       //
  //       //
  //       //   pw.SizedBox(height: 5),
  //       //   pw.Text('In Shedding Temp: ',
  //       //       style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#8aa9bd'))),
  //       // ],
  //
  //         pw.SizedBox(height: 10),
  //
  //         pw.Column(
  //           children: [
  //             // ROW 1
  //             pw.Row(
  //               children: [
  //                 pw.Expanded(
  //                   child: pw.Text(
  //                     'Out Shedding Odometer:',
  //                     style: pw.TextStyle(
  //                       font: boldFont,
  //                       color: PdfColor.fromHex('#FF0000'),
  //                     ),
  //                   ),
  //                 ),
  //                 pw.SizedBox(width: 40),
  //                 pw.Expanded(
  //                   child: pw.Text(
  //                     'In Shedding Odometer:',
  //                     style: pw.TextStyle(
  //                       font: boldFont,
  //                       color: PdfColor.fromHex('#FFA500'),
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //
  //             pw.SizedBox(height: 6),
  //
  //             // ROW 2 (EV only)
  //             if (duty.bus.type?.toLowerCase() == 'electric') ...[
  //               pw.Row(
  //                 children: [
  //                   pw.Expanded(
  //                     child: pw.Text(
  //                       'Out Shedding SOC%:',
  //                       style: pw.TextStyle(
  //                         font: boldFont,
  //                         color: PdfColor.fromHex('#8aa9bd'),
  //                       ),
  //                     ),
  //                   ),
  //                   pw.SizedBox(width: 40),
  //                   pw.Expanded(
  //                     child: pw.Text(
  //                       'In Shedding SOC%:',
  //                       style: pw.TextStyle(
  //                         font: boldFont,
  //                         color: PdfColor.fromHex('#8aa9bd'),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //
  //               pw.SizedBox(height: 6),
  //
  //               // ROW 3 (EV only)
  //               pw.Row(
  //                 children: [
  //                   pw.Expanded(
  //                     child: pw.Text(
  //                       'Out Shedding Temp:',
  //                       style: pw.TextStyle(
  //                         font: boldFont,
  //                         color: PdfColor.fromHex('#8aa9bd'),
  //                       ),
  //                     ),
  //                   ),
  //                   pw.SizedBox(width: 40),
  //                   pw.Expanded(
  //                     child: pw.Text(
  //                       'In Shedding Temp:',
  //                       style: pw.TextStyle(
  //                         font: boldFont,
  //                         color: PdfColor.fromHex('#8aa9bd'),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ],
  //         ),
  //
  //         pw.SizedBox(height: 10),
  //         pw.Row(
  //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
  //           children: [
  //             pw.Text('Remarks:', style: pw.TextStyle(font: font)),
  //             pw.Text('Signature', style: pw.TextStyle(font: font))
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  //
  //   return pdf;
  // }

  static Future<pw.Document> generateMemo({
    required Duty duty,
    required String selectedDate,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    final image = pw.MemoryImage(
      (await rootBundle.load('assets/images/dtc.png'))
          .buffer
          .asUint8List(),
    );

    final dateTimePrinted =
    DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());

    final trips = duty.trips ?? [];
    final filteredTrips =
    trips.where((t) => t.tripName?.toLowerCase() != 'rest').toList();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              /// ================= HEADER =================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(image, width: 70, height: 35),
                  pw.Column(
                    children: [
                      pw.Text(
                        duty.depotName,
                        style: pw.TextStyle(font: boldFont, fontSize: 12),
                      ),
                      pw.Text(
                        'Memo',
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 14,
                          decoration: pw.TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  pw.Text(
                    'Date: $selectedDate',
                    style: pw.TextStyle(font: font, fontSize: 10),
                  ),
                ],
              ),

              pw.SizedBox(height: 12),

              /// ================= DUTY TABLE =================
              pw.TableHelper.fromTextArray(
                headers: [
                  'Duty Id',
                  'Bus',
                  'Conductor',
                  'Driver',
                  'Sc Km',
                  'Sc Trips',
                  'Shift',
                  'Depot',
                  'Rpt Time',
                  'OS Time',
                  'In Time',
                  'Duration',
                ],
                data: [
                  [
                    duty.dutyName,
                    duty.bus.busNo,
                    '${duty.conductor.name} (${duty.conductor.tokenNo})',
                    '${duty.driver.name} (${duty.driver.code})',
                    '${duty.ScheduleKM}',
                    '${duty.totalTrips}',
                    duty.shift,
                    duty.depot,
                    _formatTime(duty.reportTime),
                    _formatTime(duty.scheduledDeparture),
                    _formatTime(duty.scheduledArrival),
                    duty.Totalduration,
                  ]
                ],
                border: pw.TableBorder.all(width: 0.5),
                headerStyle: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold),
                cellStyle: pw.TextStyle(fontSize: 7.5),
                cellPadding: const pw.EdgeInsets.symmetric(
                    horizontal: 3, vertical: 2),
                headerAlignment: pw.Alignment.center,
              ),

              pw.SizedBox(height: 8),

              /// ================= TRIP TABLE =================
              pw.TableHelper.fromTextArray(
                headers: [
                  'Trip No',
                  'Trip Name',
                  'Sch Dep.',
                  'Act Dep',
                  'Sch Arr.',
                  'Act Arr',
                  'Halt',
                  'Sch. KMs / Stops / Route Code',
                  'Approved KMs / Remark'
                ],
                data: List.generate(filteredTrips.length, (i) {
                  final t = filteredTrips[i];
                  return [
                    '${i + 1}',
                    t.tripName ?? '-',
                    t.departure ?? '-',
                    '',
                    t.arrival ?? '-',
                    '',
                    t.halt ?? '-',
                    '${t.scheduledKm ?? '-'} / ${t.totalStoppages ?? '-'} / ${t.routeCode ?? '-'}',
                    // '${t.approvedKm ?? '-'} / ${t.tripRemark?.isNotEmpty == true ? t.tripRemark : 'Not Available'}',
                  ];
                }),
                columnWidths: {
                  0: const pw.FlexColumnWidth(0.6),
                  1: const pw.FlexColumnWidth(2.5),
                  2: const pw.FlexColumnWidth(0.8),
                  3: const pw.FlexColumnWidth(0.8),
                  4: const pw.FlexColumnWidth(0.8),
                  5: const pw.FlexColumnWidth(0.8),
                  6: const pw.FlexColumnWidth(0.8),
                  7: const pw.FlexColumnWidth(1.5),
                  8: const pw.FlexColumnWidth(1.5),
                },
                border: pw.TableBorder.all(width: 0.5),
                headerStyle: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold),
                cellStyle: pw.TextStyle(fontSize: 7.5),
                cellPadding: const pw.EdgeInsets.symmetric(
                    horizontal: 3, vertical: 2),
                headerAlignment: pw.Alignment.center,
              ),

              pw.SizedBox(height: 10),

              /// ================= ODOMETER SECTION =================
              pw.Column(
                children: [
                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          'Out Shedding Odometer: ____________________',
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 9,
                            color: PdfColor.fromHex('#FF0000'),
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 40),
                      pw.Expanded(
                        child: pw.Text(
                          'In Shedding Odometer: ____________________',
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 9,
                            color: PdfColor.fromHex('#FFA500'),
                          ),
                        ),
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 6),

                  if (duty.bus.type?.toLowerCase() == 'electric') ...[
                    pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            'Out Shedding SOC%: ____________________',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 9,
                              color: PdfColor.fromHex('#8aa9bd'),
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 40),
                        pw.Expanded(
                          child: pw.Text(
                            'In Shedding SOC%: ____________________',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 9,
                              color: PdfColor.fromHex('#8aa9bd'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 6),

                    pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            'Out Shedding Temp: ____________________',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 9,
                              color: PdfColor.fromHex('#8aa9bd'),
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 40),
                        pw.Expanded(
                          child: pw.Text(
                            'In Shedding Temp: ____________________',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 9,
                              color: PdfColor.fromHex('#8aa9bd'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              pw.SizedBox(height: 15),

              /// ================= REMARKS & SIGNATURE =================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Remarks:',
                      style: pw.TextStyle(font: font, fontSize: 9)),
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 120,
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(
                            top: pw.BorderSide(width: 0.5),
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text('Signature',
                          style: pw.TextStyle(font: font, fontSize: 9)),
                    ],
                  ),
                ],
              ),

              pw.Spacer(),

              /// ================= FOOTER =================
              pw.Row(
                mainAxisAlignment:
                pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Printed on: $dateTimePrinted',
                      style: pw.TextStyle(font: font, fontSize: 8)),
                  pw.Text(
                    'https://dtc.qtloads.com',
                    style: pw.TextStyle(
                        font: font,
                        fontSize: 8,
                        color: PdfColors.blue),
                  ),
                  pw.Text('Page ${context.pageNumber}',
                      style: pw.TextStyle(font: font, fontSize: 8)),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }


  static String _formatTime(String? raw) {
    if (raw == null) return '-';
    try {
      return DateFormat('HH:mm').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  // /// ===============================
  // /// BULK PDF GENERATION
  // /// ===============================
  // static Future<void> saveBulkPdf({
  //   required List<Duty> duties,
  //   required String selectedDate,
  // }) async {
  //   if (duties.isEmpty) return;
  //
  //   final pdf = pw.Document();
  //   final font = await PdfGoogleFonts.nunitoRegular();
  //   final boldFont = await PdfGoogleFonts.nunitoBold();
  //
  //   final image = pw.MemoryImage(
  //     (await rootBundle.load('assets/images/dtc.png'))
  //         .buffer
  //         .asUint8List(),
  //   );
  //
  //   final dateTimePrinted =
  //   DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());
  //
  //   for (final duty in duties) {
  //     final trips = duty.trips ?? [];
  //     final filteredTrips =
  //     trips.where((t) => t.tripName?.toLowerCase() != 'rest').toList();
  //
  //     pdf.addPage(
  //       pw.MultiPage(
  //         pageFormat: PdfPageFormat.a4.landscape,
  //         footer: (context) {
  //           return pw.Container(
  //             margin: const pw.EdgeInsets.only(top: 10),
  //             child: pw.Row(
  //               mainAxisAlignment:
  //               pw.MainAxisAlignment.spaceBetween,
  //               children: [
  //                 pw.Text('Printed on: $dateTimePrinted',
  //                     style: pw.TextStyle(font: font, fontSize: 8)),
  //                 pw.Text(
  //                   'https://dtc.qtloads.com',
  //                   style: pw.TextStyle(
  //                     font: font,
  //                     fontSize: 8,
  //                     color: PdfColors.blue,
  //                   ),
  //                 ),
  //                 pw.Text(
  //                     'Page ${context.pageNumber} of ${context.pagesCount}',
  //                     style:
  //                     pw.TextStyle(font: font, fontSize: 8)),
  //               ],
  //             ),
  //           );
  //         },
  //         build: (context) => [
  //
  //           /// HEADER
  //           pw.Row(
  //             mainAxisAlignment:
  //             pw.MainAxisAlignment.spaceBetween,
  //             crossAxisAlignment:
  //             pw.CrossAxisAlignment.center,
  //             children: [
  //               pw.Image(image, width: 80, height: 40),
  //
  //               pw.Column(
  //                 mainAxisSize: pw.MainAxisSize.min,
  //                 children: [
  //                   pw.Text('${duty.depotName}',
  //                       style: pw.TextStyle(
  //                           font: boldFont, fontSize: 12)),
  //                   pw.Text(
  //                     'Memo',
  //                     style: pw.TextStyle(
  //                       font: boldFont,
  //                       fontSize: 14,
  //                       decoration:
  //                       pw.TextDecoration.underline,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //
  //               pw.Text('Date: $selectedDate',
  //                   style:
  //                   pw.TextStyle(font: font, fontSize: 10)),
  //             ],
  //           ),
  //
  //           pw.SizedBox(height: 16),
  //
  //           /// DUTY TABLE
  //           pw.TableHelper.fromTextArray(
  //             headers: [
  //               'Duty Id',
  //               'Bus',
  //               'Conductor',
  //               'Driver',
  //               'Sc Km',
  //               'Sc Trips',
  //               'Shift',
  //               'Depot',
  //               'Rpt Time',
  //               'OS Time',
  //               'In Time',
  //               'Duration',
  //             ],
  //             data: [
  //               [
  //                 duty.dutyName,
  //                 duty.bus.busNo,
  //                 '${duty.conductor.name} (${duty.conductor.tokenNo})',
  //                 '${duty.driver.name} (${duty.driver.code})',
  //                 '${duty.ScheduleKM}',
  //                 '${duty.totalTrips}',
  //                 duty.shift,
  //                 duty.depot,
  //                 _formatTime(duty.reportTime),
  //                 _formatTime(duty.scheduledDeparture),
  //                 _formatTime(duty.scheduledArrival),
  //                 duty.Totalduration,
  //               ]
  //             ],
  //             border: pw.TableBorder.all(width: 0.5),
  //             headerStyle: pw.TextStyle(
  //                 fontSize: 9,
  //                 fontWeight: pw.FontWeight.bold),
  //             cellStyle: pw.TextStyle(fontSize: 8),
  //             cellPadding: const pw.EdgeInsets.symmetric(
  //                 horizontal: 3, vertical: 2),
  //             headerAlignment: pw.Alignment.center,
  //           ),
  //
  //           pw.SizedBox(height: 10),
  //
  //           /// TRIP TABLE
  //           pw.TableHelper.fromTextArray(
  //             headers: [
  //               'Trip No',
  //               'Trip Name',
  //               'Sch Dep.',
  //               '',
  //               'Sch Arr.',
  //               '',
  //               'Halt',
  //               'Sch. KMs /Stops / Route Type / Route Code',
  //               'Approved KMs / Remark'
  //             ],
  //             data: List.generate(filteredTrips.length,
  //                     (i) {
  //                   final t = filteredTrips[i];
  //                   return [
  //                     '${i + 1}',
  //                     t.tripName ?? '-',
  //                     t.departure ?? '-',
  //                     '',
  //                     t.arrival ?? '-',
  //                     '',
  //                     t.halt ?? '-',
  //                     '${t.scheduledKm ?? '-'} / ${t.totalStoppages} / ${t.routeType} / ${t.routeCode}',
  //                     '${t.approvedKm ?? '-'} / ${t.tripRemark?.isNotEmpty == true ? t.tripRemark : 'Not Available'}',
  //                   ];
  //                 }),
  //             border: pw.TableBorder.all(width: 0.5),
  //             headerStyle: pw.TextStyle(
  //                 fontSize: 9,
  //                 fontWeight: pw.FontWeight.bold),
  //             cellStyle: pw.TextStyle(fontSize: 8),
  //             cellPadding: const pw.EdgeInsets.symmetric(
  //                 horizontal: 4, vertical: 3),
  //             headerAlignment: pw.Alignment.center,
  //           ),
  //
  //           // pw.SizedBox(height: 20),
  //
  //           pw.SizedBox(height: 10),
  //
  //           pw.Column(
  //             children: [
  //
  //               // pw.Divider(),
  //               //
  //               // pw.SizedBox(height: 8),
  //
  //               /// ROW 1
  //               pw.Row(
  //                 children: [
  //                   pw.Expanded(
  //                     child: pw.Text(
  //                       'Out Shedding Odometer: ____________________',
  //                       style: pw.TextStyle(
  //                         font: boldFont,
  //                         fontSize: 9,
  //                         color: PdfColor.fromHex('#FF0000'),
  //                       ),
  //                     ),
  //                   ),
  //                   pw.SizedBox(width: 40),
  //                   pw.Expanded(
  //                     child: pw.Text(
  //                       'In Shedding Odometer: ____________________',
  //                       style: pw.TextStyle(
  //                         font: boldFont,
  //                         fontSize: 9,
  //                         color: PdfColor.fromHex('#FFA500'),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //
  //               pw.SizedBox(height: 6),
  //
  //               /// EV ONLY SECTION
  //               if (duty.bus.type?.toLowerCase() == 'electric') ...[
  //
  //                 pw.Row(
  //                   children: [
  //                     pw.Expanded(
  //                       child: pw.Text(
  //                         'Out Shedding SOC%: ____________________',
  //                         style: pw.TextStyle(
  //                           font: boldFont,
  //                           fontSize: 9,
  //                           color: PdfColor.fromHex('#8aa9bd'),
  //                         ),
  //                       ),
  //                     ),
  //                     pw.SizedBox(width: 40),
  //                     pw.Expanded(
  //                       child: pw.Text(
  //                         'In Shedding SOC%: ____________________',
  //                         style: pw.TextStyle(
  //                           font: boldFont,
  //                           fontSize: 9,
  //                           color: PdfColor.fromHex('#8aa9bd'),
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //
  //                 pw.SizedBox(height: 6),
  //
  //                 pw.Row(
  //                   children: [
  //                     pw.Expanded(
  //                       child: pw.Text(
  //                         'Out Shedding Temp: ____________________',
  //                         style: pw.TextStyle(
  //                           font: boldFont,
  //                           fontSize: 9,
  //                           color: PdfColor.fromHex('#8aa9bd'),
  //                         ),
  //                       ),
  //                     ),
  //                     pw.SizedBox(width: 40),
  //                     pw.Expanded(
  //                       child: pw.Text(
  //                         'In Shedding Temp: ____________________',
  //                         style: pw.TextStyle(
  //                           font: boldFont,
  //                           fontSize: 9,
  //                           color: PdfColor.fromHex('#8aa9bd'),
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ],
  //           ),
  //
  //           pw.SizedBox(height: 20),
  //           pw.Row(
  //             mainAxisAlignment:
  //             pw.MainAxisAlignment.spaceBetween,
  //             children: [
  //               pw.Text('Remarks:',
  //                   style: pw.TextStyle(font: font)),
  //               pw.Text('Signature',
  //                   style: pw.TextStyle(font: font)),
  //             ],
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  //
  //   final output = await getTemporaryDirectory();
  //   final filePath =
  //       '${output.path}/schedule_memo_bulk_${DateTime.now().millisecondsSinceEpoch}.pdf';
  //
  //   final file = File(filePath);
  //   await file.writeAsBytes(await pdf.save());
  //
  //   await OpenFile.open(filePath);
  // }

  static Future<void> saveBulkPdf({
    required List<Duty> duties,
    required String selectedDate,
  }) async {
    if (duties.isEmpty) return;

    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    final image = pw.MemoryImage(
      (await rootBundle.load('assets/images/dtc.png'))
          .buffer
          .asUint8List(),
    );

    final dateTimePrinted =
    DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());

    for (final duty in duties) {
      final trips = duty.trips ?? [];
      final filteredTrips =
      trips.where((t) => t.tripName?.toLowerCase() != 'rest').toList();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(20),

          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [

                /// ================= HEADER =================
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Image(image, width: 70, height: 35),

                    pw.Column(
                      children: [
                        pw.Text(
                          '${duty.depotName}',
                          style: pw.TextStyle(
                              font: boldFont, fontSize: 12),
                        ),
                        pw.Text(
                          'Memo',
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 14,
                            decoration: pw.TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),

                    pw.Text(
                      'Date: $selectedDate',
                      style: pw.TextStyle(font: font, fontSize: 10),
                    ),
                  ],
                ),

                pw.SizedBox(height: 12),

                /// ================= DUTY TABLE =================
                pw.TableHelper.fromTextArray(
                  headers: [
                    'Duty Id',
                    'Bus',
                    'Conductor',
                    'Driver',
                    'Sc Km',
                    'Sc Trips',
                    'Shift',
                    'Depot',
                    'Rpt Time',
                    'OS Time',
                    'In Time',
                    'Duration',
                  ],
                  data: [
                    [
                      duty.dutyName,
                      duty.bus.busNo,
                      '${duty.conductor.name} (${duty.conductor.tokenNo})',
                      '${duty.driver.name} (${duty.driver.code})',
                      '${duty.ScheduleKM}',
                      '${duty.totalTrips}',
                      duty.shift,
                      duty.depot,
                      _formatTime(duty.reportTime),
                      _formatTime(duty.scheduledDeparture),
                      _formatTime(duty.scheduledArrival),
                      duty.Totalduration,
                    ]
                  ],
                  border: pw.TableBorder.all(width: 0.5),
                  headerStyle: pw.TextStyle(
                      fontSize: 8.5,
                      fontWeight: pw.FontWeight.bold),
                  cellStyle: pw.TextStyle(fontSize: 7.5),
                  cellPadding: const pw.EdgeInsets.symmetric(
                      horizontal: 3, vertical: 2),
                  headerAlignment: pw.Alignment.center,
                ),

                pw.SizedBox(height: 8),

                /// ================= TRIP TABLE =================
                pw.TableHelper.fromTextArray(
                  headers: [
                    'Trip No',
                    'Trip Name',
                    'Sch Dep.',
                    'Act Dep',
                    'Sch Arr.',
                    'Act Arr',
                    'Halt',
                    'Sch. KMs / Stops / Route Code',
                    'Approved KMs / Remark'
                  ],
                  data: List.generate(filteredTrips.length, (i) {
                    final t = filteredTrips[i];
                    return [
                      '${i + 1}',
                      t.tripName ?? '-',
                      t.departure ?? '-',
                      '',
                      t.arrival ?? '-',
                      '',
                      t.halt ?? '-',
                      '${t.scheduledKm ?? '-'} / ${t.totalStoppages ?? '-'} / ${t.routeCode ?? '-'}',
                      // '${t.approvedKm ?? '-'} / ${t.tripRemark?.isNotEmpty == true ? t.tripRemark : 'Not Available'}',

                    ];
                  }),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(0.6),
                    1: const pw.FlexColumnWidth(2.5),
                    2: const pw.FlexColumnWidth(0.8),
                    3: const pw.FlexColumnWidth(0.8),
                    4: const pw.FlexColumnWidth(0.8),
                    5: const pw.FlexColumnWidth(0.8),
                    6: const pw.FlexColumnWidth(0.8),
                    7: const pw.FlexColumnWidth(1.5),
                    8: const pw.FlexColumnWidth(1.5),
                  },
                  border: pw.TableBorder.all(width: 0.5),
                  headerStyle: pw.TextStyle(
                      fontSize: 8.5,
                      fontWeight: pw.FontWeight.bold),
                  cellStyle: pw.TextStyle(fontSize: 7.5),
                  cellPadding: const pw.EdgeInsets.symmetric(
                      horizontal: 3, vertical: 2),
                  headerAlignment: pw.Alignment.center,
                ),

                pw.SizedBox(height: 10),

                /// ================= ODOMETER SECTION =================
                pw.Column(
                  children: [

                    pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            'Out Shedding Odometer: ____________________',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 9,
                              color: PdfColor.fromHex('#FF0000'),
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 40),
                        pw.Expanded(
                          child: pw.Text(
                            'In Shedding Odometer: ____________________',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 9,
                              color: PdfColor.fromHex('#FFA500'),
                            ),
                          ),
                        ),
                      ],
                    ),

                    pw.SizedBox(height: 6),

                    if (duty.bus.type?.toLowerCase() == 'electric') ...[

                      pw.Row(
                        children: [
                          pw.Expanded(
                            child: pw.Text(
                              'Out Shedding SOC%: ____________________',
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 9,
                                color: PdfColor.fromHex('#8aa9bd'),
                              ),
                            ),
                          ),
                          pw.SizedBox(width: 40),
                          pw.Expanded(
                            child: pw.Text(
                              'In Shedding SOC%: ____________________',
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 9,
                                color: PdfColor.fromHex('#8aa9bd'),
                              ),
                            ),
                          ),
                        ],
                      ),

                      pw.SizedBox(height: 6),

                      pw.Row(
                        children: [
                          pw.Expanded(
                            child: pw.Text(
                              'Out Shedding Temp: ____________________',
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 9,
                                color: PdfColor.fromHex('#8aa9bd'),
                              ),
                            ),
                          ),
                          pw.SizedBox(width: 40),
                          pw.Expanded(
                            child: pw.Text(
                              'In Shedding Temp: ____________________',
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 9,
                                color: PdfColor.fromHex('#8aa9bd'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),

                pw.SizedBox(height: 15),

                /// ================= REMARKS & SIGNATURE =================
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [

                    /// Remarks Left Side
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Remarks:',
                          style: pw.TextStyle(font: font, fontSize: 9),
                        ),
                        // pw.SizedBox(height: 5),
                        // pw.Container(
                        //   width: 250,
                        //   height: 30,
                        //   decoration: pw.BoxDecoration(
                        //     border: pw.Border.all(width: 0.5),
                        //   ),
                        // ),
                      ],
                    ),

                    /// Signature Right Side
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.SizedBox(height: 25),
                        pw.Container(
                          width: 120,
                          decoration: const pw.BoxDecoration(
                            border: pw.Border(
                              top: pw.BorderSide(width: 0.5),
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Signature',
                          style: pw.TextStyle(font: font, fontSize: 9),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.Spacer(),

                /// ================= FOOTER =================
                pw.Row(
                  mainAxisAlignment:
                  pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Printed on: $dateTimePrinted',
                        style: pw.TextStyle(font: font, fontSize: 8)),
                    pw.Text('https://dtc.qtloads.com',
                        style: pw.TextStyle(
                            font: font,
                            fontSize: 8,
                            color: PdfColors.blue)),
                    pw.Text('Page ${context.pageNumber}',
                        style: pw.TextStyle(font: font, fontSize: 8)),
                  ],
                ),
              ],
            );
          },
        ),
      );
    }

    final output = await getTemporaryDirectory();
    final filePath =
        '${output.path}/schedule_memo_bulk_${DateTime.now().millisecondsSinceEpoch}.pdf';

    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    await OpenFile.open(filePath);
  }


}