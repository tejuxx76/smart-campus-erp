import 'dart:convert';
import 'package:http/http.dart' as http;

class StudentService {
  static const String baseUrl =
      "http://localhost/school_management_system/api";

  static Future<Map<String, dynamic>> applyLeave({
    required String userId,
    required String leaveType,
    required String fromDate,
    required String toDate,
    required String reason,
  }) async {
    final url = Uri.parse("$baseUrl/student/leave/apply_leave.php");

    final response = await http.post(
      url,
      body: {
        "user_id": userId,
        "leave_type": leaveType,
        "from_date": fromDate,
        "to_date": toDate,
        "reason": reason,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMyLeaves({
  required String userId,
}) async {
  final url = Uri.parse("$baseUrl/student/leave/get_my_leaves.php?user_id=$userId");

  final response = await http.get(url);

  return jsonDecode(response.body);
}

}