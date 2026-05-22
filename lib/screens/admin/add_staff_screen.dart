import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final employeeIdController = TextEditingController();
  final departmentController = TextEditingController();
  final designationController = TextEditingController();

  bool isLoading = false;

  Future<void> addStaff() async {
    if (fullNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        phoneController.text.isEmpty ||
        employeeIdController.text.isEmpty ||
        departmentController.text.isEmpty ||
        designationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    final response = await AdminService.addStaff(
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
      fullNameController.clear();
      emailController.clear();
      phoneController.clear();
      employeeIdController.clear();
      departmentController.clear();
      designationController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Add Staff")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: width > 900 ? 700 : double.infinity,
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
                    onPressed: isLoading ? null : addStaff,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Add Staff"),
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