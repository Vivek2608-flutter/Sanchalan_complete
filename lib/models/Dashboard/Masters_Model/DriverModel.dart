import 'dart:ui';

class Driver {
  int driverId;
  int company;
  final String branch;
  final String driverStatus;
  final String driverAllotment;
  final bool isOtpVerified;
  final bool isDriverVerified;
  final String driverDepotCode;
  final String driverCode;
  final String driverName;
  final String driverLicenseNo;
  final String driverVerification;
  final String fatherName;
  final String driverMobile;
  String dob;
  String validTill;
  String employmentDate;
  final String aadhaarCard;
  final String photoFile;
  final String aadhaarCardPhoto;
  final String aadhaarCardPhotoBack;
  final String licencePhoto;

  Driver({
    required this.driverId,
    required this.company,
    required this.branch,
    required this.driverStatus,
    required this.driverAllotment,
    required this.isOtpVerified,
    required this.isDriverVerified,
    required this.driverDepotCode,
    required this.driverCode,
    required this.driverName,
    required this.driverLicenseNo,
    required this.driverVerification,
    required this.fatherName,
    required this.driverMobile,
    required this.dob,
    required this.validTill,
    required this.employmentDate,
    required this.aadhaarCard,
    required this.photoFile,
    required this.aadhaarCardPhoto,
    required this.aadhaarCardPhotoBack,
    required this.licencePhoto,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    print("Parsing Driver from JSON: $json");
    return Driver(
      driverStatus: json['driver_status'] ?? '',
      driverAllotment: json['driver_allotment'] ?? '',
      isOtpVerified: json['is_otp_verified'] == 1,
      isDriverVerified: json['is_driver_verified'] == 1,
      driverDepotCode: json['driver_depot_code'] ?? '',
      // driverId: json['driver_id'] ?? '',
      // company: json['company'] ?? '',
      driverId: json['driver_id'] is int ? json['driver_id'] : int.tryParse(json['driver_id'] ?? '0') ?? 0,
      company: json['company'] is int ? json['company'] : int.tryParse(json['company'] ?? '0') ?? 0,
      branch: json['branch'] ?? '',
      driverCode: json['driver_code'] ?? '',
      driverName: json['driver_name'] ?? '',
      driverLicenseNo: json['driver_licence_no'] ?? '',
      driverVerification: json['driver_verification'] ?? '',
      fatherName: json['father_name'] ?? '',
      driverMobile: json['driver_mobile'] ?? '',
      dob: json['dob'] ?? '',
      validTill: json['valid_till'] ?? '',
      employmentDate: json['employment_date'] ?? '',
      aadhaarCard: json['adhar_card'] ?? '',
      photoFile: json['photo_file'] ?? '',
      aadhaarCardPhoto: json['adhar_card_photo'] ?? '',
      aadhaarCardPhotoBack: json['adhar_card_photo_back'] ?? '',
      licencePhoto: json['licence_photo'] ?? '',
    );
  }

  // Factory constructor for mapping specific API responses into Driver
  factory Driver.fromResponse(Map<String, dynamic> response) {
    return Driver(
      // driverId: response['id'] ?? 0,  // Ensure it's an integer, default to 0 if missing
      // company: response['company']?? 0,
      // driverId: response['id'] is int ? response['id'] : int.tryParse(response['id']?.toString() ?? '0') ?? 0,
      // company: response['company'] is int ? response['company'] : int.tryParse(response['company']?.toString() ?? '0') ?? 0,
      driverId: int.tryParse(response['id']?.toString() ?? '0') ?? 0,
      company: int.tryParse(response['company']?.toString() ?? '0') ?? 0,
      branch: response['branch']??'',
      driverName: response['driver_name'] ?? '',
      fatherName: response['father_name'] ?? '',
      driverMobile: response['driver_mobile'] ?? '',
      driverLicenseNo: response['driver_licence_no'] ?? '',
      driverDepotCode: response['driver_depot_code'] ?? '',
      aadhaarCard: response['aadhaar_card'] ?? '',
      dob: response['dob'] ?? '',
      validTill: response['valid_till'] ?? '',
      employmentDate: response['employment_date'] ?? '',
      driverVerification: response['driver_verification'] ?? '',
      isOtpVerified: response['is_otp_verified'] ?? false,
      driverStatus: response['driver_status'] ?? '',
      driverAllotment: response['driver_allotment'] ?? '',
      isDriverVerified: response['is_driver_verified'] == 1,
      driverCode: response['driver_code'] ?? '',
      photoFile: response['photo_file'] ?? '',
      aadhaarCardPhoto: response['aadhaar_card_photo'] ?? '',
      aadhaarCardPhotoBack: response['aadhaar_card_photo_back'] ?? '',
      licencePhoto: response['licence_photo'] ?? '',
    );
  }

  // Method to check if specific fields are empty
  bool hasEmptyFields(List<String> requiredFields) {
    final fieldMap = {
      'driverStatus': driverStatus,
      'driverAllotment': driverAllotment,
      'driverDepotCode': driverDepotCode,
      'driverCode': driverCode,
      'driverName': driverName,
      'driverLicenseNo': driverLicenseNo,
      'driverVerification': driverVerification,
      'fatherName': fatherName,
      'driverMobile': driverMobile,
      'dob': dob,
      'validTill': validTill,
      'employmentDate': employmentDate,
      'aadhaarCard': aadhaarCard,
      'photoFile': photoFile,
      'aadhaarCardPhoto': aadhaarCardPhoto,
      'aadhaarCardPhotoBack': aadhaarCardPhotoBack,
      'licencePhoto': licencePhoto,
    };

    // Check if any required field is empty or null
    return requiredFields.any((field) => fieldMap[field] == null || fieldMap[field]!.isEmpty);
  }
}

class ButtonDetails {
  final String label;
  final bool hasPendingBadge;
  final bool hasVerifyBadge;
  final Color buttonColor;

  ButtonDetails({
    required this.label,
    required this.hasPendingBadge,
    required this.hasVerifyBadge,
    required this.buttonColor,
  });
}
