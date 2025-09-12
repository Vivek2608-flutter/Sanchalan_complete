// class GateActivityModel {
//   final String status;
//   final String message;
//   final List<String> vehicles;
//
//   GateActivityModel({
//     required this.status,
//     required this.message,
//     required this.vehicles,
//   });
//
//   factory GateActivityModel.fromJson(Map<String, dynamic> json) {
//     return GateActivityModel(
//       status: json['status'] ?? 'unknown',
//       message: json['message'] ?? '',
//       vehicles: (json['vehicles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'status': status,
//       'message': message,
//       'vehicles': vehicles,
//     };
//   }
//
//   GateActivityModel copyWith({
//     String? status,
//     String? message,
//     List<String>? vehicles,
//   }) {
//     return GateActivityModel(
//       status: status ?? this.status,
//       message: message ?? this.message,
//       vehicles: vehicles ?? this.vehicles,
//     );
//   }
// }

class Vehicle {
  final String bus;
  final String status;
  final String shift;
  final String operationDate;
  final String DutyName;

  Vehicle({
    required this.bus,
    required this.status,
    required this.shift,
    required this.operationDate,
    required this.DutyName,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      bus: json['bus'] ?? '',
      status: json['status'] ?? '',
      shift: json['shift'] ?? '',
      operationDate: json['operation_date'] ?? '',
      DutyName: json['duty_name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bus': bus,
      'status': status,
      'shift': shift,
      'operation_date': operationDate,
      'duty_name': DutyName,
    };
  }
}

class GateActivityModel {
  final String status;
  final String message;
  final List<Vehicle> vehicles;

  GateActivityModel({
    required this.status,
    required this.message,
    required this.vehicles,
  });

  factory GateActivityModel.fromJson(Map<String, dynamic> json) {
    return GateActivityModel(
      status: json['status'] ?? 'unknown',
      message: json['message'] ?? '',
      vehicles: (json['vehicles'] as List<dynamic>?)
          ?.map((e) => Vehicle.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'vehicles': vehicles.map((v) => v.toJson()).toList(),
    };
  }

  GateActivityModel copyWith({
    String? status,
    String? message,
    List<Vehicle>? vehicles,
  }) {
    return GateActivityModel(
      status: status ?? this.status,
      message: message ?? this.message,
      vehicles: vehicles ?? this.vehicles,
    );
  }
}

