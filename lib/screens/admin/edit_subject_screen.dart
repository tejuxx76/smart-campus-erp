import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditSubjectScreen extends StatefulWidget {
  final Map subject;

  const EditSubjectScreen({
    super.key,
    required this.subject,
  });

  @override
  State<EditSubjectScreen> createState() => _EditSubjectScreenState();
}

class _EditSubjectScreenState extends State<EditSubjectScreen> {
  List teachers = [];

  late TextEditingController nameController;
  late TextEditingController codeController;
  late TextEditingController classController;
  late TextEditingController semesterController;
  late TextEditingController creditsController;

  String? selectedTeacherId;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.subject["subject_name"] ?? "",
    );

    codeController = TextEditingController(
      text: widget.subject["subject_code"] ?? "",
    );

    classController = TextEditingController(
      text: widget.subject["class"] ?? "",
    );

    semesterController = TextEditingController(
      text: widget.subject["semester"] ?? "",
    );

    creditsController = TextEditingController(
      text: widget.subject["credits"] ?? "",
    );

    selectedTeacherId = widget.subject["teacher_id"]?.toString();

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

  Future<void> updateSubject() async {
    if (nameController.text.isEmpty ||
        codeController.text.isEmpty ||
        classController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    setState(() => isSaving = true);

    final response = await AdminService.updateSubject(
      subjectId: widget.subject["subject_id"].toString(),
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
      appBar: AppBar(title: const Text("Edit Subject")),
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
                        value: selectedTeacherId != null &&
                                selectedTeacherId!.isNotEmpty
                            ? selectedTeacherId
                            : null,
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
                          onPressed: isSaving ? null : updateSubject,
                          child: isSaving
                              ? const CircularProgressIndicator()
                              : const Text("Update Subject"),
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