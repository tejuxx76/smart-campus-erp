import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class TeacherDetailScreen extends StatefulWidget {
  final String teacherId;

  const TeacherDetailScreen({
    super.key,
    required this.teacherId,
  });

  @override
  State<TeacherDetailScreen> createState() => _TeacherDetailScreenState();
}

class _TeacherDetailScreenState extends State<TeacherDetailScreen> {
  Map teacher = {};
  Map summary = {};

  List subjects = [];
  List timetable = [];
  List attendanceRecords = [];
  List leaves = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTeacherDetails();
  }

  Future<void> loadTeacherDetails() async {
    final response = await AdminService.getTeacherDetails(
      teacherId: widget.teacherId,
    );

    if (response["status"] == "success") {
      setState(() {
        teacher = response["teacher"];
        summary = response["summary"];
        subjects = response["subjects"];
        timetable = response["timetable"];
        attendanceRecords = response["attendance_records"];
        leaves = response["leaves"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"].toString())),
      );
    }
  }

  String getInitials(String name) {
    final parts = name.trim().split(" ");

    if (parts.length >= 2) {
      return parts[0][0].toUpperCase() + parts[1][0].toUpperCase();
    }

    return name.isNotEmpty ? name[0].toUpperCase() : "?";
  }

  Widget avatar() {
    final image = teacher["profile_image"];
    final name = teacher["full_name"] ?? "";

    if (image != null && image.toString().isNotEmpty) {
      return CircleAvatar(
        radius: 42,
        backgroundImage: NetworkImage(
          "http://localhost/school_management_system/$image?v=${DateTime.now().millisecondsSinceEpoch}",
        ),
      );
    }

    return CircleAvatar(
      radius: 42,
      backgroundColor: AppColors.primary,
      child: Text(
        getInitials(name),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.14),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.14),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget section({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 22),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget emptyText(String text) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.textGrey),
    );
  }

  Widget subjectsSection() {
    if (subjects.isEmpty) {
      return emptyText("No subjects assigned");
    }

    return Column(
      children: subjects.map<Widget>((item) {
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.menu_book),
          ),
          title: Text(item["subject_name"] ?? ""),
          subtitle: Text(
            "Code: ${item["subject_code"] ?? "N/A"} | Class: ${item["class"] ?? "N/A"}\n"
            "Semester: ${item["semester"] ?? "N/A"} | Credits: ${item["credits"] ?? "N/A"}",
          ),
        );
      }).toList(),
    );
  }

  Widget timetableSection() {
    if (timetable.isEmpty) {
      return emptyText("No timetable assigned");
    }

    return Column(
      children: timetable.map<Widget>((item) {
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.calendar_month),
          ),
          title: Text(
            "${item["day"] ?? ""} - ${item["subject_name"] ?? "Subject"}",
          ),
          subtitle: Text(
            "Class: ${item["class"] ?? ""} | Semester: ${item["semester"] ?? ""}\n"
            "Time: ${item["start_time"] ?? ""} - ${item["end_time"] ?? ""}\n"
            "Room: ${item["room_no"] ?? "N/A"}",
          ),
        );
      }).toList(),
    );
  }

  Widget attendanceSection() {
    if (attendanceRecords.isEmpty) {
      return emptyText("No attendance records marked by this teacher");
    }

    return Column(
      children: attendanceRecords.map<Widget>((item) {
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.check_circle),
          ),
          title: Text(item["student_name"] ?? "Student"),
          subtitle: Text(
            "Class: ${item["class"] ?? ""} | Roll: ${item["roll_no"] ?? ""}\n"
            "Subject: ${item["subject_name"] ?? "N/A"} | Status: ${item["status"] ?? ""}\n"
            "Date: ${item["attendance_date"] ?? ""} | Period: ${item["period_no"] ?? "N/A"}",
          ),
        );
      }).toList(),
    );
  }

  Widget leavesSection() {
    if (leaves.isEmpty) {
      return emptyText("No leave history found");
    }

    return Column(
      children: leaves.map<Widget>((item) {
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.event_busy),
          ),
          title: Text(item["leave_type"] ?? "Leave"),
          subtitle: Text(
            "From: ${item["from_date"] ?? ""} To: ${item["to_date"] ?? ""}\n"
            "Reason: ${item["reason"] ?? ""}\n"
            "Status: ${item["status"] ?? ""}",
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = teacher["full_name"] ?? "";
    final department = teacher["department"] ?? "";
    final employeeId = teacher["employee_id"] ?? "";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Teacher Details"),
        backgroundColor: AppColors.background,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        avatar(),
                        const SizedBox(width: 22),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Department: $department | Employee ID: $employeeId",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              Text(
                                "Email: ${teacher["email"] ?? ""}",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              Text(
                                "Phone: ${teacher["phone"] ?? ""}",
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      summaryCard(
                        title: "Subjects",
                        value: "${summary["total_subjects"] ?? 0}",
                        icon: Icons.menu_book,
                        color: Colors.blue,
                      ),
                      summaryCard(
                        title: "Timetable",
                        value: "${summary["total_timetable"] ?? 0}",
                        icon: Icons.calendar_month,
                        color: Colors.purple,
                      ),
                      summaryCard(
                        title: "Attendance",
                        value: "${summary["attendance_marked"] ?? 0}",
                        icon: Icons.check_circle,
                        color: Colors.green,
                      ),
                      summaryCard(
                        title: "Leaves",
                        value: "${summary["total_leaves"] ?? 0}",
                        icon: Icons.event_busy,
                        color: Colors.orange,
                      ),
                    ],
                  ),

                  section(
                    title: "Assigned Subjects",
                    child: subjectsSection(),
                  ),

                  section(
                    title: "Timetable",
                    child: timetableSection(),
                  ),

                  section(
                    title: "Recent Attendance Marked",
                    child: attendanceSection(),
                  ),

                  section(
                    title: "Leave History",
                    child: leavesSection(),
                  ),
                ],
              ),
            ),
    );
  }
}