// import 'dart:convert';
//
// class FuelingSummaryResponse {
//   final String status;
//   final String message;
//   final Summary summary;
//   final List<FuelingRecord> fuelingRecords;
//
//   FuelingSummaryResponse({
//     required this.status,
//     required this.message,
//     required this.summary,
//     required this.fuelingRecords,
//   });
//
//   factory FuelingSummaryResponse.fromJson(Map<String, dynamic> json) {
//     return FuelingSummaryResponse(
//       status: json['status'] ?? '',
//       message: json['message'] ?? '',
//       summary: Summary.fromJson(json['summary']),
//       fuelingRecords: (json['fueling_records'] as List<dynamic>?)
//           ?.map((e) => FuelingRecord.fromJson(e))
//           .toList() ??
//           [],
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     'status': status,
//     'message': message,
//     'summary': summary.toJson(),
//     'fueling_records': fuelingRecords.map((e) => e.toJson()).toList(),
//   };
// }
//
// class Summary {
//   final int totalEntries;
//   final double totalQuantity;
//   final int totalVehicles;
//   final double totalConsumption;
//
//
//   Summary({
//     required this.totalEntries,
//     required this.totalQuantity,
//     required this.totalVehicles,
//     required this.totalConsumption,
//   });
//
//   factory Summary.fromJson(Map<String, dynamic> json) {
//     return Summary(
//       totalEntries: json['total_entries'] ?? 0,
//       totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
//       totalVehicles: json['total_vehicles'] ?? 0,
//       totalConsumption: (json['total_Consumption'] ?? 0).toDouble(),
//
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     'total_entries': totalEntries,
//     'total_quantity': totalQuantity,
//     'total_vehicles': totalVehicles,
//     'total_Consumption': totalConsumption,
//   };
// }
//
// class FuelingRecord {
//   final int expenseId;
//   final String? uploadId;
//   final String transactionDate;
//   final String vehicle;
//   final String fuelingType;
//   final String booth;
//   final String gunType;
//   final String vendor;
//   final String? documentNo;
//   final String? remark;
//   final double? quantity;
//   final double? rate;
//   final double? amount;
//   final String currentReading;
//   final double? preReading;
//   final String billFile;
//   final String? otherFile;
//   final String? executive;
//   final String driver;
//   final double? averageAchieved;
//   final double? savingAchieved;
//   final double? cumulativeMonthlyAvg;
//   final double? cumulativeMonthlySaving;
//   final double? driverExp;
//   final String? otherVehicle;
//   final String? avgAchived;
//   final String fuelingStartDate;
//   final String fuelingStopDate;
//   final String? timeConsumption;
//   final String? fuelingStartSoc;
//   final String? fuelingStopSoc;
//   final String branch;
//   final String company;
//   final String? addedBy;
//   final String? addedDt;
//   final String? updatedDt;
//   final String? updatedBy;
//   final String? removeStatus;
//   final String? fuelingBooth;
//   final String? fuelingVendor;
//
//   FuelingRecord({
//     required this.expenseId,
//     this.uploadId,
//     required this.transactionDate,
//     required this.vehicle,
//     required this.fuelingType,
//     required this.booth,
//     required this.gunType,
//     required this.vendor,
//     this.documentNo,
//     this.remark,
//     this.quantity,
//     this.rate,
//     this.amount,
//     required this.currentReading,
//     this.preReading,
//     required this.billFile,
//     this.otherFile,
//     this.executive,
//     required this.driver,
//     this.averageAchieved,
//     this.savingAchieved,
//     this.cumulativeMonthlyAvg,
//     this.cumulativeMonthlySaving,
//     this.driverExp,
//     this.otherVehicle,
//     this.avgAchived,
//     required this.fuelingStartDate,
//     required this.fuelingStopDate,
//     this.timeConsumption,
//     this.fuelingStartSoc,
//     this.fuelingStopSoc,
//     required this.branch,
//     required this.company,
//     this.addedBy,
//     this.addedDt,
//     this.updatedDt,
//     this.updatedBy,
//     this.removeStatus,
//     this.fuelingBooth,
//     this.fuelingVendor,
//   });
//
//   factory FuelingRecord.fromJson(Map<String, dynamic> json) {
//     return FuelingRecord(
//       expenseId: json['expense_id'],
//       uploadId: json['upload_id'],
//       transactionDate: json['transaction_date'] ?? '',
//       vehicle: json['vehicle'] ?? '',
//       fuelingType: json['fueling_type'] ?? '',
//       booth: json['booth'] ?? '',
//       gunType: json['gun_type'] ?? '',
//       vendor: json['vendor'] ?? '',
//       documentNo: json['document_no'],
//       remark: json['remark'],
//       quantity: (json['quantity'] != null) ? double.tryParse(json['quantity'].toString()) : null,
//       rate: (json['rate'] != null) ? double.tryParse(json['rate'].toString()) : null,
//       amount: (json['amount'] != null) ? double.tryParse(json['amount'].toString()) : null,
//       currentReading: json['current_reading'] ?? '',
//       preReading: (json['pre_reading'] != null) ? double.tryParse(json['pre_reading'].toString()) : null,
//       billFile: json['bill_file'] ?? '',
//       otherFile: json['other_file'],
//       executive: json['executive'],
//       driver: json['driver'] ?? '',
//       averageAchieved: (json['average_achieved'] != null) ? double.tryParse(json['average_achieved'].toString()) : null,
//       savingAchieved: (json['saving_achieved'] != null) ? double.tryParse(json['saving_achieved'].toString()) : null,
//       cumulativeMonthlyAvg: (json['cumulative_monthly_avg'] != null) ? double.tryParse(json['cumulative_monthly_avg'].toString()) : null,
//       cumulativeMonthlySaving: (json['cumulative_monthly_saving'] != null) ? double.tryParse(json['cumulative_monthly_saving'].toString()) : null,
//       driverExp: (json['driver_exp'] != null) ? double.tryParse(json['driver_exp'].toString()) : null,
//       otherVehicle: json['other_vehicle'],
//       avgAchived: json['avg_achived'],
//       fuelingStartDate: json['fueling_start_date'] ?? '',
//       fuelingStopDate: json['fueling_stop_date'] ?? '',
//       timeConsumption: json['time_consumption'],
//       fuelingStartSoc: json['fueling_start_soc'],
//       fuelingStopSoc: json['fueling_stop_soc'],
//       branch: json['branch'] ?? '',
//       company: json['company'] ?? '',
//       addedBy: json['added_by'],
//       addedDt: json['added_dt'],
//       updatedDt: json['updated_dt'],
//       updatedBy: json['updated_by'],
//       removeStatus: json['remove_status'],
//       fuelingBooth: json['fueling_booth'],
//       fuelingVendor: json['fueling_vendor'],
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     'expense_id': expenseId,
//     'upload_id': uploadId,
//     'transaction_date': transactionDate,
//     'vehicle': vehicle,
//     'fueling_type': fuelingType,
//     'booth': booth,
//     'gun_type': gunType,
//     'vendor': vendor,
//     'document_no': documentNo,
//     'remark': remark,
//     'quantity': quantity,
//     'rate': rate,
//     'amount': amount,
//     'current_reading': currentReading,
//     'pre_reading': preReading,
//     'bill_file': billFile,
//     'other_file': otherFile,
//     'executive': executive,
//     'driver': driver,
//     'average_achieved': averageAchieved,
//     'saving_achieved': savingAchieved,
//     'cumulative_monthly_avg': cumulativeMonthlyAvg,
//     'cumulative_monthly_saving': cumulativeMonthlySaving,
//     'driver_exp': driverExp,
//     'other_vehicle': otherVehicle,
//     'avg_achived': avgAchived,
//     'fueling_start_date': fuelingStartDate,
//     'fueling_stop_date': fuelingStopDate,
//     'time_consumption': timeConsumption,
//     'fueling_start_soc': fuelingStartSoc,
//     'fueling_stop_soc': fuelingStopSoc,
//     'branch': branch,
//     'company': company,
//     'added_by': addedBy,
//     'added_dt': addedDt,
//     'updated_dt': updatedDt,
//     'updated_by': updatedBy,
//     'remove_status': removeStatus,
//     'fueling_booth': fuelingBooth,
//     'fueling_vendor': fuelingVendor,
//   };
// }


import 'dart:convert';

/// Safely converts any dynamic value to a String.
/// Handles the case where backend sends int/double/bool instead of String
/// (e.g. driver: 0 instead of driver: "0" or driver: "TESTING DRIVER").
String _toStr(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

/// Same as _toStr but preserves null instead of falling back to ''.
/// Use for nullable String? fields.
String? _toStrN(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

/// Safely converts any dynamic value to an int.
int _toInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}

/// Safely converts any dynamic value to a double.
double? _toDoubleN(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString());
}

class FuelingSummaryResponse {
  final String status;
  final String message;
  final Summary summary;
  final List<FuelingRecord> fuelingRecords;

  FuelingSummaryResponse({
    required this.status,
    required this.message,
    required this.summary,
    required this.fuelingRecords,
  });

  factory FuelingSummaryResponse.fromJson(Map<String, dynamic> json) {
    return FuelingSummaryResponse(
      status: _toStr(json['status']),
      message: _toStr(json['message']),
      summary: Summary.fromJson(json['summary'] ?? {}),
      fuelingRecords: (json['fueling_records'] as List<dynamic>?)
          ?.map((e) => FuelingRecord.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    'summary': summary.toJson(),
    'fueling_records': fuelingRecords.map((e) => e.toJson()).toList(),
  };
}

class Summary {
  final int totalEntries;
  final double totalQuantity;
  final int totalVehicles;
  final double totalConsumption;

  Summary({
    required this.totalEntries,
    required this.totalQuantity,
    required this.totalVehicles,
    required this.totalConsumption,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      totalEntries: _toInt(json['total_entries']),
      totalQuantity: _toDoubleN(json['total_quantity']) ?? 0,
      totalVehicles: _toInt(json['total_vehicles']),
      // NOTE: backend key has capital "C" - total_Consumption (not total_consumption).
      // Confirm with backend team if this is intentional or a typo, since it's
      // inconsistent with the other snake_case keys.
      totalConsumption: _toDoubleN(json['total_Consumption']) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'total_entries': totalEntries,
    'total_quantity': totalQuantity,
    'total_vehicles': totalVehicles,
    'total_Consumption': totalConsumption,
  };
}

class FuelingRecord {
  final int expenseId;
  final String? uploadId;
  final String transactionDate;
  final String vehicle;
  final String fuelingType;
  final String booth;
  final String gunType;
  final String vendor;
  final String? documentNo;
  final String? remark;
  final double? quantity;
  final double? rate;
  final double? amount;
  final String currentReading;
  final double? preReading;
  final String billFile;
  final String? otherFile;
  final String? executive;
  final String driver;
  final double? averageAchieved;
  final double? savingAchieved;
  final double? cumulativeMonthlyAvg;
  final double? cumulativeMonthlySaving;
  final double? driverExp;
  final String? otherVehicle;
  final String? avgAchived;
  final String fuelingStartDate;
  final String fuelingStopDate;
  final String? timeConsumption;
  final String? fuelingStartSoc;
  final String? fuelingStopSoc;
  final String branch;
  final String company;
  final String? addedBy;
  final String? addedDt;
  final String? updatedDt;
  final String? updatedBy;
  final String? removeStatus;
  final String? fuelingBooth;
  final String? fuelingVendor;

  FuelingRecord({
    required this.expenseId,
    this.uploadId,
    required this.transactionDate,
    required this.vehicle,
    required this.fuelingType,
    required this.booth,
    required this.gunType,
    required this.vendor,
    this.documentNo,
    this.remark,
    this.quantity,
    this.rate,
    this.amount,
    required this.currentReading,
    this.preReading,
    required this.billFile,
    this.otherFile,
    this.executive,
    required this.driver,
    this.averageAchieved,
    this.savingAchieved,
    this.cumulativeMonthlyAvg,
    this.cumulativeMonthlySaving,
    this.driverExp,
    this.otherVehicle,
    this.avgAchived,
    required this.fuelingStartDate,
    required this.fuelingStopDate,
    this.timeConsumption,
    this.fuelingStartSoc,
    this.fuelingStopSoc,
    required this.branch,
    required this.company,
    this.addedBy,
    this.addedDt,
    this.updatedDt,
    this.updatedBy,
    this.removeStatus,
    this.fuelingBooth,
    this.fuelingVendor,
  });

  factory FuelingRecord.fromJson(Map<String, dynamic> json) {
    return FuelingRecord(
      expenseId: _toInt(json['expense_id']),
      uploadId: _toStrN(json['upload_id']),
      transactionDate: _toStr(json['transaction_date']),
      vehicle: _toStr(json['vehicle']),
      // fueling_type sometimes comes as "0" (bad/incomplete entry) instead of
      // "Electric"/"CNG"/"Diesel". Handle this in the UI layer, not here.
      fuelingType: _toStr(json['fueling_type']),
      booth: _toStr(json['booth']),
      gunType: _toStr(json['gun_type']),
      vendor: _toStr(json['vendor']),
      documentNo: _toStrN(json['document_no']),
      remark: _toStrN(json['remark']),
      quantity: _toDoubleN(json['quantity']),
      rate: _toDoubleN(json['rate']),
      amount: _toDoubleN(json['amount']),
      currentReading: _toStr(json['current_reading']),
      preReading: _toDoubleN(json['pre_reading']),
      billFile: _toStr(json['bill_file']),
      otherFile: _toStrN(json['other_file']),
      executive: _toStrN(json['executive']),
      // This was the field crashing the app: driver: 0 (int) was being
      // assigned directly to a String field via `json['driver'] ?? ''`.
      driver: _toStr(json['driver']),
      averageAchieved: _toDoubleN(json['average_achieved']),
      savingAchieved: _toDoubleN(json['saving_achieved']),
      cumulativeMonthlyAvg: _toDoubleN(json['cumulative_monthly_avg']),
      cumulativeMonthlySaving: _toDoubleN(json['cumulative_monthly_saving']),
      driverExp: _toDoubleN(json['driver_exp']),
      otherVehicle: _toStrN(json['other_vehicle']),
      avgAchived: _toStrN(json['avg_achived']),
      fuelingStartDate: _toStr(json['fueling_start_date']),
      fuelingStopDate: _toStr(json['fueling_stop_date']),
      timeConsumption: _toStrN(json['time_consumption']),
      fuelingStartSoc: _toStrN(json['fueling_start_soc']),
      fuelingStopSoc: _toStrN(json['fueling_stop_soc']),
      branch: _toStr(json['branch']),
      company: _toStr(json['company']),
      addedBy: _toStrN(json['added_by']),
      addedDt: _toStrN(json['added_dt']),
      updatedDt: _toStrN(json['updated_dt']),
      updatedBy: _toStrN(json['updated_by']),
      removeStatus: _toStrN(json['remove_status']),
      fuelingBooth: _toStrN(json['fueling_booth']),
      fuelingVendor: _toStrN(json['fueling_vendor']),
    );
  }

  Map<String, dynamic> toJson() => {
    'expense_id': expenseId,
    'upload_id': uploadId,
    'transaction_date': transactionDate,
    'vehicle': vehicle,
    'fueling_type': fuelingType,
    'booth': booth,
    'gun_type': gunType,
    'vendor': vendor,
    'document_no': documentNo,
    'remark': remark,
    'quantity': quantity,
    'rate': rate,
    'amount': amount,
    'current_reading': currentReading,
    'pre_reading': preReading,
    'bill_file': billFile,
    'other_file': otherFile,
    'executive': executive,
    'driver': driver,
    'average_achieved': averageAchieved,
    'saving_achieved': savingAchieved,
    'cumulative_monthly_avg': cumulativeMonthlyAvg,
    'cumulative_monthly_saving': cumulativeMonthlySaving,
    'driver_exp': driverExp,
    'other_vehicle': otherVehicle,
    'avg_achived': avgAchived,
    'fueling_start_date': fuelingStartDate,
    'fueling_stop_date': fuelingStopDate,
    'time_consumption': timeConsumption,
    'fueling_start_soc': fuelingStartSoc,
    'fueling_stop_soc': fuelingStopSoc,
    'branch': branch,
    'company': company,
    'added_by': addedBy,
    'added_dt': addedDt,
    'updated_dt': updatedDt,
    'updated_by': updatedBy,
    'remove_status': removeStatus,
    'fueling_booth': fuelingBooth,
    'fueling_vendor': fuelingVendor,
  };
}