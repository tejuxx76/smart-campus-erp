import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {

  static const String baseUrl =
      "http://localhost/school_management_system/api";

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {

    final url = Uri.parse(
      "$baseUrl/auth/login.php",
    );

    final response = await http.post(
      url,
      body: {
        "email": email,
        "password": password,
      },
    );

    return jsonDecode(response.body);
  }
}