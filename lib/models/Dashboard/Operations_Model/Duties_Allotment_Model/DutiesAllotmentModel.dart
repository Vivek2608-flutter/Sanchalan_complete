// class DutyModel {
//   final String dutyId;
//   final String dutyName;
//   final String status;
//   final double km;
//   final String shift;
//
//   DutyModel({
//     required this.dutyId,
//     required this.dutyName,
//     required this.status,
//     required this.km,
//     required this.shift,
//   });
//
//   factory DutyModel.fromJson(Map<String, dynamic> json) {
//     return DutyModel(
//       dutyId: json['duty_id']?.toString() ?? "",
//       dutyName: json['duty_name']?.toString() ?? "",
//       status: json['status']?.toString() ?? "",
//       km: (json['km'] != null) ? double.tryParse(json['km'].toString()) ?? 0.0 : 0.0,
//       shift: json['shift']?.toString() ?? "",
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'duty_id': dutyId,
//       'duty_name': dutyName,
//       'status': status,
//       'km': km,
//       'shift': shift,
//     };
//   }
// }

class DutyModel {
  final String dutyId;
  final String dutyName;
  final String status;
  final double km;
  final String shift;
  final String? bus;
  final Map<String, dynamic>? driverInfo;
  final Map<String, dynamic>? conductorInfo;

  DutyModel({
    required this.dutyId,
    required this.dutyName,
    required this.status,
    required this.km,
    required this.shift,
    this.bus,
    this.driverInfo,
    this.conductorInfo,
  });

  factory DutyModel.fromJson(Map<String, dynamic> json) {
    return DutyModel(
      dutyId: json['duty_id']?.toString() ?? "",
      dutyName: json['duty_name']?.toString() ?? "",
      status: json['status']?.toString() ?? "",
      km: (json['km'] != null) ? double.tryParse(json['km'].toString()) ?? 0.0 : 0.0,
      shift: json['shift']?.toString() ?? "",
      bus: json['bus']?.toString(),
      driverInfo: json['driver_info'] as Map<String, dynamic>?,
      conductorInfo: json['conductor_info'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'duty_id': dutyId,
      'duty_name': dutyName,
      'status': status,
      'km': km,
      'shift': shift,
      'bus': bus,
      'driver_info': driverInfo,
      'conductor_info': conductorInfo,
    };
  }
}


class VehicleModel {
  final String vehicleId;
  final String registration;
  final String fuelType;

  VehicleModel({
    required this.vehicleId,
    required this.registration,
    required this.fuelType,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      vehicleId: json['vehicle_id']?.toString() ?? "",
      registration: json['registration']?.toString() ?? "",
      fuelType: json['fuel_type']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicle_id': vehicleId,
      'registration': registration,
      'fuel_type': fuelType,
    };
  }
}

// Driver Model
class DriverModel {
  final String driverId;
  final String driverCode;
  final String driverName;
  final String driverDepotCode;
  final String branch;

  DriverModel({
    required this.driverId,
    required this.driverCode,
    required this.driverDepotCode,
    required this.driverName,
    required this.branch,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      driverId: json['driver_id']?.toString() ?? "",
      driverCode: json['driver_code']?.toString() ?? "",
      driverDepotCode: json['driver_depot_code']?.toString() ?? "",
      driverName: json['driver_name']?.toString() ?? "",
      branch: json['branch']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driver_id': driverId,
      'driver_code': driverCode,
      'driver_depot_code': driverDepotCode,
      'driver_name': driverName,
      'branch': branch,
    };
  }
}


// Driver Model
class ConductorModel {
  final String conductorId;
  final String conductorName;
  final String conductorToken;
  final String conductorType;
  final String conductorbranch;

  ConductorModel({
    required this.conductorId,
    required this.conductorName,
    required this.conductorToken,
    required this.conductorType,
    required this.conductorbranch,
  });

  factory ConductorModel.fromJson(Map<String, dynamic> json) {
    return ConductorModel(
      conductorId: json['id']?.toString() ?? "",
      conductorName: json['name']?.toString() ?? "",
      conductorToken: json['token_no']?.toString() ?? "",
      conductorType: json['type']?.toString() ?? "",
      conductorbranch: json['branch']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': conductorId,
      'name': conductorName,
      'token_no': conductorToken,
      'type': conductorType,
      'branch': conductorbranch,
    };
  }
}

//ETMs Model

class EtmModel {
  final String id;
  final String deviceModel;
  final String deviceSerialNo;
  final String depotName;
  final String depotCode;
  final String mid;
  final String version;
  final String typeName;
  final String vendorName;
  final String updatedAt;
  final String status;

  EtmModel({
    required this.id,
    required this.deviceModel,
    required this.deviceSerialNo,
    required this.depotName,
    required this.depotCode,
    required this.mid,
    required this.version,
    required this.typeName,
    required this.vendorName,
    required this.updatedAt,
    required this.status,
  });

  factory EtmModel.fromJson(Map<String, dynamic> json) {
    return EtmModel(
      id: json['id']?.toString() ?? "",
      deviceModel: json['device_model']?.toString() ?? "",
      deviceSerialNo: json['device_serial_no']?.toString() ?? "",
      depotName: json['depot_name']?.toString() ?? "",
      depotCode: json['depot_code']?.toString() ?? "",
      mid: json['mid']?.toString() ?? "",
      version: json['version']?.toString() ?? "",
      typeName: json['type_name']?.toString() ?? "",
      vendorName: json['vendor_name']?.toString() ?? "",
      updatedAt: json['updated_at']?.toString() ?? "",
      status: json['status']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_model': deviceModel,
      'device_serial_no': deviceSerialNo,
      'depot_name': depotName,
      'depot_code': depotCode,
      'mid': mid,
      'version': version,
      'type_name': typeName,
      'vendor_name': vendorName,
      'updated_at': updatedAt,
      'status': status,
    };
  }
}

///Marshal Models
class MarshalModel {
  final String id;
  final String tokenNo;
  final String name;

  MarshalModel({
    required this.id,
    required this.tokenNo,
    required this.name,
  });

  factory MarshalModel.fromJson(Map<String, dynamic> json) {
    return MarshalModel(
      id: json['id']?.toString() ?? "",
      tokenNo: json['token_no']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'token_no': tokenNo,
      'name': name,
    };
  }
}

