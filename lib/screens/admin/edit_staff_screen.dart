import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditStaffScreen extends StatefulWidget {
  final Map staff;

  const EditStaffScreen({
    super.key,
    required this.staff,
  });

  @override
  State<EditStaffScreen> createState() => _EditStaffScreenState();
}

class _EditStaffScreenState extends State<EditStaffScreen> {
  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController employeeIdController;
  late TextEditingController departmentController;
  late TextEditingController designationController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    fullNameController = TextEditingController(text: widget.staff["full_name"]);
    emailController = TextEditingController(text: widget.staff["email"]);
    phoneController = TextEditingController(text: widget.staff["phone"]);
    employeeIdController =
        TextEditingController(text: widget.staff["employee_id"]);
    departmentController =
        TextEditingController(text: widget.staff["department"]);
    designationController =
        TextEditingController(text: widget.staff["designation"]);
  }

  Future<void> updateStaff() async {
    setState(() => isLoading = true);

    final response = await AdminService.updateStaff(
      staffId: widget.staff["staff_id"].toString(),
      fullName: fullNameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      employeeId: employeeIdController.text.trim(),
      department: departmentController.text.trim(),
      designation: designationController.text.trim(),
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
      appBar: AppBar(title: const Text("Edit Staff")),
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
                buildField("Employee ID", employeeIdController),
                const SizedBox(height: 16),
                buildField("Department", departmentController),
                const SizedBox(height: 16),
                buildField("Designation", designationController),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateStaff,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Update Staff"),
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