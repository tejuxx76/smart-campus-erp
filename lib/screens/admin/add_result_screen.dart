import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class AddResultScreen extends StatefulWidget {
  const AddResultScreen({super.key});

  @override
  State<AddResultScreen> createState() => _AddResultScreenState();
}

class _AddResultScreenState extends State<AddResultScreen> {
  List students = [];
  List subjects = [];

  String? selectedStudentId;
  String? selectedSubjectId;

  final examController = TextEditingController();
  final marksController = TextEditingController();
  final totalController = TextEditingController();
  final remarksController = TextEditingController();
  final dateController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final studentResponse = await AdminService.getStudents();
    final subjectResponse = await AdminService.getSubjects();

    setState(() {
      students = studentResponse["students"] ?? [];
      subjects = subjectResponse["subjects"] ?? [];
      isLoading = false;
    });
  }

  Future<void> addResult() async {
    if (selectedStudentId == null ||
        selectedSubjectId == null ||
        examController.text.isEmpty ||
        marksController.text.isEmpty ||
        totalController.text.isEmpty ||
        dateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    setState(() => isSaving = true);

    final response = await AdminService.addResult(
      studentId: selectedStudentId!,
      subjectId: selectedSubjectId!,
      examName: examController.text.trim(),
      marksObtained: marksController.text.trim(),
      totalMarks: totalController.text.trim(),
      remarks: remarksController.text.trim(),
      resultDate: dateController.text.trim(),
    );

    setState(() => isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Add Result")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: 700,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: selectedStudentId,
                        decoration: inputDecoration("Select Student"),
                        items: students.map<DropdownMenuItem<String>>((s) {
                          return DropdownMenuItem(
                            value: s["student_id"].toString(),
                            child: Text("${s["full_name"]} - ${s["class"]}"),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedStudentId = value),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedSubjectId,
                        decoration: inputDecoration("Select Subject"),
                        items: subjects.map<DropdownMenuItem<String>>((s) {
                          return DropdownMenuItem(
                            value: s["subject_id"].toString(),
                            child: Text(s["subject_name"]),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedSubjectId = value),
                      ),
                      const SizedBox(height: 16),
                      field("Exam Name", examController),
                      const SizedBox(height: 16),
                      field("Marks Obtained", marksController),
                      const SizedBox(height: 16),
                      field("Total Marks", totalController),
                      const SizedBox(height: 16),
                      field("Remarks", remarksController),
                      const SizedBox(height: 16),
                      field("Result Date (2026-05-20)", dateController),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : addResult,
                          child: isSaving
                              ? const CircularProgressIndicator()
                              : const Text("Add Result"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: inputDecoration(label),
    );
  }

  InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}