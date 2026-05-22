import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class AddTimetableScreen extends StatefulWidget {
  const AddTimetableScreen({super.key});

  @override
  State<AddTimetableScreen> createState() => _AddTimetableScreenState();
}

class _AddTimetableScreenState extends State<AddTimetableScreen> {
  List subjects = [];
  List teachers = [];

  String? selectedSubjectId;
  String? selectedTeacherId;
  String selectedDay = "Monday";

  final classController = TextEditingController();
  final semesterController = TextEditingController();
  final startController = TextEditingController();
  final endController = TextEditingController();
  final roomController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  final days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final subjectResponse = await AdminService.getSubjects();
    final teacherResponse = await AdminService.getTeachers();

    setState(() {
      subjects = subjectResponse["subjects"] ?? [];
      teachers = teacherResponse["teachers"] ?? [];
      isLoading = false;
    });
  }

  Future<void> addTimetable() async {
    if (classController.text.isEmpty ||
        selectedSubjectId == null ||
        selectedTeacherId == null ||
        startController.text.isEmpty ||
        endController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    setState(() => isSaving = true);

    final response = await AdminService.addTimetable(
      studentClass: classController.text.trim(),
      semester: semesterController.text.trim(),
      day: selectedDay,
      subjectId: selectedSubjectId!,
      teacherId: selectedTeacherId!,
      startTime: startController.text.trim(),
      endTime: endController.text.trim(),
      roomNo: roomController.text.trim(),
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
  void dispose() {
    classController.dispose();
    semesterController.dispose();
    startController.dispose();
    endController.dispose();
    roomController.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: decoration(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Add Timetable")),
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
                      field("Class", classController),
                      const SizedBox(height: 16),
                      field("Semester", semesterController),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedDay,
                        decoration: decoration("Day"),
                        items: days.map((day) {
                          return DropdownMenuItem(value: day, child: Text(day));
                        }).toList(),
                        onChanged: (value) => setState(() => selectedDay = value!),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedSubjectId,
                        decoration: decoration("Subject"),
                        items: subjects.map<DropdownMenuItem<String>>((s) {
                          return DropdownMenuItem(
                            value: s["subject_id"].toString(),
                            child: Text(s["subject_name"]),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedSubjectId = value),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedTeacherId,
                        decoration: decoration("Teacher"),
                        items: teachers.map<DropdownMenuItem<String>>((t) {
                          return DropdownMenuItem(
                            value: t["teacher_id"].toString(),
                            child: Text(t["full_name"]),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedTeacherId = value),
                      ),
                      const SizedBox(height: 16),
                      field("Start Time (09:00:00)", startController),
                      const SizedBox(height: 16),
                      field("End Time (10:00:00)", endController),
                      const SizedBox(height: 16),
                      field("Room No", roomController),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : addTimetable,
                          child: isSaving
                              ? const CircularProgressIndicator()
                              : const Text("Add Timetable"),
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