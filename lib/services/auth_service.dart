import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl =
      "http://localhost/school_management_system/api";

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/auth/login.php");

    final response = await http.post(
      url,
      body: {
        "email": email,
        "password": password,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final url = Uri.parse("$baseUrl/auth/register.php");

    final response = await http.post(
      url,
      body: {
        "full_name": fullName,
        "email": email,
        "password": password,
        "role": role,
      },
    );

    return jsonDecode(response.body);
  }
}