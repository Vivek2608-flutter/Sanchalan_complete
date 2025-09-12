class InfractionDetailsModel {
  final DepotDetail depotDetail;
  final Map<String, List<IncidentPoints>> incidentPoints;
  // final DutyDetail? dutyDetail; // ✅ Made nullable to handle missing data
  final List<DutyDetail> dutyDetail;

  InfractionDetailsModel({
    required this.depotDetail,
    required this.incidentPoints,
    required this.dutyDetail,
  });

  factory InfractionDetailsModel.fromJson(Map<String, dynamic> json) {
    print("✅ Raw API Response: $json"); // Debugging

    return InfractionDetailsModel(
      depotDetail: DepotDetail.fromJson(json['depot_detail']),
      // dutyDetail: json.containsKey('duty_detail') && json['duty_detail'] is Map<String, dynamic>
      //     ? DutyDetail.fromJson(json['duty_detail'])
      //     : null, // Handle missing or invalid `duty_detail`
      dutyDetail: json.containsKey('duty_detail') && json['duty_detail'] is List
          ? (json['duty_detail'] as List)
          .map((e) => DutyDetail.fromJson(e))
          .toList()
          : [],
      incidentPoints: json['incident_points'] is Map<String, dynamic>
          ? (json['incident_points'] as Map<String, dynamic>).map((key, value) {
        print("📌 Parsing Incident Points for Category: $key"); // Debugging

        return MapEntry(
          key,
          value is List<dynamic>
              ? value.map((e) => IncidentPoints.fromJson(e)).toList()
              : [],
        );
      })
          : {}, // Default to empty map if invalid
    );
  }

}

// ✅ DepotDetail Model
class DepotDetail {
  final String name;
  final double rate;
  final String concessioner;
  final String agency;
  final String type;
  final int project;

  DepotDetail({
    required this.name,
    required this.rate,
    required this.concessioner,
    required this.agency,
    required this.type,
    required this.project,
  });

  // factory DepotDetail.fromJson(Map<String, dynamic> json) {
  //   return DepotDetail(
  //     name: json['name'],
  //     // rate: (json['rate'] as num).toDouble(),
  //     rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
  //     concessioner: json['concessioner'],
  //     agency: json['agency'],
  //     type: json['type'],
  //     project: json['project'],
  //   );
  // }
  factory DepotDetail.fromJson(Map<String, dynamic> json) {
    return DepotDetail(
      name: json['name']?.toString() ?? "Unknown",
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      concessioner: json['concessioner']?.toString() ?? "N/A",
      agency: json['agency']?.toString() ?? "N/A",
      type: json['type']?.toString() ?? "N/A",
      project: json['project'] is int ? json['project'] : 0,
    );
  }

}

// ✅ IncidentPoints Model
class IncidentPoints {
  final int point;
  final int sno;
  final String incident;
  final bool penalty;
  final int penaltyAmount;


  IncidentPoints({
    required this.point,
    required this.sno,
    required this.incident,
    required this.penalty,
    required this.penaltyAmount,
  });

  // factory IncidentPoints.fromJson(Map<String, dynamic> json) {
  //   return IncidentPoints(
  //     point: int.tryParse(json['point'].toString()) ?? 0, // ✅ Converts String to int safely
  //     incident: json['incident'] ?? "Unknown Incident",
  //     penalty: json['penalty'] == "Yes", // ✅ Converts "Yes" / "No" to bool
  //     penaltyAmount: int.tryParse(json['penalty_amount'].toString()) ?? 0, // ✅ Converts String to int safely
  //   );
  // }
  factory IncidentPoints.fromJson(Map<String, dynamic> json) {
    return IncidentPoints(
      point: int.tryParse(json['point']?.toString() ?? '') ?? 0,
      sno: int.tryParse(json['sno']?.toString() ?? '') ?? 0,
      incident: json['incident']?.toString() ?? "Unknown Incident",
      penalty: json['penalty']?.toString() == "Yes",
      penaltyAmount: int.tryParse(json['penalty_amount']?.toString() ?? '') ?? 0,
    );
  }

}


// ✅ DutyDetail Model
class DutyDetail {
  final String dutyName;
  final String dutyId;
  final String DriverCode;

  DutyDetail({required this.dutyName, required this.dutyId, required this.DriverCode});

  factory DutyDetail.fromJson(Map<String, dynamic> json) {
    return DutyDetail(
      dutyName: json['duty_name']?.toString() ?? "",
      dutyId: json['duty_id']?.toString() ?? "",
      DriverCode: json['driverCode']?.toString() ?? "",
    );
  }

}
