// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// class DriverVerificationViewModel with ChangeNotifier {
//   final TextEditingController mobileNumberController = TextEditingController();
//   final TextEditingController aadhaarNumberController = TextEditingController();
//   final TextEditingController otpController = TextEditingController();
//
//   bool isLoading = false;
//   String? otpExpiryTime;
//
//   final String apiUrl = "https://smsapi2.one97.net/BulkPush/api/sendsms";
//   final String accessToken = '178fa5e79893bd37f924bb74e5c44db6310edfb838463fbce1524dcda498fdd1';
//
//   get otp => null;
//
//
//
//   Future<void> getOtp(BuildContext context) async {
//     final mobileNumber = mobileNumberController.text.trim();
//     final aadhaarNumber = aadhaarNumberController.text.trim();
//
//     if (mobileNumber.isEmpty || aadhaarNumber.isEmpty) {
//       _showSnackBar(context, 'Please fill all fields');
//       return;
//     }
//
//     isLoading = true;
//     notifyListeners();
//
//     try {
//       final headers = {
//         'Access-Token': accessToken,
//         'Content-Type': 'application/json',
//         'Username': 'QTLoadsTrans',
//         'Request-Time': DateTime.now().toIso8601String(),
//       };
//
//       final smsData = [
//         {
//           "sender": "QTLOAD",
//           "receiver": mobileNumber,
//           "content": "OTP is $otp for verification at Qtloads. Valid till 2 minutes. Do not share OTP for security reasons.",
//           "ref": DateTime.now().millisecondsSinceEpoch.toString(),
//           "msg_type": "TEXT",
//           "pe_id": "1001903830413313779",
//           "template_id": "1007966917698527830",
//         }
//       ];
//
//       final response = await http.post(
//         Uri.parse(apiUrl),
//         headers: headers,
//         body: jsonEncode(smsData),
//       );
//
//       // Print the full response to debug
//       print("Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         otpExpiryTime = '10:00'; // Set expiry time (this could come from API response if available)
//         _showOtpBottomSheet(context);
//       } else {
//         final error = jsonDecode(response.body)['message'];
//         _showSnackBar(context, error ?? 'Failed to get OTP');
//       }
//     } catch (e) {
//       _showSnackBar(context, 'Error: $e');
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> submitOtp(BuildContext context) async {
//     final otp = otpController.text.trim();
//
//     if (otp.isEmpty) {
//       _showSnackBar(context, 'Please enter OTP');
//       return;
//     }
//
//     isLoading = true;
//     notifyListeners();
//
//     try {
//       final response = await http.post(
//         Uri.parse("$apiUrl/verify-otp"),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           "otp": otp,
//           "mobileNumber": mobileNumberController.text.trim(),
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         Navigator.pushNamed(context, '/add-driver'); // Navigate on success
//       } else {
//         final error = jsonDecode(response.body)['message'];
//         _showSnackBar(context, error ?? 'Failed to verify OTP');
//       }
//     } catch (e) {
//       _showSnackBar(context, 'Error: $e');
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   void _showSnackBar(BuildContext context, String message) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
//   }
//
//   void _showOtpBottomSheet(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             top: 16,
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 'Enter OTP (Expires in $otpExpiryTime)',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: TextField(
//                   controller: otpController,
//                   keyboardType: TextInputType.number,
//                   decoration: InputDecoration(
//                     labelText: 'Enter OTP',
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//               ),
//               ElevatedButton(
//                 onPressed: () async {
//                   await submitOtp(context);
//                   Navigator.pop(context); // Close the bottom sheet
//                 },
//                 child: Text('Submit OTP'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Color(0xFF00559D),
//                   padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 ),
//               ),
//               SizedBox(height: 16),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// import 'dart:convert';
// import 'dart:math';  // Import the random library
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// class DriverVerificationViewModel with ChangeNotifier {
//   final TextEditingController mobileNumberController = TextEditingController();
//   final TextEditingController aadhaarNumberController = TextEditingController();
//   final TextEditingController otpController = TextEditingController();
//
//   bool isLoading = false;
//   String? otpExpiryTime;
//
//   final String apiUrl = "https://smsapi2.one97.net/BulkPush/api/sendsms";
//   final String accessToken = '178fa5e79893bd37f924bb74e5c44db6310edfb838463fbce1524dcda498fdd1';
//
//   get otp => null;
//
//   // Function to generate random 6-digit OTP
//   String _generateOtp() {
//     final random = Random();
//     final otp = (random.nextInt(900000) + 100000).toString(); // Generates a random number between 100000 and 999999
//     return otp;
//   }
//
//   Future<void> getOtp(BuildContext context) async {
//     final mobileNumber = mobileNumberController.text.trim();
//     final aadhaarNumber = aadhaarNumberController.text.trim();
//
//     if (mobileNumber.isEmpty || aadhaarNumber.isEmpty) {
//       _showSnackBar(context, 'Please fill all fields');
//       return;
//     }
//
//     isLoading = true;
//     notifyListeners();
//
//     try {
//       final otp = _generateOtp();  // Generate a random OTP
//       final headers = {
//         'Access-Token': accessToken,
//         'Content-Type': 'application/json',
//         'Username': 'QTLoadsTrans',
//         'Request-Time': DateTime.now().toIso8601String(),
//       };
//
//       final smsData = [
//         {
//           "sender": "QTLOAD",
//           "receiver": mobileNumber,
//           "content": "OTP is $otp for verification at Qtloads. Valid till 2 minutes. Do not share OTP for security reasons.",
//           "ref": DateTime.now().millisecondsSinceEpoch.toString(),
//           "msg_type": "TEXT",
//           "pe_id": "1001903830413313779",
//           "template_id": "1007966917698527830",
//         }
//       ];
//
//       final response = await http.post(
//         Uri.parse(apiUrl),
//         headers: headers,
//         body: jsonEncode(smsData),
//       );
//
//       // Print the full response to debug
//       print("Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         otpExpiryTime = '10:00'; // Set expiry time (this could come from API response if available)
//         _showOtpBottomSheet(context);
//       } else {
//         final error = jsonDecode(response.body)['message'];
//         _showSnackBar(context, error ?? 'Failed to get OTP');
//       }
//     } catch (e) {
//       _showSnackBar(context, 'Error: $e');
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> submitOtp(BuildContext context) async {
//     final otp = otpController.text.trim();
//
//     if (otp.isEmpty) {
//       _showSnackBar(context, 'Please enter OTP');
//       return;
//     }
//
//     isLoading = true;
//     notifyListeners();
//
//     try {
//       final response = await http.post(
//         Uri.parse("$apiUrl/verify-otp"),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           "otp": otp,
//           "mobileNumber": mobileNumberController.text.trim(),
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         Navigator.pushNamed(context, '/add-driver'); // Navigate on success
//       } else {
//         final error = jsonDecode(response.body)['message'];
//         _showSnackBar(context, error ?? 'Failed to verify OTP');
//       }
//     } catch (e) {
//       _showSnackBar(context, 'Error: $e');
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   void _showSnackBar(BuildContext context, String message) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
//   }
//
//   void _showOtpBottomSheet(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             top: 16,
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 'Enter OTP (Expires in $otpExpiryTime)',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: TextField(
//                   controller: otpController,
//                   keyboardType: TextInputType.number,
//                   decoration: InputDecoration(
//                     labelText: 'Enter OTP',
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//               ),
//               ElevatedButton(
//                 onPressed: () async {
//                   await submitOtp(context);
//                   Navigator.pop(context); // Close the bottom sheet
//                 },
//                 child: Text('Submit OTP'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Color(0xFF00559D),
//                   padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 ),
//               ),
//               SizedBox(height: 16),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }


import 'dart:convert';
import 'dart:math';  // Import the random library
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DriverVerificationViewModel with ChangeNotifier {
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController aadhaarNumberController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  String? otpExpiryTime;

  final String apiUrl = "https://smsapi2.one97.net/BulkPush/api/sendsms";
  final String accessToken = '178fa5e79893bd37f924bb74e5c44db6310edfb838463fbce1524dcda498fdd1';

  // Whitelisted URLs
  final List<String> whitelistedUrls = [
    "https://smsapi2.one97.net/BulkPush/api/sendsms",
    //"https://another-whitelisted-url.com",
    // Add more URLs as needed
  ];

  //get otp => null;

  // Function to generate random 6-digit OTP
  String _generateOtp() {
    final random = Random();
    final otp = (random.nextInt(900000) + 100000).toString(); // Generates a random number between 100000 and 999999
    return otp;

  }

  // Function to check if the URL is whitelisted
  bool _isUrlWhitelisted(String url) {
    return whitelistedUrls.contains(url);
  }

  Future<void> getOtp(BuildContext context) async {
    final mobileNumber = mobileNumberController.text.trim();
    final aadhaarNumber = aadhaarNumberController.text.trim();

    if (mobileNumber.isEmpty || aadhaarNumber.isEmpty) {
      _showSnackBar(context, 'Please fill all fields');
      return;
    }

    // Check if the API URL is whitelisted
    if (!_isUrlWhitelisted(apiUrl)) {
      _showSnackBar(context, 'The API URL is not whitelisted');
      print('The API URL is not whitelisted');
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      final otp = _generateOtp();  // Generate a random OTP
      final headers = {
        'Access-Token': accessToken,
        'Content-Type': 'application/json',
        'Username': 'QTLoadsTrans',
        'Request-Time': DateTime.now().toIso8601String(),
      };

      final smsData = [
        {
          "sender": "QTLOAD",
          "receiver": mobileNumber,
          "content": "OTP is $otp for verification at Qtloads. Valid till 2 minutes. Do not share OTP for security reasons.",
          "ref": DateTime.now().millisecondsSinceEpoch.toString(),
          "msg_type": "TEXT",
          "pe_id": "1001903830413313779",
          "template_id": "1007966917698527830",
        }
      ];

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: jsonEncode(smsData),
      );

      // Print the full response to debug
      print('otp is: $otp');
      print("Response Body: ${response.body}");


      if (response.statusCode == 200) {
        otpExpiryTime = '10:00'; // Set expiry time (this could come from API response if available)
        _showOtpBottomSheet(context);
      } else {
        final error = jsonDecode(response.body)['message'];
        _showSnackBar(context, error ?? 'Failed to get OTP');
      }
    } catch (e) {
      _showSnackBar(context, 'Error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitOtp(BuildContext context) async {
    final otp = otpController.text.trim();

    if (otp.isEmpty) {
      _showSnackBar(context, 'Please enter OTP');
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("$apiUrl/verify-otp"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "otp": otp,
          "mobileNumber": mobileNumberController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        Navigator.pushNamed(context, '/add-driver'); // Navigate on success
      } else {
        final error = jsonDecode(response.body)['message'];
        _showSnackBar(context, error ?? 'Failed to verify OTP');

      }
    } catch (e) {
      _showSnackBar(context, 'Error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showOtpBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Enter OTP (Expires in $otpExpiryTime)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Enter OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  await submitOtp(context);
                  Navigator.pop(context); // Close the bottom sheet
                },
                child: Text('Submit OTP'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00559D),
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
