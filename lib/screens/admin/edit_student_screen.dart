import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditStudentScreen extends StatefulWidget {
  final Map student;

  const EditStudentScreen({
    super.key,
    required this.student,
  });

  @override
  State<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends State<EditStudentScreen> {
  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController classController;
  late TextEditingController rollNoController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    fullNameController =
        TextEditingController(text: widget.student["full_name"]);
    emailController = TextEditingController(text: widget.student["email"]);
    phoneController = TextEditingController(text: widget.student["phone"]);
    classController = TextEditingController(text: widget.student["class"]);
    rollNoController = TextEditingController(text: widget.student["roll_no"]);
  }

  Future<void> updateStudent() async {
    setState(() => isLoading = true);

    final response = await AdminService.updateStudent(
      studentId: widget.student["student_id"].toString(),
      fullName: fullNameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      studentClass: classController.text.trim(),
      rollNo: rollNoController.text.trim(),
    );

    setState(() => isLoading = false);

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
      appBar: AppBar(title: const Text("Edit Student")),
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
                buildField("Full Name", fullNameController),
                const SizedBox(height: 16),
                buildField("Email", emailController),
                const SizedBox(height: 16),
                buildField("Phone", phoneController),
                const SizedBox(height: 16),
                buildField("Class", classController),
                const SizedBox(height: 16),
                buildField("Roll No", rollNoController),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateStudent,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Update Student"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}