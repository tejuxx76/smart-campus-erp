import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class StudentDetailScreen extends StatefulWidget {
  final String studentId;

  const StudentDetailScreen({
    super.key,
    required this.studentId,
  });

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  Map student = {};
  Map attendance = {};
  Map feesSummary = {};

  List results = [];
  List fees = [];
  List leaves = [];
  List subjects = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStudentDetails();
  }

  Future<void> loadStudentDetails() async {
    final response = await AdminService.getStudentDetails(
      studentId: widget.studentId,
    );

    if (response["status"] == "success") {
      setState(() {
        student = response["student"];
        attendance = response["attendance"];
        feesSummary = response["fees_summary"];
        results = response["results"];
        fees = response["fees"];
        leaves = response["leaves"];
        subjects = response["subjects"];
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
    final image = student["profile_image"];
    final name = student["full_name"] ?? "";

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
      width: 210,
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
      return emptyText("No subjects found for this class");
    }

    return Column(
      children: subjects.map<Widget>((item) {
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.menu_book),
          ),
          title: Text(item["subject_name"] ?? ""),
          subtitle: Text(
            "Code: ${item["subject_code"] ?? "N/A"} | Semester: ${item["semester"] ?? "N/A"} | Credits: ${item["credits"] ?? "N/A"}",
          ),
        );
      }).toList(),
    );
  }

  Widget resultsSection() {
    if (results.isEmpty) {
      return emptyText("No results found");
    }

    return Column(
      children: results.map<Widget>((item) {
        return ListTile(
          leading: CircleAvatar(
            child: Text(item["grade"] ?? "-"),
          ),
          title: Text(item["subject_name"] ?? "Subject"),
          subtitle: Text(
            "Exam: ${item["exam_name"] ?? ""}\n"
            "Marks: ${item["marks_obtained"] ?? ""}/${item["total_marks"] ?? ""}\n"
            "Date: ${item["result_date"] ?? ""}",
          ),
        );
      }).toList(),
    );
  }

  Widget feesSection() {
    if (fees.isEmpty) {
      return emptyText("No fee records found");
    }

    return Column(
      children: fees.map<Widget>((item) {
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.payments),
          ),
          title: Text("Status: ${item["payment_status"] ?? ""}"),
          subtitle: Text(
            "Total: ₹${item["total_amount"] ?? ""} | Paid: ₹${item["paid_amount"] ?? ""} | Due: ₹${item["due_amount"] ?? ""}\n"
            "Due Date: ${item["due_date"] ?? ""} | Method: ${item["payment_method"] ?? "N/A"}",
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
    final name = student["full_name"] ?? "";
    final studentClass = student["class"] ?? "";
    final roll = student["roll_no"] ?? "";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Student Details"),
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
                        colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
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
                                "Class: $studentClass | Roll No: $roll",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              Text(
                                "Email: ${student["email"] ?? ""}",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              Text(
                                "Phone: ${student["phone"] ?? ""}",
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
                        title: "Attendance %",
                        value: "${attendance["percentage"] ?? 0}%",
                        icon: Icons.check_circle,
                        color: Colors.green,
                      ),
                      summaryCard(
                        title: "Present",
                        value: "${attendance["present"] ?? 0}",
                        icon: Icons.done,
                        color: Colors.blue,
                      ),
                      summaryCard(
                        title: "Absent",
                        value: "${attendance["absent"] ?? 0}",
                        icon: Icons.close,
                        color: Colors.red,
                      ),
                      summaryCard(
                        title: "Fees Due",
                        value: "₹${feesSummary["total_due"] ?? 0}",
                        icon: Icons.payments,
                        color: Colors.orange,
                      ),
                    ],
                  ),

                  section(
                    title: "Subjects",
                    child: subjectsSection(),
                  ),

                  section(
                    title: "Results",
                    child: resultsSection(),
                  ),

                  section(
                    title: "Fees History",
                    child: feesSection(),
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