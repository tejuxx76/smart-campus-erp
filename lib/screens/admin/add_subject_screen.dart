import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  List teachers = [];

  String? selectedTeacherId;

  final nameController = TextEditingController();
  final codeController = TextEditingController();
  final classController = TextEditingController();
  final semesterController = TextEditingController();
  final creditsController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadTeachers();
  }

  Future<void> loadTeachers() async {
    final response = await AdminService.getTeachers();

    if (response["status"] == "success") {
      setState(() {
        teachers = response["teachers"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> addSubject() async {
    if (nameController.text.isEmpty ||
        codeController.text.isEmpty ||
        classController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    setState(() => isSaving = true);

    final response = await AdminService.addSubject(
      subjectName: nameController.text.trim(),
      subjectCode: codeController.text.trim(),
      className: classController.text.trim(),
      semester: semesterController.text.trim(),
      credits: creditsController.text.trim(),
      teacherId: selectedTeacherId ?? "",
    );

    setState(() => isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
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

  Widget field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: decoration(label),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    classController.dispose();
    semesterController.dispose();
    creditsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Add Subject")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: 650,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    children: [
                      field("Subject Name", nameController),
                      const SizedBox(height: 16),
                      field("Subject Code", codeController),
                      const SizedBox(height: 16),
                      field("Class", classController),
                      const SizedBox(height: 16),
                      field("Semester", semesterController),
                      const SizedBox(height: 16),
                      field("Credits", creditsController),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedTeacherId,
                        decoration: decoration("Assign Teacher"),
                        items: teachers.map<DropdownMenuItem<String>>((t) {
                          return DropdownMenuItem(
                            value: t["teacher_id"].toString(),
                            child: Text(t["full_name"] ?? ""),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedTeacherId = value);
                        },
                      ),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : addSubject,
                          child: isSaving
                              ? const CircularProgressIndicator()
                              : const Text("Add Subject"),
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