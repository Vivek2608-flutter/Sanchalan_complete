// import 'dart:io';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:path_provider/path_provider.dart';
// import 'package:open_file/open_file.dart';
// import 'package:printing/printing.dart';
//
// import '../../../../../models/Dashboard/Operations_Model/Reports/DriverMemo/driverMemo_model.dart';
//
// class DriverMemoPdfGenerator {
//   static Future<void> saveAndOpenPdf({required Duty duty}) async {
//     final pdf = await generateMemo(duty: duty);
//
//     final output = await getTemporaryDirectory();
//     final filePath = '${output.path}/driver_memo_${DateTime.now().millisecondsSinceEpoch}.pdf';
//     final file = File(filePath);
//
//     await file.writeAsBytes(await pdf.save());
//     await OpenFile.open(filePath);
//   }
//
//   static Future<pw.Document> generateMemo({required Duty duty}) async {
//     final pdf = pw.Document();
//     final font = await PdfGoogleFonts.nunitoRegular();
//     final boldFont = await PdfGoogleFonts.nunitoBold();
//
//     final trips = duty.trips ?? [];
//     final date = DateFormat('dd-MM-yyyy').format(DateTime.now());
//     final dateTimePrinted = DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());
//
//     final filteredTrips = trips.where((t) => t.tripName?.toLowerCase() != 'rest').toList();
//
//     pdf.addPage(
//       pw.MultiPage(
//         // Use PdfPageFormat.a4.landscape and manually set margins
//         pageFormat: PdfPageFormat.a4.landscape,
//         footer: (context) {
//           return pw.Container(
//             margin: const pw.EdgeInsets.only(top: 10),
//             child: pw.Row(
//               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//               children: [
//                 pw.Text('Printed on: $dateTimePrinted', style: pw.TextStyle(font: font, fontSize: 8)),
//                 pw.Text('Page ${context.pageNumber} of ${context.pagesCount}', style: pw.TextStyle(font: font, fontSize: 8)),
//               ],
//             ),
//           );
//         },
//         build: (context) => [
//           pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text('Delhi Transport Corporation', style: pw.TextStyle(font: boldFont, fontSize: 14)),
//               pw.Text('Date: $date', style: pw.TextStyle(font: font, fontSize: 10)),
//             ],
//           ),
//           pw.SizedBox(height: 8),
//           pw.Center(
//             child: pw.Column(
//               children: [
//                 pw.Text('${duty.depot} DEPOT', style: pw.TextStyle(font: boldFont, fontSize: 12)),
//                 pw.Text('Memo', style: pw.TextStyle(font: boldFont, fontSize: 14, decoration: pw.TextDecoration.underline)),
//               ],
//             ),
//           ),
//           pw.SizedBox(height: 16),
//
//           // Table with fixed column widths (no wrapping)
//           pw.TableHelper.fromTextArray(
//             headers: [
//               'Duty Id', 'Bus', 'Conductor', 'Driver', 'Sc Km', 'Sc Trips', 'Shift',
//               'Depot', 'Rpt Time', 'OS Time', 'In Time', 'Act. OS Time',
//               'Act. In Time', 'Departure Status', 'Arrival Status', 'Dur',
//               'SOC Consumed', 'Battery Consumption (kWh/KM)',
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
//                 _formatTime(duty.actualDeparture),
//                 _formatTime(duty.actualArrival),
//                 _formatTime(duty.Departure_status),
//                 _formatTime(duty.Arrival_status),
//                 duty.Totalduration,
//                 '${duty.SOCconsumed}%',
//                 '${duty.batteryPerKm}%',
//               ]
//             ],
//             border: pw.TableBorder.all(width: 0.5),
//             headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
//             cellStyle: pw.TextStyle(fontSize: 8),
//             cellPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 2),
//             cellAlignment: pw.Alignment.centerLeft,
//             headerAlignment: pw.Alignment.center,
//             columnWidths: {
//               0: pw.FixedColumnWidth(2), // Duty Id
//               1: pw.FixedColumnWidth(2), // Bus
//               2: pw.FixedColumnWidth(2), // Conductor
//               3: pw.FixedColumnWidth(2), // Driver
//               4: pw.FixedColumnWidth(1.5), // Sc Km
//               5: pw.FixedColumnWidth(1.5), // Sc Trips
//               6: pw.FixedColumnWidth(1.5), // Shift
//               7: pw.FixedColumnWidth(1.5), // Depot
//               8: pw.FixedColumnWidth(1.5), // Rpt Time
//               9: pw.FixedColumnWidth(1.5), // OS Time
//               10: pw.FixedColumnWidth(1.5), // In Time
//               11: pw.FixedColumnWidth(1.5), // Act. OS Time
//               12: pw.FixedColumnWidth(1.5), // Act. In Time
//               13: pw.FixedColumnWidth(2.5), // Departure Status
//               14: pw.FixedColumnWidth(2), // Arrival Status
//               15: pw.FixedColumnWidth(1.5), // Duration
//               16: pw.FixedColumnWidth(2), // SOC Consumed
//               17: pw.FixedColumnWidth(3), // Battery Consumption (kWh/KM)
//             },
//           ),
//
//           pw.SizedBox(height: 10),
//
//           // Second Table with filtered trips
//           pw.TableHelper.fromTextArray(
//             headers: [
//               'S.No', 'Trip', 'Sch Dep.', 'Act Dep.', 'Dep. Diff.', 'Sch Arr.',
//               'Act Arr.', 'Arr. Diff.', 'Missed stops', 'Halt', 'Stops / Route',
//                'GPS Km.', 'Sch. KMs', 'Missed Km.', 'Approved KMs'
//             ],
//             data: List.generate(filteredTrips.length, (i) {
//               final t = filteredTrips[i];
//               return [
//                 '${i + 1}',
//                 t.tripName ?? '-',
//                 t.departure ?? '-',
//                 t.actDeparture ?? '-',
//                 t.delayDeparture ?? '-',
//                 t.arrival ?? '-',
//                 t.actArrival ?? '-',
//                 t.delayArrival ?? '-',
//                 t.missedBusStopCount?.toString() ?? '-',
//                 t.halt ?? '-',
//                 '${t.routeType} / ${t.routeCode}',
//                 t.gpsKm ?? '-',
//                 t.scheduledKm ?? '-',
//                 t.missedKm ?? '-',
//                 t.approvedKm ?? '-',
//               ];
//             }),
//             border: pw.TableBorder.all(width: 0.5),
//             headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
//             cellStyle: pw.TextStyle(fontSize: 8),
//             cellPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 2),
//             cellAlignment: pw.Alignment.centerLeft,
//             headerAlignment: pw.Alignment.center,
//             columnWidths: {
//               0: pw.FixedColumnWidth(1),
//               1: pw.FixedColumnWidth(3),
//               2: pw.FixedColumnWidth(1.5),
//               3: pw.FixedColumnWidth(1.5),
//               4: pw.FixedColumnWidth(1.5),
//               5: pw.FixedColumnWidth(1.5),
//               6: pw.FixedColumnWidth(1.5),
//               7: pw.FixedColumnWidth(1.5),
//               8: pw.FixedColumnWidth(1.5),
//               9: pw.FixedColumnWidth(1),
//               10: pw.FixedColumnWidth(3),
//               11: pw.FixedColumnWidth(1.5),
//               12: pw.FixedColumnWidth(1.5),
//               13: pw.FixedColumnWidth(1.5),
//               14: pw.FixedColumnWidth(1.5),
//               15: pw.FixedColumnWidth(1.5),
//             },
//           ),
//
//           pw.SizedBox(height: 10),
//           pw.Text('OverSpeed Alerts Count: ${duty.overspeedCount}',
//               style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#FF0000'))),
//
//           pw.SizedBox(height: 20),
//           pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text('Remarks:', style: pw.TextStyle(font: font)),
//               pw.Text('Signature', style: pw.TextStyle(font: font))
//             ],
//           ),
//         ],
//       ),
//     );
//
//     return pdf;
//   }
//
//   static String _formatTime(String? raw) {
//     if (raw == null) return '-';
//     try {
//       return DateFormat('HH:mm:ss').format(DateTime.parse(raw));
//     } catch (_) {
//       return raw;
//     }
//   }
// }

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:printing/printing.dart';

import '../../../../../models/Dashboard/Operations_Model/Reports/DriverMemo/driverMemo_model.dart';

class DriverMemoPdfGenerator {
  static Future<void> saveAndOpenPdf({required Duty duty, required String selectedDate}) async {
    final pdf = await generateMemo(duty: duty, selectedDate: selectedDate);
//    final formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(selectedDate));

    final output = await getTemporaryDirectory();
    final filePath = '${output.path}/driver_memo_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);

    await file.writeAsBytes(await pdf.save());
    await OpenFile.open(filePath);
  }

  static Future<pw.Document> generateMemo({required Duty duty, required String selectedDate}) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    final trips = duty.trips ?? [];
    //final date = DateFormat('dd-MM-yyyy').format(DateTime.now());
    final dateTimePrinted = DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());

    final filteredTrips = trips.where((t) => t.tripName?.toLowerCase() != 'rest').toList();

    final image = pw.MemoryImage(
      (await rootBundle.load('assets/images/dtc.png')).buffer.asUint8List(),
    );

    pdf.addPage(
      pw.MultiPage(
        // Use PdfPageFormat.a4.landscape and manually set margins
        pageFormat: PdfPageFormat.a4.landscape,
        footer: (context) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(top: 10),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Printed on: $dateTimePrinted', style: pw.TextStyle(font: font, fontSize: 8)),
                pw.Text('Page ${context.pageNumber} of ${context.pagesCount}', style: pw.TextStyle(font: font, fontSize: 8)),
              ],
            ),
          );
        },
        build: (context) => [
          // pw.Row(
          //   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          //   children: [
          //     // pw.Text('Delhi Transport Corporation', style: pw.TextStyle(font: boldFont, fontSize: 14)),
          //     pw.Image(image, width: 80, height: 40),
          //     pw.Text('Date: $selectedDate', style: pw.TextStyle(font: font, fontSize: 10)),
          //   ],
          // ),
          // pw.SizedBox(height: 8),
          // pw.Center(
          //   child: pw.Column(
          //     children: [
          //       pw.Text('${duty.depotName}', style: pw.TextStyle(font: boldFont, fontSize: 12)),
          //       pw.Text('Memo', style: pw.TextStyle(font: boldFont, fontSize: 14, decoration: pw.TextDecoration.underline)),
          //     ],
          //   ),
          // ),
          // pw.SizedBox(height: 16),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Left: Image
              pw.Image(image, width: 80, height: 40),

              // Center: Depot Name + Memo vertically
              pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Text('${duty.depotName}', style: pw.TextStyle(font: boldFont, fontSize: 12)),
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

              // Right: Date
              pw.Text('Date: $selectedDate', style: pw.TextStyle(font: font, fontSize: 10)),
            ],
          ),
          pw.SizedBox(height: 16),


          // Table with fixed column widths (no wrapping)
          pw.TableHelper.fromTextArray(
            headers: [
              'Duty Id', 'Bus', 'Conductor', 'Driver', 'Sc Km', 'Sc Trips', 'Shift',
              'Depot', 'Rpt Time', 'OS Time', 'In Time',
              // 'Act. OS Time','Act. In Time', 'Departure Status', 'Arrival Status',
              'Duration',
              'SOC Consumed', 'Battery Consumption (kwh/KM)',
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
                // _formatTime(duty.actualDeparture),
                // _formatTime(duty.actualArrival),
                // _formatTime(duty.Departure_status),
                // _formatTime(duty.Arrival_status),
                duty.Totalduration,
                '${duty.SOCconsumed}%',
                '${duty.batteryPerKm}%',
              ]
            ],
            border: pw.TableBorder.all(width: 0.5),
            headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
            cellStyle: pw.TextStyle(fontSize: 8),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            cellAlignment: pw.Alignment.centerLeft,
            headerAlignment: pw.Alignment.center,
            columnWidths: {
              0: pw.FixedColumnWidth(60), // Duty Id
              1: pw.FixedColumnWidth(60), // Bus
              2: pw.FixedColumnWidth(80), // Conductor
              3: pw.FixedColumnWidth(80), // Driver
              4: pw.FixedColumnWidth(60), // Sc Km
              5: pw.FixedColumnWidth(60), // Sc Trips
              6: pw.FixedColumnWidth(60), // Shift
              7: pw.FixedColumnWidth(60), // Depot
              8: pw.FixedColumnWidth(60), // Rpt Time
              9: pw.FixedColumnWidth(60), // OS Time
              10: pw.FixedColumnWidth(60), // In Time
              // 11: pw.FixedColumnWidth(60), // Act. OS Time
              // 12: pw.FixedColumnWidth(60), // Act. In Time
              // 13: pw.FixedColumnWidth(80), // Departure Status
              // 14: pw.FixedColumnWidth(80), // Arrival Status
              15: pw.FixedColumnWidth(60), // Duration
              16: pw.FixedColumnWidth(100), // SOC Consumed
              17: pw.FixedColumnWidth(100), // Battery Consumption (kWh/KM)
            },
          ),

          pw.SizedBox(height: 10),

          // Second Table with filtered trips
          pw.TableHelper.fromTextArray(
            headers: [
              'S.No', 'Trip', 'Sch Dep.', 'Act Dep.', 'Diff. Dep.', 'Sch Arr.',
              'Act Arr.', 'Diff. Arr.', 'Missed stops',  'Halt', 'Stops / Route Type / Route Code',
              'GPS Km.', 'Sch. KMs', 'Missed Km.', 'Approved KMs'
            ],
            data: List.generate(filteredTrips.length, (i) {
              final t = filteredTrips[i];
              return [
                '${i + 1} ',
                t.tripName ?? '-',
                t.departure ?? '-',
                t.actDeparture ?? '-',
                t.delayDeparture ?? '-',
                t.arrival ?? '-',
                t.actArrival ?? '-',
                t.delayArrival ?? '-',
                t.missedBusStopCount?.toString() ?? '-',
                // '${t.overspeedCount} / ${t.overspeedAlerts.map((e) => e.timestamp).join(", ")}',
                t.halt ?? '-',
                '${t.totalStoppages} / ${t.routeType} / ${t.routeCode}',
                t.gpsKm ?? '-',
                t.scheduledKm ?? '-',
                // '${t.missedKm ?? '-'} / ${t.tripRemark}',
                '${(t.missedKm == null || t.missedKm == 0.0) ? '0 KM' : '${t.missedKm} KM'} / ${t.tripRemark?.isNotEmpty == true ? t.tripRemark : 'No Missed'}',
                t.approvedKm ?? '-',
              ];
            }),
            border: pw.TableBorder.all(width: 0.5),
            headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
            cellStyle: pw.TextStyle(fontSize: 8),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            cellAlignment: pw.Alignment.centerLeft,
            headerAlignment: pw.Alignment.center,
            columnWidths: {
              0: pw.FixedColumnWidth(1), // S.No
              1: pw.FixedColumnWidth(3), // Trip
              2: pw.FixedColumnWidth(1.5), // Sch Dep.
              3: pw.FixedColumnWidth(1.5), // Act Dep.
              4: pw.FixedColumnWidth(1.5), // Dep. Diff.
              5: pw.FixedColumnWidth(1.5), // Sch Arr.
              6: pw.FixedColumnWidth(1.5), // Act Arr.
              7: pw.FixedColumnWidth(1.5), // Arr Diff.
              8: pw.FixedColumnWidth(1.5), // Missed Stops
              9: pw.FixedColumnWidth(1.5), // Halt
              10: pw.FixedColumnWidth(3), // Stops/Route
              11: pw.FixedColumnWidth(1.5), // GPS Km
              12: pw.FixedColumnWidth(1.5), // Sch. KMs
              13: pw.FixedColumnWidth(1.5), // Missed Km
              14: pw.FixedColumnWidth(1.5), // Approved KMs

            },
          ),

          pw.SizedBox(height: 10),
          pw.Text('Over Speed Alerts Count: ${duty.overspeedCount} ',
              style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#FF0000'))),

          pw.SizedBox(height: 5),
          pw.Text('Traffic Challan: ${duty.trafficChallan} ',
              style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#FFA500'))),

          // pw.SizedBox(height: 10),
          // pw.Text('Energy Charged: ${duty.batteryPerSoc} ',
          //     style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#28a745'))),
          //
          // pw.SizedBox(height: 10),
          // pw.Text('SOC Difference Across Charge (%): ${duty.ChargingSocConsumed} ',
          //     style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#fd7e14'))),

          pw.SizedBox(height: 5),
          pw.Text('KWH for duty ${duty.dutyName}: ${duty.kwh.toStringAsFixed(2)} kwh',
              style: pw.TextStyle(font: boldFont, color: PdfColor.fromHex('#8aa9bd'))),

          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Remarks:', style: pw.TextStyle(font: font)),
              pw.Text('Signature', style: pw.TextStyle(font: font))
            ],
          ),
        ],
      ),
    );

    return pdf;
  }

  static String _formatTime(String? raw) {
    if (raw == null) return '-';
    try {
      return DateFormat('HH:mm:ss').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }
}

