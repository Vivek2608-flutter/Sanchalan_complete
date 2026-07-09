class PenaltyPoint {
  final int id;
  final int point;
  final String vehicle;
  final String type;
  final String depot;
  final String date;
  final String addedDate;
  final String pointPicture;
  final String incidentName;
  final String penaltyStatus;
  final String category;
  final String Remark;
  final String pointsRemark;
  final String closingRemark;
  final String closingDatetime;
  final String resolvedDays;
  final String closingDoc;
  final int project;
  final String tripId;
  final String Description;
  final String dutyName;
  String? recordType;

  PenaltyPoint({
    required this.id,
    required this.point,
    required this.vehicle,
    required this.type,
    required this.depot,
    required this.date,
    required this.addedDate,
    required this.pointPicture,
    required this.incidentName,
    required this.penaltyStatus,
    required this.category,
    required this.project,
    required this.Remark,
    required this.pointsRemark,
    required this.closingRemark,
    required this.closingDatetime,
    required this.resolvedDays,
    required this.closingDoc,
    required this.tripId,
    required this.Description,
    required this.dutyName,
    this.recordType,
  });

  factory PenaltyPoint.fromJson(Map<String, dynamic> json) {
    return PenaltyPoint(
      id: json['id'] ?? 0,
      point: json['point'] ?? 0,
      vehicle: json['vehicle'] ?? 'N/A',
      type: json['type'] ?? 'N/A',
      depot: json['depot'] ?? 'N/A',
      date: json['date'] ?? '',
      addedDate: json['added_date'] ?? '',
      pointPicture: json['point_picture'] ?? '',
      incidentName: json['incident_name'] ?? 'Unknown',
      penaltyStatus: json['penalty_Status'] ?? 'Open',
      category: json['category'] ?? '',
      project: json['project'] ?? 0,
      Remark: json['remark']?.toString() ?? '',
      pointsRemark: json['points_remark']?.toString() ?? '',
      closingRemark: json['closing_remark']?.toString() ?? '',
      closingDatetime: json['closing_datetime']?.toString() ?? '',
      resolvedDays: json['resolve_in_days']?.toString() ?? '',
      closingDoc: json['closing_doc']?.toString() ?? '',
      tripId: json['trip_id']?.toString() ?? '',
      Description: json['description']?.toString() ?? '',
      dutyName: json['duty_name']?.toString() ?? '',

    );
  }

  int get projectValue => project;

  /// Project 1
  bool get isProject1 => projectValue == 1;

  /// Project 2 or 3
  bool get isProject23 => projectValue == 2 || projectValue == 3;

  /// Project 2 or more
  bool get isProject2Plus => projectValue >= 2;
}
