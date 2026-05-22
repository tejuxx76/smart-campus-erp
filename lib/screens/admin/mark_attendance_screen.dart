import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() =>
      _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState
    extends State<MarkAttendanceScreen> {

  List students = [];

  String? selectedStudentId;

  String selectedStatus = "Present";

  final dateController = TextEditingController();

  final remarksController = TextEditingController();

  bool isLoading = true;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {

    final response =
        await AdminService.getStudents();

    if (response["status"] == "success") {

      setState(() {

        students = response["students"];
        isLoading = false;
      });
    }
  }

  Future<void> markAttendance() async {

    if (selectedStudentId == null ||
        dateController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(
          content: Text(
            "Please fill required fields",
          ),
        ),
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    final response =
        await AdminService.markAttendance(

      studentId: selectedStudentId!,

      attendanceDate:
          dateController.text.trim(),

      status: selectedStatus,

      remarks:
          remarksController.text.trim(),
    );

    setState(() {
      isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(
          response["message"].toString(),
        ),
      ),
    );

    if (response["status"] == "success") {

      Navigator.pop(context, true);
    }
  }

  InputDecoration decoration(String label) {

    return InputDecoration(

      labelText: label,

      filled: true,

      fillColor: const Color(0xFFF8FAFC),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Widget field(
    String label,
    TextEditingController controller,
  ) {

    return TextField(
      controller: controller,
      decoration: decoration(label),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text("Mark Attendance"),
      ),

      body: isLoading

          ? const Center(
              child: CircularProgressIndicator(),
            )

          : Center(

              child: SingleChildScrollView(

                padding: const EdgeInsets.all(24),

                child: Container(

                  width: 650,

                  padding: const EdgeInsets.all(28),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(26),
                  ),

                  child: Column(

                    children: [

                      DropdownButtonFormField<String>(

                        value: selectedStudentId,

                        decoration:
                            decoration("Student"),

                        items: students.map<
                            DropdownMenuItem<String>>((s) {

                          return DropdownMenuItem(

                            value:
                                s["student_id"]
                                    .toString(),

                            child: Text(
                              "${s["full_name"]} - ${s["class"]}",
                            ),
                          );

                        }).toList(),

                        onChanged: (value) {

                          setState(() {

                            selectedStudentId =
                                value;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(

                        value: selectedStatus,

                        decoration:
                            decoration("Status"),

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

                          setState(() {

                            selectedStatus =
                                value!;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      field(
                        "Attendance Date (2026-05-21)",
                        dateController,
                      ),

                      const SizedBox(height: 16),

                      field(
                        "Remarks",
                        remarksController,
                      ),

                      const SizedBox(height: 26),

                      SizedBox(

                        width: double.infinity,
                        height: 52,

                        child: ElevatedButton(

                          onPressed:
                              isSaving
                                  ? null
                                  : markAttendance,

                          child: isSaving

                              ? const CircularProgressIndicator()

                              : const Text(
                                  "Mark Attendance",
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}