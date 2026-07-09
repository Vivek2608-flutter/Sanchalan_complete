// models/stoppagelist_model.dart
import 'dart:convert';

class StoppageList {
  final int id;
  final String name;
  final String stoppageCategory;
  final double radius;
  final String stoppageCode;
  final String suffix;
  final int? parentId;
  final double latitude;
  final double longitude;
  final String districtRegion;
  final String districtCode;
  final String stateCode;
  final String? towardsDirections;
  final String? nearbyLandmarks;
  final String? stoppageDescription;
  final String? bqsType;
  final int? noOfBqs;
  final String? alias;
  final String? newCode;
  final String wheelchairAccessible;
  final String stoppageStatus;
  final String approvalStatus;
  final String surveyStatus;
  final String shapeType;

  final List<String>? images;


  StoppageList({
    required this.id,
    required this.name,
    required this.stoppageCategory,
    required this.radius,
    required this.stoppageCode,
    required this.suffix,
    this.parentId,
    required this.latitude,
    required this.longitude,
    required this.districtRegion,
    required this.districtCode,
    required this.stateCode,
    this.towardsDirections,
    this.nearbyLandmarks,
    this.stoppageDescription,
    this.bqsType,
    this.noOfBqs,
    this.alias,
    this.newCode,
    required this.wheelchairAccessible,
    required this.stoppageStatus,
    required this.approvalStatus,
    required this.surveyStatus,
    required this.shapeType,

    this.images,

  });

  factory StoppageList.fromJson(Map<String, dynamic> json) {

    return StoppageList(
      id: json['id'],
      name: json['name'],
      stoppageCategory: json['stoppage_category'] ?? '',
      radius: double.tryParse(json['radius'].toString()) ?? 0,
      stoppageCode: json['stoppage_code'] ?? '',
      suffix: json['suffix'] ?? '',
      parentId: json['parent_id'] != null ? int.tryParse(json['parent_id'].toString()) : null,
      latitude: double.tryParse(json['latitude'].toString()) ?? 0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0,
      districtRegion: json['district_region'] ?? '',
      districtCode: json['district_code'] ?? '',
      stateCode: json['state_code'] ?? '',
      towardsDirections: json['towards_directions'],
      nearbyLandmarks: json['nearby_landmarks'],
      stoppageDescription: json['stoppage_description'],
      bqsType: json['bqs_type'],
      noOfBqs: json['no_of_bqs'],
      alias: json['alias'],
      newCode: json['new_code'],
      wheelchairAccessible: json['wheelchair_accessible'] ?? 'No',
      stoppageStatus: json['stoppage_status'] ?? '',
      approvalStatus: json['approval_status'] ?? '',
      surveyStatus: json['survey_status'] ?? '',
      shapeType: json['shape_type'] ?? '',
      images: (json['images'] != null && json['images'] is List) ? List<String>.from(json['images']) : [],

    );
  }
}
