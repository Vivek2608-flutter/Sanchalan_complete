class HeldUpReason {
  final int id;
  final String reason;
  final int count;
  final String? shift;

  HeldUpReason({required this.id, required this.reason, required this.count, this.shift});

  factory HeldUpReason.fromJson(Map<String, dynamic> json) {
    return HeldUpReason(
      id: json['id'] ?? 0,
      reason: json['reason'] ?? '',
      count: json['count'] ?? 0,
      shift: json['shift'],
    );
  }
}

class FleetSummary {
  final int totalActiveFleet;
  final int totalOnDuty;
  final int totalHeldUp;
  final List<HeldUpReason> heldUpReasons;

  FleetSummary({
    required this.totalActiveFleet,
    required this.totalOnDuty,
    required this.totalHeldUp,
    required this.heldUpReasons,
  });

  factory FleetSummary.fromJson(Map<String, dynamic> json) {
    return FleetSummary(
      totalActiveFleet: json['total_Active_fleet'] ?? 0,
      totalOnDuty: json['total_onduty_buses'] ?? 0,
      totalHeldUp: json['total_heldup_vehicle_count'] ?? 0,
      heldUpReasons: (json['heldup_vehicle_reasons'] as List)
          .map((e) => HeldUpReason.fromJson(e))
          .toList(),
    );
  }
}

class DutySummary {
  final int totalOnDuty;
  final int totalActualOutshed;
  final int totalHeldUp;
  final List<ShiftData> onDutyByShift;
  final List<ShiftData> actualOutshedByShift;
  final List<HeldUpReason> heldUpDetails;

  DutySummary({
    required this.totalOnDuty,
    required this.totalActualOutshed,
    required this.totalHeldUp,
    required this.onDutyByShift,
    required this.actualOutshedByShift,
    required this.heldUpDetails,
  });

  factory DutySummary.fromJson(Map<String, dynamic> json) {
    return DutySummary(
      totalOnDuty: json['on_duty_vehicles']['total'] ?? 0,
      totalActualOutshed: json['actual_outshedded_vehicles']['total'] ?? 0,
      totalHeldUp: json['heldup_vehicles']['total'] ?? 0,
      onDutyByShift: (json['on_duty_vehicles']['by_shift'] as List)
          .map((e) => ShiftData.fromJson(e))
          .toList(),
      actualOutshedByShift:
      (json['actual_outshedded_vehicles']['by_shift'] as List)
          .map((e) => ShiftData.fromJson(e))
          .toList(),
      heldUpDetails: (json['heldup_vehicles']['details'] as List)
          .map((e) => HeldUpReason.fromJson(e))
          .toList(),
    );
  }
}

class ShiftData {
  final String shift;
  final int count;

  ShiftData({required this.shift, required this.count});

  factory ShiftData.fromJson(Map<String, dynamic> json) {
    return ShiftData(
      shift: json['shift'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}



class VehicleDetails {
  final Vehicle vehicle;
  final List<Duty> duties;
  final List<SpareInfo> spareInfo;
  final List<Infraction> infractions;

  VehicleDetails({
    required this.vehicle,
    required this.duties,
    required this.spareInfo,
    required this.infractions,
  });

  factory VehicleDetails.fromJson(Map<String, dynamic> json) {
    return VehicleDetails(
      vehicle: Vehicle.fromJson(json['vehicle']),
      duties: (json['duties'] as List).map((d) => Duty.fromJson(d)).toList(),
      spareInfo: (json['spare_info'] as List)
          .map((s) => SpareInfo.fromJson(s))
          .toList(),
      infractions: (json['infractions'] as List)
          .map((i) => Infraction.fromJson(i))
          .toList(),
    );
  }
}
class Vehicle {
  final String registration;
  final String fuelType;

  Vehicle({required this.registration, required this.fuelType});

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      registration: json['registration'] ?? '',
      fuelType: json['fuel_type'] ?? '',
    );
  }
}
class Duty {
  final String shift;
  final String dutyName;
  final String status;
  final String? remarks;

  Duty({
    required this.shift,
    required this.dutyName,
    required this.status,
    this.remarks,
  });

  factory Duty.fromJson(Map<String, dynamic> json) {
    return Duty(
      shift: json['shift'] ?? '',
      dutyName: json['duty_name'] ?? '',
      status: json['status'] ?? '',
      remarks: json['remarks'],
    );
  }
}
class SpareInfo {
  final String shift;
  final String status;
  final String date;
  final String depot;

  SpareInfo({
    required this.shift,
    required this.status,
    required this.date,
    required this.depot,
  });

  factory SpareInfo.fromJson(Map<String, dynamic> json) {
    return SpareInfo(
      shift: json['shift'] ?? '',
      status: json['status'] ?? '',
      date: json['date'] ?? '',
      depot: json['depot'] ?? '',
    );
  }
}
class Infraction {
  final String id;
  final String date;
  final String description;
  final String? dutyId;
  final String? driver;
  final String? panulty;
  final String? status;
  final String? point;
  final String? pointPicture;
  final String? penalty;
  final String? pstatus;
  final String? resolveInDays;
  final String? closingDate;
  final String? closingRemark;
  final String? infractionType;
  final String? incident;

  Infraction({
    required this.id,
    required this.date,
    required this.description,
    this.dutyId,
    this.driver,
    this.panulty,
    this.status,
    this.point,
    this.pointPicture,
    this.penalty,
    this.pstatus,
    this.resolveInDays,
    this.closingDate,
    this.closingRemark,
    this.infractionType,
    this.incident,
  });

  factory Infraction.fromJson(Map<String, dynamic> json) {
    return Infraction(
      id: json['infraction_id']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      dutyId: json['duty_id']?.toString(),
      driver: json['driver']?.toString(),
      panulty: json['panulty']?.toString(),
      status: json['infraction_status']?.toString(),
      point: json['point']?.toString(),
      pointPicture: json['point_picture']?.toString(),
      penalty: json['penalty']?.toString(),
      pstatus: json['pstatus']?.toString(),
      resolveInDays: json['resolve_in_days']?.toString(),
      closingDate: json['closing_date']?.toString(),
      closingRemark: json['closing_remark']?.toString(),
      infractionType: json['infraction_type']?.toString(),
      incident: json['incident']?.toString(),
    );
  }

}





