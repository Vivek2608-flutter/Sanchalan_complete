import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Utils/constants.dart';

class AuthenticationService {

  ///Main Authentication URL
  //  final String baseUrl = 'https://dtc.qtloads.com/camapi/webapi/api'; // Replace with your API base URL


   ///UAT Authentication URL
  // final String baseUrl = 'https://dtc.qtloads.com/camapi/webapi/testing-live-app';


  ///git URL
  // final String baseUrl = 'http://192.168.1.16/qtloads_dtcLive/camapi/webapi/api';


  ///live code line
  //  Future<Map<String, dynamic>> login(String id, String password) async {

     ///permission wise code
  Future<Map<String, dynamic>> login(String id, String password, String deviceId) async {
    ///main login url
    //   final url = Uri.parse('${AppConstants.baseUrl}/login?email=$id&password=$password');

      ///permission wise code
    final url = Uri.parse('${AppConstants.baseUrl}/login?user_email=$id&password=$password&device_id=$deviceId');

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('Login API Response: ${response.body}');

      final Map<String, dynamic> data = json.decode(response.body);

      switch (response.statusCode) {
        case 200:
          final token = data['token'];
          final username = data['user'];
          final depotName = data['depot_name'];
          ///rpermission wise code
          final permissions = data['permissions'] ?? [];
          final email = data['user_email'] ?? id;
          final appAccess = (data['app_access'] ?? 0).toString(); // defaults to '0' if null


          if (token != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('authToken', token);
            await prefs.setString('user', username ?? 'Unknown User');
            await prefs.setString('depot_name', depotName ?? 'Unknown Depot');

            ///rpermission wise code
            await prefs.setString('permissions', json.encode(permissions));

            // await prefs.setString('app_access', appAccess);


            return {
              'success': true,
              'message': data['message'] ?? 'Login successful',
              'token': token,
              'permissions': permissions,     // ✅ FIXED: Return permissions
              'email': email, // ✅ FIXED: Return email if needed
              'app_access': appAccess,
            };
          } else {
            return {
              'success': false,
              'message': 'Token missing in response',
            };
          }

        case 400:
          return {
            'success': false,
            'message': data['message'] ?? 'Bad request. Check input.',
          };

        case 401:
          return {
            'success': false,
            'message': data['message'] ?? 'Invalid password. Please try again.',
          };

        case 403:
          return {
            'success': false,
            'message': data['message'] ?? 'Access denied. Contact support.',
            'app_access': data['app_access']?.toString() ?? '0',
          };

        case 404:
          return {
            'success': false,
            'message': data['message'] ?? 'User not found.',
          };

        case 500:
          return {
            'success': false,
            'message': 'Server error. Please try again later.',
          };

        default:
          return {
            'success': false,
            'message': 'Unexpected error: ${response.statusCode}',
          };
      }
    // } catch (e) {
    //   print('Error during login: $e');
    //   return {
    //     'success': false,
    //     'message': 'An error occurred. Please try again.',
    //   };
    } catch (e) {
      print('Error during login: $e');

      // Detect network-related errors
      final isNetworkError = e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException') ||
          e.toString().contains('HandshakeException');

      return {
        'success': false,
        'network_error': isNetworkError, // 👈 pass this flag
        'message': isNetworkError
            ? 'Network error. Please check your connection and try again.'
            : 'An unexpected error occurred. Please try again.',
      };
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }


  // Check if the user is authenticated by checking the token validity
  Future<bool> checkAuthentication() async {
    final token = await getToken();
    if (token == null) {
      print('No token found. User is not authenticated.');
      return false;
    }

    final url = Uri.parse('${AppConstants.baseUrl}/auth_status.php');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['isAuthenticated'] ?? false;
      } else {
        print('Authentication check failed: ${response.statusCode}');
      }
    } catch (e) {
      print('Error checking authentication: $e');
    }

    return false; // Return false if any error occurs
  }

  // Fetch user details (e.g., username, depot name) from the backend
  Future<Map<String, String>?> fetchUserDetails() async {
    final token = await getToken();
    if (token == null) {
      print('No token found. Unable to fetch user details.');
      return null;
    }

    final url = Uri.parse('${AppConstants.baseUrl}/user-details');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'username': data['user'] ?? 'Unknown User',
          'depotName': data['depot_name'] ?? 'Unknown Depot',
        };
      } else {
        print('Failed to fetch user details: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching user details: $e');
    }

    return null; // Return null if fetching user details fails
  }

  Future<bool> validateAccess(String email, String token) async {
    final url = Uri.parse('${AppConstants.baseUrl}/login.php?user_email=$email&token=$token');
    try {
      final response = await http.get(url);

      print(response);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['app_access']?.toString() == '1';
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        print('Access denied from backend');
        return false;
      }
    } catch (e) {
      print('validateAccess error: $e');
    }
    return false;
  }



  // Clear the saved token (for logout)
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('username');
    await prefs.remove('depotName');
    await prefs.remove('permissions');
    // await prefs.remove('app_access');
    await prefs.remove('sessionKey');
    await prefs.setBool('isLoggedIn', false);
    print('Token and user details cleared successfully');
  }


}
