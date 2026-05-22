import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditTeacherScreen extends StatefulWidget {
  final Map teacher;

  const EditTeacherScreen({
    super.key,
    required this.teacher,
  });

  @override
  State<EditTeacherScreen> createState() => _EditTeacherScreenState();
}

class _EditTeacherScreenState extends State<EditTeacherScreen> {
  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController departmentController;
  late TextEditingController employeeIdController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    fullNameController =
        TextEditingController(text: widget.teacher["full_name"]);
    emailController = TextEditingController(text: widget.teacher["email"]);
    phoneController = TextEditingController(text: widget.teacher["phone"]);
    departmentController =
        TextEditingController(text: widget.teacher["department"]);
    employeeIdController =
        TextEditingController(text: widget.teacher["employee_id"]);
  }

  Future<void> updateTeacher() async {
    setState(() => isLoading = true);

    final response = await AdminService.updateTeacher(
      teacherId: widget.teacher["teacher_id"].toString(),
      fullName: fullNameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      department: departmentController.text.trim(),
      employeeId: employeeIdController.text.trim(),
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
      appBar: AppBar(title: const Text("Edit Teacher")),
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
                buildField("Department", departmentController),
                const SizedBox(height: 16),
                buildField("Employee ID", employeeIdController),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateTeacher,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Update Teacher"),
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