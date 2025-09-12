// class LocationModel {
//   final double latitude;
//   final double longitude;
//   final String address;
//   String? name; // optional
//   String? note; // optional
//
//   LocationModel({
//     required this.latitude,
//     required this.longitude,
//     required this.address,
//     this.name,
//     this.note,
//   });
// }


class LocationModel {
  final int id;
  final double latitude;
  final double longitude;
  final String name;
  final String address;
  final String stoppageCode;

  LocationModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.address,
    required this.stoppageCode,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
      name: json['name'] ?? 'Unknown',
      address: json['address'] ?? '',
      stoppageCode: json['stoppage_code'] ?? '',
    );
  }
}

class LocationImage {
  String path; // local file path
  double latitude;
  double longitude;
  final String? locationDetails;

  LocationImage({
    required this.path,
    required this.latitude,
    required this.longitude,
    this.locationDetails,
  });
}

