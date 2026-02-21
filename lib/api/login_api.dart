// ignore_for_file: prefer_single_quotes

import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginApi {
  static const String _baseUrl = 'https://apha.in/api/login.php';

  /// Login function using GET request
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      // Build the URL with query parameters
      final Uri url = Uri.parse("$_baseUrl?pphone=$phone&pword=$password");

      // Send GET request
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Parse JSON response
        final data = json.decode(response.body);

        // Return the response data
        return data;
      } else {
        return {
          'status': 'error',
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }
}
