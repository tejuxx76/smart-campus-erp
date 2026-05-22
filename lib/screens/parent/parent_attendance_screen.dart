import 'package:flutter/material.dart';

import '../../services/parent_service.dart';
import '../../theme/app_colors.dart';

class ParentAttendanceScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const ParentAttendanceScreen({
    super.key,
    required this.user,
  });

  @override
  State<ParentAttendanceScreen> createState() => _ParentAttendanceScreenState();
}

class _ParentAttendanceScreenState extends State<ParentAttendanceScreen> {
  List attendance = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAttendance();
  }

  Future<void> loadAttendance() async {
    final response = await ParentService.getChildAttendance(
      userId: widget.user["user_id"].toString(),
    );

    if (response["status"] == "success") {
      setState(() {
        attendance = response["attendance"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Color statusColor(String status) {
    if (status == "Present") return Colors.green;
    if (status == "Absent") return Colors.red;
    if (status == "Late") return Colors.orange;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Child Attendance")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : attendance.isEmpty
              ? const Center(child: Text("No attendance found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: attendance.length,
                  itemBuilder: (context, index) {
                    final item = attendance[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              statusColor(item["status"] ?? "").withOpacity(0.15),
                          child: Icon(
                            Icons.check_circle,
                            color: statusColor(item["status"] ?? ""),
                          ),
                        ),
                        title: Text(
                          item["student_name"] ?? "",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Class: ${item["class"] ?? ""} | Roll: ${item["roll_no"] ?? ""}\n"
                          "Subject: ${item["subject_name"] ?? "N/A"}\n"
                          "Teacher: ${item["teacher_name"] ?? "N/A"}\n"
                          "Date: ${item["attendance_date"] ?? ""} | Period: ${item["period_no"] ?? ""}",
                        ),
                        trailing: Text(
                          item["status"] ?? "",
                          style: TextStyle(
                            color: statusColor(item["status"] ?? ""),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}