class InfractionActivityModel {
  final String status;
  final String message;
  final List<Vehicle> vehicles;

  InfractionActivityModel({
    required this.status,
    required this.message,
    required this.vehicles,
  });

  factory InfractionActivityModel.fromJson(Map<String, dynamic> json) {
    List<Vehicle> vehiclesList = [];
    json.forEach((key, value) {
      if (key != 'status' && key != 'message') {
        vehiclesList.add(Vehicle.fromJson(value));
      }
    });

    return InfractionActivityModel(
      status: json['status'],
      message: json['message'],
      vehicles: vehiclesList,
    );
  }
}

class Vehicle {
  final int vehicleId;
  final String registration;
  final String date;
  final String status;
  final String? remarks;

  Vehicle({
    required this.vehicleId,
    required this.registration,
    required this.date,
    required this.status,
    required this.remarks,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      vehicleId: json['id'] ?? 0,
      registration: json['vehicle']?? '',
      date: json['date'] ?? '',
      status:json['status'] ?? '',
      remarks:json['remark']
    );
  }
}
