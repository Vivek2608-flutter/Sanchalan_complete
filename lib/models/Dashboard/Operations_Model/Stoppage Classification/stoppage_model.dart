import 'dart:convert';
import 'dart:math';



class LocationModel {
  final int id;
  final String name;
  final String stoppageCategory;
  final double radius;
  final String stoppageCode;
  final String suffix;
  final int parentId;
  final String? parentName;
  final double latitude;
  final double longitude;
  final String address;
  final String districtRegion;
  final String districtCode;
  final String? stateCode;
  final String towardsDirections;
  final String nearbyLandmarks;
  final String? stoppageDescription;
  final String bqsType;
  final int noOfBqs;
  final String alias;
  final String newCode;
  final String wheelchairAccessible;
  final String stoppageStatus;
  final String shapeCoordinates;
  final String SurveyStatus;
  final String ApprovedStatus;
  final double? distance;
  final String images;
  final String? planner;
  final String shapeType;

  LocationModel({
    required this.id,
    required this.name,
    required this.stoppageCategory,
    required this.radius,
    required this.stoppageCode,
    required this.suffix,
    required this.parentId,
    this.parentName,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.districtRegion,
    required this.districtCode,
    this.stateCode,
    required this.towardsDirections,
    required this.nearbyLandmarks,
    this.stoppageDescription,
    required this.bqsType,
    required this.noOfBqs,
    required this.alias,
    required this.newCode,
    required this.wheelchairAccessible,
    required this.stoppageStatus,
    required this.shapeCoordinates,
    required this.SurveyStatus,
    required this.ApprovedStatus,
    this.distance,
    required this.images,
    this.planner,
    required this.shapeType,
  });

  /// Decode nearbyLandmarks to a list
  List<String> get nearbyLandmarksList {
    try {
      final decoded = jsonDecode(nearbyLandmarks);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Decode shapeCoordinates to a list of maps
  List<Map<String, dynamic>> get shapeCoordinatesList {
    try {
      final decoded = jsonDecode(shapeCoordinates);
      if (decoded is List) return List<Map<String, dynamic>>.from(decoded);
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Decode images to a list of strings
  List<String> get imagesList {
    try {
      final decoded = jsonDecode(images);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
      return [];
    } catch (e) {
      return [];
    }
  }

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? 'Unknown',
      stoppageCategory: json['stoppage_category'] ?? '',
      radius: (json['radius'] ?? 200).toDouble(),
      stoppageCode: json['stoppage_code'] ?? '',
      suffix: json['suffix'] ?? '',
      parentId: int.tryParse(json['parent_id']?.toString() ?? '0') ?? 0,
      parentName: json['parent_name'],
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
      address: json['address'] ?? '',
      districtRegion: json['district_region'] ?? '',
      districtCode: json['district_code'] ?? '',
      stateCode: json['state_code'],
      towardsDirections: json['towards_directions'] ?? '',
      nearbyLandmarks: (json['nearby_landmarks'] is List)
          ? jsonEncode(json['nearby_landmarks'])
          : (json['nearby_landmarks']?.toString() ?? ''),
      stoppageDescription: json['stoppage_description'],
      bqsType: json['bqs_type'] ?? '',
      noOfBqs: int.tryParse(json['no_of_bqs']?.toString() ?? '0') ?? 0,
      alias: json['alias'] ?? '',
      newCode: json['new_code'] ?? '',
      wheelchairAccessible: json['wheelchair_accessible'] ?? '',
      stoppageStatus: json['stoppage_status'] ?? '',
      shapeCoordinates: json['shape_coordinates'] ?? '[]',
      SurveyStatus: json['survey_status'] ?? '',
      ApprovedStatus: json['approval_status'] ?? '',
      distance: null,
      images: (json['images'] is List)
          ? jsonEncode(json['images'])
          : (json['images']?.toString() ?? '[]'),
      planner: json['planner'],
      shapeType: json['shape_type'] ?? '',
    );
  }

  LocationModel copyWith({
    int? id,
    String? name,
    String? stoppageCategory,
    double? radius,
    String? stoppageCode,
    String? suffix,
    int? parentId,
    String? parentName,
    double? latitude,
    double? longitude,
    String? address,
    String? districtRegion,
    String? districtCode,
    String? stateCode,
    String? towardsDirections,
    String? nearbyLandmarks,
    String? stoppageDescription,
    String? bqsType,
    int? noOfBqs,
    String? alias,
    String? newCode,
    String? wheelchairAccessible,
    String? stoppageStatus,
    String? shapeCoordinates,
    String? SurveyStatus,
    String? ApprovedStatus,
    double? distance,
    String? images,
    String? planner,
    String? shapeType,
  }) {
    return LocationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      stoppageCategory: stoppageCategory ?? this.stoppageCategory,
      radius: radius ?? this.radius,
      stoppageCode: stoppageCode ?? this.stoppageCode,
      suffix: suffix ?? this.suffix,
      parentId: parentId ?? this.parentId,
      parentName: parentName ?? this.parentName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      districtRegion: districtRegion ?? this.districtRegion,
      districtCode: districtCode ?? this.districtCode,
      stateCode: stateCode ?? this.stateCode,
      towardsDirections: towardsDirections ?? this.towardsDirections,
      nearbyLandmarks: nearbyLandmarks ?? this.nearbyLandmarks,
      stoppageDescription: stoppageDescription ?? this.stoppageDescription,
      bqsType: bqsType ?? this.bqsType,
      noOfBqs: noOfBqs ?? this.noOfBqs,
      alias: alias ?? this.alias,
      newCode: newCode ?? this.newCode,
      wheelchairAccessible: wheelchairAccessible ?? this.wheelchairAccessible,
      stoppageStatus: stoppageStatus ?? this.stoppageStatus,
      shapeCoordinates: shapeCoordinates ?? this.shapeCoordinates,
      SurveyStatus: SurveyStatus ?? this.SurveyStatus,
      ApprovedStatus: ApprovedStatus ?? this.ApprovedStatus,
      distance: distance ?? this.distance,
      images: images ?? this.images,
      planner: planner ?? this.planner,
      shapeType: shapeType ?? this.shapeType,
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

