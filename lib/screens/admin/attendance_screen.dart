import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'mark_attendance_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List attendance = [];
  List filteredAttendance = [];

  final searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAttendance();
  }

  Future<void> loadAttendance() async {
    setState(() => isLoading = true);

    final response = await AdminService.getAttendance();

    if (response["status"] == "success") {
      setState(() {
        attendance = response["attendance"];
        filteredAttendance = attendance;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchAttendance(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredAttendance = attendance.where((item) {
        final studentName = item["student_name"].toString().toLowerCase();
        final studentClass = item["class"].toString().toLowerCase();
        final rollNo = item["roll_no"].toString().toLowerCase();
        final status = item["status"].toString().toLowerCase();
        final date = item["attendance_date"].toString().toLowerCase();
        final subject = item["subject_name"].toString().toLowerCase();
        final teacher = item["teacher_name"].toString().toLowerCase();

        return studentName.contains(query) ||
            studentClass.contains(query) ||
            rollNo.contains(query) ||
            status.contains(query) ||
            date.contains(query) ||
            subject.contains(query) ||
            teacher.contains(query);
      }).toList();
    });
  }

  Future<void> deleteAttendance(String attendanceId) async {
    final response = await AdminService.deleteAttendance(
      attendanceId: attendanceId,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadAttendance();
    }
  }

  Future<void> updateAttendanceStatus(
    String attendanceId,
    String status,
    String remarks,
  ) async {
    final response = await AdminService.updateAttendance(
      attendanceId: attendanceId,
      status: status,
      remarks: remarks,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadAttendance();
    }
  }

  void confirmDelete(String attendanceId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Attendance"),
          content: const Text(
            "Are you sure you want to delete this attendance record?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteAttendance(attendanceId);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  void openEditDialog(Map item) {
    String selectedStatus = item["status"] ?? "Present";
    final remarksController = TextEditingController(
      text: item["remarks"] ?? "",
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Attendance"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(
                  labelText: "Status",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: "Present",
                    child: Text("Present"),
                  ),
                  DropdownMenuItem(
                    value: "Absent",
                    child: Text("Absent"),
                  ),
                  DropdownMenuItem(
                    value: "Late",
                    child: Text("Late"),
                  ),
                ],
                onChanged: (value) {
                  selectedStatus = value!;
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: remarksController,
                decoration: const InputDecoration(
                  labelText: "Remarks",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                remarksController.dispose();
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                updateAttendanceStatus(
                  item["attendance_id"].toString(),
                  selectedStatus,
                  remarksController.text.trim(),
                );

                remarksController.dispose();
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  Future<void> openMarkAttendanceScreen() async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MarkAttendanceScreen(),
      ),
    );

    if (added == true) {
      loadAttendance();
    }
  }

  Color statusColor(String status) {
    if (status == "Present") return Colors.green;
    if (status == "Absent") return Colors.red;
    if (status == "Late") return Colors.orange;
    return AppColors.primary;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Attendance"),
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: openMarkAttendanceScreen,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : attendance.isEmpty
              ? const Center(child: Text("No attendance records found"))
              : Center(
                  child: Container(
                    width: width > 1100 ? 1000 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: searchAttendance,
                          decoration: InputDecoration(
                            hintText:
                                "Search by name, class, roll, date, status",
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: filteredAttendance.isEmpty
                              ? const Center(
                                  child: Text("No matching attendance"),
                                )
                              : ListView.builder(
                                  itemCount: filteredAttendance.length,
                                  itemBuilder: (context, index) {
                                    final item = filteredAttendance[index];

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.06),
                                            blurRadius: 16,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              statusColor(item["status"] ?? "")
                                                  .withOpacity(0.15),
                                          child: Icon(
                                            Icons.check_circle,
                                            color:
                                                statusColor(item["status"] ?? ""),
                                          ),
                                        ),
                                        title: Text(
                                          item["student_name"] ?? "",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "Class: ${item["class"] ?? ""} | Roll: ${item["roll_no"] ?? ""}\n"
                                          "Subject: ${item["subject_name"] ?? "N/A"} | Teacher: ${item["teacher_name"] ?? "N/A"}\n"
                                          "Date: ${item["attendance_date"] ?? ""} | Period: ${item["period_no"] ?? "N/A"}\n"
                                          "Remarks: ${item["remarks"] ?? ""}",
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              item["status"] ?? "",
                                              style: TextStyle(
                                                color: statusColor(
                                                  item["status"] ?? "",
                                                ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                              ),
                                              onPressed: () =>
                                                  openEditDialog(item),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              onPressed: () => confirmDelete(
                                                item["attendance_id"].toString(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}