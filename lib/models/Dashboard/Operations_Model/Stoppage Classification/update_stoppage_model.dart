class Stoppage {
  int id;
  String name;
  String stoppageCategory;
  double radius;
  String stoppageCode;
  String suffix;
  int parentId;
  String? parentName;
  // String latitude;
  // String longitude;
  final double latitude;
  final double longitude;
  String districtRegion;
  String districtCode;
  String stateCode;
  String towardsDirections;
  String nearbyLandmarks;
  String stoppageDescription;
  String bqsType;
  int noOfBqs;
  String alias;
  String newCode;
  String wheelchairAccessible;
  String stoppageStatus;
  String approvalStatus;
  String surveyStatus;
  String shapeType;
  String shapeCoordinates;
  String images;
  String planner;

  Stoppage({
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
    required this.districtRegion,
    required this.districtCode,
    required this.stateCode,
    required this.towardsDirections,
    required this.nearbyLandmarks,
    required this.stoppageDescription,
    required this.bqsType,
    required this.noOfBqs,
    required this.alias,
    required this.newCode,
    required this.wheelchairAccessible,
    required this.stoppageStatus,
    required this.approvalStatus,
    required this.surveyStatus,
    required this.shapeType,
    required this.shapeCoordinates,
    required this.images,
    required this.planner,
  });

  // JSON parsing
  factory Stoppage.fromJson(Map<String, dynamic> json) {
    return Stoppage(
      id: json['id'],
      name: json['name'],
      stoppageCategory: json['stoppage_category'],
      radius: (json['radius'] ?? 0).toDouble(),
      stoppageCode: json['stoppage_code'],
      suffix: json['suffix'],
      parentId: json['parent_id'],
      parentName: json['parent_name'],
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
      districtRegion: json['district_region'],
      districtCode: json['district_code'],
      stateCode: json['state_code'],
      towardsDirections: json['towards_directions'],
      nearbyLandmarks: json['nearby_landmarks'],
      stoppageDescription: json['stoppage_description'],
      bqsType: json['bqs_type'],
      noOfBqs: json['no_of_bqs'],
      alias: json['alias'],
      newCode: json['new_code'],
      wheelchairAccessible: json['wheelchair_accessible'],
      stoppageStatus: json['stoppage_status'],
      approvalStatus: json['approval_status'],
      surveyStatus: json['survey_status'],
      shapeType: json['shape_type'],
      shapeCoordinates: json['shape_coordinates'],
      images: json['images'],
      planner: json['planner'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stoppage_category': stoppageCategory,
      'radius': radius,
      'stoppage_code': stoppageCode,
      'suffix': suffix,
      'parent_id': parentId,
      'parent_name': parentName,
      'latitude': latitude,
      'longitude': longitude,
      'district_region': districtRegion,
      'district_code': districtCode,
      'state_code': stateCode,
      'towards_directions': towardsDirections,
      'nearby_landmarks': nearbyLandmarks,
      'stoppage_description': stoppageDescription,
      'bqs_type': bqsType,
      'no_of_bqs': noOfBqs,
      'alias': alias,
      'new_code': newCode,
      'wheelchair_accessible': wheelchairAccessible,
      'stoppage_status': stoppageStatus,
      'approval_status': approvalStatus,
      'survey_status': surveyStatus,
      'shape_type': shapeType,
      'shape_coordinates': shapeCoordinates,
      'images': images,
      'planner': planner,
    };
  }
}

