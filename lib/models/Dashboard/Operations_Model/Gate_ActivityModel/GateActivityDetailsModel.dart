class GateActivityDetailsModel {
  final String dutyId;
  final String bus;
  final String startPoint;
  final String outSheddingTime;
  final String inSheddingTime;
  final String shift;
  final String driver;
  final String conductor;
  final String scheduleCode;
  final String type;
  final String? actOutSheddingKm; // Nullable
  final String? actInSheddingKm;   // Nullable
  final String? OutTemp;
  final String? InTemp;
  final String? actOutSheddingSoc; // Nullable
  final String? actInSheddingSoc;
  final String? OperationDate;
  final String DriverPhoto;
  final String ConductorPhoto;
  final String fuelType;
  final String ETM;
  final String ETMStatus;
  final List<LateOutReason> lateOutReasons;


  GateActivityDetailsModel({
    required this.dutyId,
    required this.bus,
    required this.startPoint,
    required this.outSheddingTime,
    required this.inSheddingTime,
    required this.shift,
    required this.driver,
    required this.conductor,
    required this.scheduleCode,
    required this.type,
    this.actOutSheddingKm, // Allow null values
    this.actInSheddingKm,  // Allow null values
    this.OutTemp,
    this.InTemp,
    this.OperationDate,
    this.actOutSheddingSoc,
    this.actInSheddingSoc,
    required this.DriverPhoto,
    required this.ConductorPhoto,
    required this.fuelType,
    required this.ETM,
    required this.ETMStatus,
    required this.lateOutReasons,
  });

  factory GateActivityDetailsModel.fromJson(Map<String, dynamic> json) {
    return GateActivityDetailsModel(
      dutyId: json['duty_id']?? '',
      bus: json['bus']?? '',
      startPoint: json['start_point']?? '',
      outSheddingTime: json['out_shedding_time']?? '',
      inSheddingTime: json['in_shedding_time']?? '',
      shift: json['shift']?? '',
      driver: json['driver']?? '',
      conductor: json['conductor'] ?? "",
      scheduleCode: json['schedule_code']?? '',
      type: json['type']?? '',
      actOutSheddingKm: json['act_out_shedding_km']?.toString(), // Convert null safely
      actInSheddingKm: json['act_in_shedding_km']?.toString(),   // Convert null safely
      OutTemp:json['out_temp']?.toString(),
      InTemp:json['in_temp']?.toString(),
      OperationDate: json['operation_date']?.toString(),
      actOutSheddingSoc: json['act_out_shedding_soc']?.toString(),
      actInSheddingSoc: json['act_in_shedding_soc']?.toString(),
      DriverPhoto: json['driver_pic'].toString(),
      ConductorPhoto: json['conductor_pic'].toString(),
      fuelType: json['fuel_type'].toString(),
      ETM: json['etm'].toString(),
      ETMStatus: json['etm_status'].toString(),
      lateOutReasons: (json['late_out_reasons'] as List<dynamic>?)
          ?.map((e) => LateOutReason.fromJson(e))
          .toList() ??
          [],
    );
  }


}

class LateOutReason {
  final String id;
  final String reason;

  LateOutReason({required this.id, required this.reason});

  factory LateOutReason.fromJson(Map<String, dynamic> json) {
    return LateOutReason(
      id: json['id'].toString(),
      reason: json['reason'] ?? '',
    );
  }
}

