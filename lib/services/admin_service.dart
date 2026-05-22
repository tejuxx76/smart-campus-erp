import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class AdminService {
  static const String baseUrl =
      "http://localhost/school_management_system/api";

  static Future<Map<String, dynamic>> getDashboardStats() async {
    final url = Uri.parse("$baseUrl/admin/dashboard_stats.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addStudent({
    required String fullName,
    required String email,
    required String phone,
    required String studentClass,
    required String rollNo,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_student.php");

    final response = await http.post(url, body: {
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "class": studentClass,
      "roll_no": rollNo,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getStudents() async {
    final url = Uri.parse("$baseUrl/admin/get_students.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateStudent({
    required String studentId,
    required String fullName,
    required String email,
    required String phone,
    required String studentClass,
    required String rollNo,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_student.php");

    final response = await http.post(url, body: {
      "student_id": studentId,
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "class": studentClass,
      "roll_no": rollNo,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteStudent({
    required String studentId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_student.php");

    final response = await http.post(url, body: {
      "student_id": studentId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getTeachers() async {
    final url = Uri.parse("$baseUrl/admin/get_teachers.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addTeacher({
    required String fullName,
    required String email,
    required String phone,
    required String department,
    required String employeeId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_teacher.php");

    final response = await http.post(url, body: {
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "department": department,
      "employee_id": employeeId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateTeacher({
    required String teacherId,
    required String fullName,
    required String email,
    required String phone,
    required String department,
    required String employeeId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_teacher.php");

    final response = await http.post(url, body: {
      "teacher_id": teacherId,
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "department": department,
      "employee_id": employeeId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteTeacher({
    required String teacherId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_teacher.php");

    final response = await http.post(url, body: {
      "teacher_id": teacherId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getStaff() async {
    final url = Uri.parse("$baseUrl/admin/get_staff.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addStaff({
    required String fullName,
    required String email,
    required String phone,
    required String employeeId,
    required String department,
    required String designation,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_staff.php");

    final response = await http.post(url, body: {
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "employee_id": employeeId,
      "department": department,
      "designation": designation,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateStaff({
    required String staffId,
    required String fullName,
    required String email,
    required String phone,
    required String employeeId,
    required String department,
    required String designation,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_staff.php");

    final response = await http.post(url, body: {
      "staff_id": staffId,
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "employee_id": employeeId,
      "department": department,
      "designation": designation,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteStaff({
    required String staffId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_staff.php");

    final response = await http.post(url, body: {
      "staff_id": staffId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getParents() async {
    final url = Uri.parse("$baseUrl/admin/get_parents.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addParent({
    required String fullName,
    required String email,
    required String phone,
    required String fatherName,
    required String motherName,
    required String fatherPhone,
    required String motherPhone,
    required String relation,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_parent.php");

    final response = await http.post(url, body: {
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "father_name": fatherName,
      "mother_name": motherName,
      "father_phone": fatherPhone,
      "mother_phone": motherPhone,
      "relation_with_student": relation,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateParent({
    required String parentId,
    required String fullName,
    required String email,
    required String phone,
    required String fatherName,
    required String motherName,
    required String fatherPhone,
    required String motherPhone,
    required String relation,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_parent.php");

    final response = await http.post(url, body: {
      "parent_id": parentId,
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "father_name": fatherName,
      "mother_name": motherName,
      "father_phone": fatherPhone,
      "mother_phone": motherPhone,
      "relation_with_student": relation,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteParent({
    required String parentId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_parent.php");

    final response = await http.post(url, body: {
      "parent_id": parentId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getSubjects() async {
    final url = Uri.parse("$baseUrl/admin/get_subjects.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addSubject({
    required String subjectName,
    required String subjectCode,
    required String className,
    required String semester,
    required String credits,
    required String teacherId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_subject.php");

    final response = await http.post(url, body: {
      "subject_name": subjectName,
      "subject_code": subjectCode,
      "class": className,
      "semester": semester,
      "credits": credits,
      "teacher_id": teacherId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateSubject({
    required String subjectId,
    required String subjectName,
    required String subjectCode,
    required String className,
    required String semester,
    required String credits,
    required String teacherId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_subject.php");

    final response = await http.post(url, body: {
      "subject_id": subjectId,
      "subject_name": subjectName,
      "subject_code": subjectCode,
      "class": className,
      "semester": semester,
      "credits": credits,
      "teacher_id": teacherId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteSubject({
    required String subjectId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_subject.php");

    final response = await http.post(url, body: {
      "subject_id": subjectId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAttendance() async {
    final url = Uri.parse("$baseUrl/admin/get_attendance.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> markAttendance({
    required String studentId,
    required String attendanceDate,
    required String status,
    required String remarks,
  }) async {
    final url = Uri.parse("$baseUrl/admin/mark_attendance.php");

    final response = await http.post(url, body: {
      "student_id": studentId,
      "attendance_date": attendanceDate,
      "status": status,
      "remarks": remarks,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateAttendance({
    required String attendanceId,
    required String status,
    required String remarks,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_attendance.php");

    final response = await http.post(url, body: {
      "attendance_id": attendanceId,
      "status": status,
      "remarks": remarks,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteAttendance({
    required String attendanceId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_attendance.php");

    final response = await http.post(url, body: {
      "attendance_id": attendanceId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getTimetable() async {
    final url = Uri.parse("$baseUrl/admin/get_timetable.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addTimetable({
    required String studentClass,
    required String semester,
    required String day,
    required String subjectId,
    required String teacherId,
    required String startTime,
    required String endTime,
    required String roomNo,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_timetable.php");

    final response = await http.post(url, body: {
      "class": studentClass,
      "semester": semester,
      "day": day,
      "subject_id": subjectId,
      "teacher_id": teacherId,
      "start_time": startTime,
      "end_time": endTime,
      "room_no": roomNo,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateTimetable({
    required String timetableId,
    required String studentClass,
    required String semester,
    required String day,
    required String startTime,
    required String endTime,
    required String roomNo,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_timetable.php");

    final response = await http.post(url, body: {
      "timetable_id": timetableId,
      "class": studentClass,
      "semester": semester,
      "day": day,
      "start_time": startTime,
      "end_time": endTime,
      "room_no": roomNo,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteTimetable({
    required String timetableId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_timetable.php");

    final response = await http.post(url, body: {
      "timetable_id": timetableId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getFees() async {
    final url = Uri.parse("$baseUrl/admin/get_fees.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addFee({
    required String studentId,
    required String totalAmount,
    required String paidAmount,
    required String paymentMethod,
    required String transactionId,
    required String paymentDate,
    required String dueDate,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_fee.php");

    final response = await http.post(url, body: {
      "student_id": studentId,
      "total_amount": totalAmount,
      "paid_amount": paidAmount,
      "payment_method": paymentMethod,
      "transaction_id": transactionId,
      "payment_date": paymentDate,
      "due_date": dueDate,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateFee({
    required String feeId,
    required String totalAmount,
    required String paidAmount,
    required String paymentMethod,
    required String transactionId,
    required String paymentDate,
    required String dueDate,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_fee.php");

    final response = await http.post(url, body: {
      "fee_id": feeId,
      "total_amount": totalAmount,
      "paid_amount": paidAmount,
      "payment_method": paymentMethod,
      "transaction_id": transactionId,
      "payment_date": paymentDate,
      "due_date": dueDate,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteFee({
    required String feeId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_fee.php");

    final response = await http.post(url, body: {
      "fee_id": feeId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getResults() async {
    final url = Uri.parse("$baseUrl/admin/get_results.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addResult({
    required String studentId,
    required String subjectId,
    required String examName,
    required String marksObtained,
    required String totalMarks,
    required String remarks,
    required String resultDate,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_result.php");

    final response = await http.post(url, body: {
      "student_id": studentId,
      "subject_id": subjectId,
      "exam_name": examName,
      "marks_obtained": marksObtained,
      "total_marks": totalMarks,
      "remarks": remarks,
      "result_date": resultDate,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateResult({
    required String resultId,
    required String examName,
    required String marksObtained,
    required String totalMarks,
    required String remarks,
    required String resultDate,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_result.php");

    final response = await http.post(url, body: {
      "result_id": resultId,
      "exam_name": examName,
      "marks_obtained": marksObtained,
      "total_marks": totalMarks,
      "remarks": remarks,
      "result_date": resultDate,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteResult({
    required String resultId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_result.php");

    final response = await http.post(url, body: {
      "result_id": resultId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getNotices() async {
    final url = Uri.parse("$baseUrl/admin/get_notices.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addNotice({
    required String title,
    required String description,
    required String noticeDate,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_notice.php");

    final response = await http.post(url, body: {
      "title": title,
      "description": description,
      "notice_date": noticeDate,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteNotice({
    required String noticeId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_notice.php");

    final response = await http.post(url, body: {
      "notice_id": noticeId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getLeaveRequests() async {
    final url = Uri.parse("$baseUrl/admin/get_leave_requests.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateLeaveStatus({
    required String leaveId,
    required String status,
  }) async {
    final url = Uri.parse("$baseUrl/admin/update_leave_status.php");

    final response = await http.post(url, body: {
      "leave_id": leaveId,
      "status": status,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAnalytics() async {
    final url = Uri.parse("$baseUrl/admin/analytics.php");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addNotification({
    required String title,
    required String message,
    required String targetRole,
  }) async {
    final url = Uri.parse("$baseUrl/admin/add_notification.php");

    final response = await http.post(url, body: {
      "title": title,
      "message": message,
      "target_role": targetRole,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getNotifications({
    required String role,
  }) async {
    final url = Uri.parse("$baseUrl/admin/get_notifications.php?role=$role");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteNotification({
    required String notificationId,
  }) async {
    final url = Uri.parse("$baseUrl/admin/delete_notification.php");

    final response = await http.post(url, body: {
      "notification_id": notificationId,
    });

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> uploadProfileImage({
    required String userId,
    required XFile imageFile,
  }) async {
    final uri = Uri.parse("$baseUrl/admin/upload_profile_image.php");

    var request = http.MultipartRequest("POST", uri);

    request.fields["user_id"] = userId;

    final bytes = await imageFile.readAsBytes();

    request.files.add(
      http.MultipartFile.fromBytes(
        "image",
        bytes,
        filename: imageFile.name,
        contentType: MediaType("image", "jpeg"),
      ),
    );

    final response = await request.send();
    final responseData = await response.stream.bytesToString();

    return jsonDecode(responseData);
  }

  static Future<Map<String, dynamic>> getStudentDetails({
  required String studentId,
}) async {
  final url = Uri.parse(
    "$baseUrl/admin/get_student_details.php?student_id=$studentId",
  );

  final response = await http.get(url);

  return jsonDecode(response.body);
}

static Future<Map<String, dynamic>> getTeacherDetails({
  required String teacherId,
}) async {
  final url = Uri.parse(
    "$baseUrl/admin/get_teacher_details.php?teacher_id=$teacherId",
  );

  final response = await http.get(url);

  return jsonDecode(response.body);
}


}