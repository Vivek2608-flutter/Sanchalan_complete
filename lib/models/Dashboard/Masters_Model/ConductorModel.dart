import 'dart:ui';

class Conductor   {
  final int conductorId;
  final String conductorStatus;
  final String conductorAllotment;
  final bool isOtpVerified;
  final String isConductorVerified;
  final String conductorLicenseNo;
  final String conductorName;
  final String conductorTokenNumber;
  final String conductorVerification;
  final String fatherName;
  final String conductorMobile;
  final String conductorBranchName;
  String dob;
  String validTill;
  String employmentDate;
  String workingType;
  final String aadhaarCard;
  final String photoFile;
  final String aadhaarCardPhoto;
  final String aadhaarCardPhotoBack;
  final String licensePhoto;

  Conductor({
    required this.conductorId,
    required this.conductorStatus,
    required this.conductorAllotment,
    required this.isOtpVerified,
    required this.isConductorVerified,
    required this.conductorLicenseNo,
    required this.conductorName,
    required this.conductorTokenNumber,
    required this.conductorVerification,
    required this.fatherName,
    required this.conductorBranchName,
    required this.conductorMobile,
    required this.dob,
    required this.validTill,
    required this.employmentDate,
    required this.workingType,
    required this.aadhaarCard,
    required this.photoFile,
    required this.aadhaarCardPhoto,
    required this.aadhaarCardPhotoBack,
    required this.licensePhoto,
  });

  // Factory method to parse JSON
  factory Conductor.fromJson(Map<String, dynamic> json) {
    return Conductor(
      conductorId: json['id'] is int ? json['id'] : int.tryParse(json['id'] ?? '0') ?? 0,
      conductorStatus: json['status'] ?? '',
      conductorAllotment: json['conductor_allotment'] ?? '',
       isOtpVerified: json['is_otp_verified'] == 'Yes',
      // isOtpVerified: json['is_otp_verified'] is bool
      //     ? json['is_otp_verified']
      //     : (json['is_otp_verified'].toString().toLowerCase() == 'true' || json['is_otp_verified'] ==1 ),
      isConductorVerified: json['is_conductor_verified'] ?? '',
      conductorLicenseNo: json['conductor_licence_no'] ?? '',
      conductorName: json['name'] ?? '',
      conductorTokenNumber: json['token_no'] ?? '',
      conductorBranchName: json['branch'] ?? '',
      conductorVerification: json['conductor_verification'] ?? '',
      fatherName: json['father_name'] ?? '',
      conductorMobile: json['mobile_no'] ?? '',
      dob: json['dob'] ?? '',
      validTill: json['valid_till'] ?? '',
      employmentDate: json['joining_dt'] ?? '',
      workingType: json['type'] ?? '',
      aadhaarCard: json['adhar_card'] ?? '',
      photoFile: json['photo_file'] ?? '',
      aadhaarCardPhoto: json['aadhaar_file_front'] ?? '',
      aadhaarCardPhotoBack: json['aadhaar_file_back'] ?? '',
      licensePhoto: json['conductor_license'] ?? '',
    );
  }

  // Method to check if specific fields are empty
  bool hasEmptyFields(List<String> requiredFields) {
    final fieldMap = {
      'conductorStatus': conductorStatus,
      'conductorAllotment': conductorAllotment,
      'conductorLicenseNo': conductorLicenseNo,
      'conductorName': conductorName,
      'conductorTokenNumber': conductorTokenNumber,
      'conductorVerification': conductorVerification,
      'fatherName': fatherName,
      'conductorMobile': conductorMobile,
      'dob': dob,
      'validTill': validTill,
      'employmentDate': employmentDate,
      'aadhaarCard': aadhaarCard,
      'photoFile': photoFile,
      'aadhaarCardPhoto': aadhaarCardPhoto,
      'aadhaarCardPhotoBack': aadhaarCardPhotoBack,
      'licensePhoto': licensePhoto,
    };

    // Check if any required field is empty or null
    return requiredFields.any((field) => fieldMap[field] == null || fieldMap[field]!.isEmpty);
  }

  // Factory method to create a Conductor object from API response
  factory Conductor.fromResponse(Map<String, dynamic> response) {
    return Conductor(
      conductorId: response['id'] is int ? response['id'] : int.tryParse(response['id']?.toString() ?? '0') ?? 0,
      conductorStatus: response['conductor_status'] ?? '',
      conductorAllotment: response['conductor_allotment'] ?? '',
      //isOtpVerified: response['is_otp_verified'] ?? '',
      isOtpVerified: response['is_otp_verified'] is bool
          ? response['is_otp_verified']
          : (response['is_otp_verified'].toString().toLowerCase() == 'Yes' || response['is_otp_verified'] == 1),
      isConductorVerified: response['is_conductor_verified'] ?? '',
      conductorLicenseNo: response['conductor_licence_no'] ?? '',
      conductorName: response['conductor_name'] ?? '',
      conductorTokenNumber: response['conductor_token_number'] ?? '',
      conductorBranchName: response['branch_name'] ?? '',
      conductorVerification: response['conductor_verification'] ?? '',
      fatherName: response['father_name'] ?? '',
      conductorMobile: response['conductor_mobile'] ?? '',
      dob: response['dob'] ?? '',
      validTill: response['valid_till'] ?? '',
      employmentDate: response['joining_dt'] ?? '',
      workingType: response['type'] ?? '',
      aadhaarCard: response['adhar_card'] ?? '',
      photoFile: response['photo_file'] ?? '',
      aadhaarCardPhoto: response['aadhaar_card_photo'] ?? '',
      aadhaarCardPhotoBack: response['aadhaar_card_photo_back'] ?? '',
      licensePhoto: response['license_photo'] ?? '',
    );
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
