class VehicleData {
  final int totalCount;
  final int fleetCount;
  final Map<String, ShiftData> spareByShift;
  final Map<String, ShiftData> outsheddedByShift;
  final Map<String, ShiftData> insheddedByShift;

  VehicleData({
    this.totalCount = 0,
    this.fleetCount = 0,
    this.spareByShift = const {},
    this.outsheddedByShift = const {},
    this.insheddedByShift = const {},
  });

  factory VehicleData.fromApiResponse(Map<String, dynamic> json, String type) {
    switch (type) {
      case 'fleetcount':
        return VehicleData(
          fleetCount: json['total_Active_fleet'] ?? 0,
        );

      case 'spare':
        return VehicleData(
          totalCount: json['total_count'] ?? 0,
          spareByShift: _parseShiftDataMap(json['spare_vehicles_by_shift']),
        );

      case 'outshedded':
        return VehicleData(
          outsheddedByShift: _parseShiftDataMap(json['outshedded_vehicles_by_shift']),
          insheddedByShift: _parseShiftDataMap(json['inshedded_vehicles_by_shift']),
        );

      default:
        return VehicleData();
    }
  }

  // Helper to parse Map<String, dynamic> to Map<String, ShiftData>
  static Map<String, ShiftData> _parseShiftDataMap(Map<String, dynamic>? json) {
    if (json == null) return {};
    return json.map((key, value) {
      if (value is Map<String, dynamic>) {
        return MapEntry(key, ShiftData.fromJson(value));
      } else {
        throw Exception("Unexpected type in shift data: ${value.runtimeType}");
      }
    });
  }
}

class ShiftData {
  final int count;
  final List<String> vehicles;

  ShiftData({
    required this.count,
    required this.vehicles,
  });

  factory ShiftData.fromJson(Map<String, dynamic> json) {
    return ShiftData(
      count: json['count'] ?? 0,
      vehicles: List<String>.from(json['vehicles'] ?? []),
    );
  }
}
