import 'dart:convert';
import 'package:http/http.dart' as http;

class ParentService {
  static const String baseUrl =
      "http://localhost/school_management_system/api";

  static Future<Map<String, dynamic>> getChildResults({
    required String userId,
  }) async {
    final url = Uri.parse(
      "$baseUrl/parent/get_child_results.php?user_id=$userId",
    );

    final response = await http.get(url);

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getChildAttendance({
  required String userId,
}) async {
  final url = Uri.parse(
    "$baseUrl/parent/get_child_attendance.php?user_id=$userId",
  );

  final response = await http.get(url);

  return jsonDecode(response.body);
}
}