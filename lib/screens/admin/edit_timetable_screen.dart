import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditTimetableScreen extends StatefulWidget {
  final Map timetable;

  const EditTimetableScreen({super.key, required this.timetable});

  @override
  State<EditTimetableScreen> createState() => _EditTimetableScreenState();
}

class _EditTimetableScreenState extends State<EditTimetableScreen> {
  late TextEditingController classController;
  late TextEditingController semesterController;
  late TextEditingController startController;
  late TextEditingController endController;
  late TextEditingController roomController;

  late String selectedDay;

  bool isSaving = false;

  final days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];

  @override
  void initState() {
    super.initState();
    classController = TextEditingController(text: widget.timetable["class"]);
    semesterController = TextEditingController(text: widget.timetable["semester"] ?? "");
    startController = TextEditingController(text: widget.timetable["start_time"]);
    endController = TextEditingController(text: widget.timetable["end_time"]);
    roomController = TextEditingController(text: widget.timetable["room_no"] ?? "");
    selectedDay = widget.timetable["day"] ?? "Monday";
  }

  Future<void> updateTimetable() async {
    setState(() => isSaving = true);

    final response = await AdminService.updateTimetable(
      timetableId: widget.timetable["timetable_id"].toString(),
      studentClass: classController.text.trim(),
      semester: semesterController.text.trim(),
      day: selectedDay,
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
    return TextField(controller: controller, decoration: decoration(label));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Edit Timetable")),
      body: Center(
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
                field("Start Time", startController),
                const SizedBox(height: 16),
                field("End Time", endController),
                const SizedBox(height: 16),
                field("Room No", roomController),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : updateTimetable,
                    child: isSaving
                        ? const CircularProgressIndicator()
                        : const Text("Update Timetable"),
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