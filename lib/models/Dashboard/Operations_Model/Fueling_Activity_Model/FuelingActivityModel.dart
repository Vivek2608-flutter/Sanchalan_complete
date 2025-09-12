// class FuelingActivityModel {
//   final String dutyId;
//   final String bus;
//   final String shift;
//   final String driver;
//   final String fuelType;
//
//   FuelingActivityModel({
//     required this.dutyId,
//     required this.bus,
//     required this.shift,
//     required this.driver,
//     required this.fuelType,
//   });
//
//   factory FuelingActivityModel.fromJson(Map<String, dynamic> json) {
//     return FuelingActivityModel(
//       dutyId: json['duty_id'] ?? "",
//       bus: json['bus'] ?? "",
//       shift: json['shift'] ?? "",
//       driver: json['driver_name'] ?? "",
//       fuelType: json['fuel_type'] ?? "",
//     );
//   }
//
//   // Map<String, dynamic> toJson() {
//   //   return {
//   //     'duty_id': dutyId,
//   //     'bus': bus,
//   //     'shift': shift,
//   //     'driver_name': driver,
//   //     'fuel_type': fuelType,
//   //   };
//   // }
// }


// Vehicle Model
class VehicleModel {
  final String vehicleId;
  final String registration;
  final String fuelType;
  final String DriverName;
  final String DriverId;
  final String DriverCode;
  final String DriverDepotCode;

  VehicleModel({
    required this.vehicleId,
    required this.registration,
    required this.fuelType,
    required this.DriverId,
    required this.DriverName,
    required this.DriverCode,
    required this.DriverDepotCode,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      vehicleId: json['vehicle_id']?.toString() ?? "",
      registration: json['registration']?.toString() ?? "",
      fuelType: json['fuel_type']?.toString() ?? "",
      DriverId: json['driver_id']?.toString() ?? "",
      DriverCode: json['driver_code']?.toString() ?? "",
      DriverDepotCode: json['driver_depot_code']?.toString() ?? "",
      DriverName: json['driver_name']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicle_id': vehicleId,
      'registration': registration,
      'fuel_type': fuelType,
      'driver_id': DriverId,
      'driver_code': DriverCode,
      'driver_depot_code': DriverDepotCode,
      'driver_name': DriverName,
    };
  }
}

// Fueling Vendor Model
class FuelingVendorModel {
  final String vendorId;
  final String vendorName;
  final String vendorCompany;
  final String vendorDepot;

  FuelingVendorModel({
    required this.vendorId,
    required this.vendorName,
    required this.vendorCompany,
    required this.vendorDepot,
  });

  factory FuelingVendorModel.fromJson(Map<String, dynamic> json) {
    return FuelingVendorModel(
      vendorId: json['id']?.toString() ?? "",
      vendorName: json['name']?.toString() ?? "",
      vendorCompany: json['company']?.toString() ?? "",
      vendorDepot: json['depot']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': vendorId,
      'name': vendorName,
      'company': vendorCompany,
      'depot': vendorDepot,
    };
  }
}

// Driver Model
class DriverModel {
  final String driverId;
  final String driverCode;
  final String driverDepotCode;
  final String driverName;

  DriverModel({
    required this.driverId,
    required this.driverCode,
    required this.driverDepotCode,
    required this.driverName,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      driverId: json['driver_id']?.toString() ?? "",
      driverCode: json['driver_code']?.toString() ?? "",
      driverDepotCode: json['driver_depot_code']?.toString() ?? "",
      driverName: json['driver_name']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driver_id': driverId,
      'driver_code': driverCode,
      'driver_depot_code': driverDepotCode,
      'driver_name': driverName,
    };
  }
}

// Fueling Booth Model
class FuelingBoothModel {
  final String boothId;
  final String boothno;
  final String boothCode;
  final String boothType;

  FuelingBoothModel({
    required this.boothId,
    required this.boothno,
    required this.boothCode,
    required this.boothType,
  });

  factory FuelingBoothModel.fromJson(Map<String, dynamic> json) {
    return FuelingBoothModel(
      boothId: json['id']?.toString() ?? "",
      boothno: json['no']?.toString() ?? "",
      boothCode: json['code']?.toString() ?? "",
      boothType: json['booth_type']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': boothId,
      'no': boothno,
      'code': boothCode,
      'booth_type': boothType,
    };
  }
}

