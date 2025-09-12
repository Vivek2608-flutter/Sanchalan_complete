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


import 'dart:math';

class LocationModel {
  final int id;
  final double latitude;
  final double longitude;
  final String name;
  final String address;
  final String stoppageCode;
  final String SurveyStatus;
  final String ApprovedStatus;
  final double? distance; // distance in meters
  final double radius;
  final String shapeType;


  LocationModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.address,
    required this.stoppageCode,
    required this.SurveyStatus,
    required this.ApprovedStatus,
    this.distance,
    required this.radius,
    required this.shapeType,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
      name: json['name'] ?? 'Unknown',
      address: json['address'] ?? '',
      stoppageCode: json['stoppage_code'] ?? '',
      SurveyStatus: json['survey_status'] ?? '',
      ApprovedStatus: json['approval_status'] ?? '',
      radius: (json['radius'] ?? 200).toDouble(),
      shapeType: json['shape_type'] ?? '',

    );
  }
  LocationModel copyWith({double? distance}) {
    return LocationModel(
      id: id,
      latitude: latitude,
      longitude: longitude,
      name: name,
      stoppageCode: stoppageCode,
      SurveyStatus: SurveyStatus,
      ApprovedStatus: ApprovedStatus,
      distance: distance ?? this.distance, address: address,
      radius: radius,
      shapeType:shapeType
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

class District {
  final int districtId;
  final String districtName;
  final String districtCode;

  District({
    required this.districtId,
    required this.districtName,
    required this.districtCode,
  });

  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      districtId: json['district_id'],
      districtName: json['district_name'],
      districtCode: json['district_code'],
    );
  }
}



double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double R = 6371000; // Earth radius in meters
  final dLat = (lat2 - lat1) * pi / 180;
  final dLon = (lon2 - lon1) * pi / 180;
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * pi / 180) *
          cos(lat2 * pi / 180) *
          sin(dLon / 2) *
          sin(dLon / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return R * c; // Distance in meters
}

