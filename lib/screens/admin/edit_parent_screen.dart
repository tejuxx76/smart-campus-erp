import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditParentScreen extends StatefulWidget {
  final Map parent;

  const EditParentScreen({
    super.key,
    required this.parent,
  });

  @override
  State<EditParentScreen> createState() => _EditParentScreenState();
}

class _EditParentScreenState extends State<EditParentScreen> {
  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController fatherNameController;
  late TextEditingController motherNameController;
  late TextEditingController fatherPhoneController;
  late TextEditingController motherPhoneController;
  late TextEditingController relationController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    fullNameController = TextEditingController(text: widget.parent["full_name"]);
    emailController = TextEditingController(text: widget.parent["email"]);
    phoneController = TextEditingController(text: widget.parent["phone"]);
    fatherNameController =
        TextEditingController(text: widget.parent["father_name"]);
    motherNameController =
        TextEditingController(text: widget.parent["mother_name"]);
    fatherPhoneController =
        TextEditingController(text: widget.parent["father_phone"]);
    motherPhoneController =
        TextEditingController(text: widget.parent["mother_phone"]);
    relationController =
        TextEditingController(text: widget.parent["relation_with_student"]);
  }

  Future<void> updateParent() async {
    setState(() => isLoading = true);

    final response = await AdminService.updateParent(
      parentId: widget.parent["parent_id"].toString(),
      fullName: fullNameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      fatherName: fatherNameController.text.trim(),
      motherName: motherNameController.text.trim(),
      fatherPhone: fatherPhoneController.text.trim(),
      motherPhone: motherPhoneController.text.trim(),
      relation: relationController.text.trim(),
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
      appBar: AppBar(title: const Text("Edit Parent")),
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
                buildField("Parent Full Name", fullNameController),
                const SizedBox(height: 16),
                buildField("Email", emailController),
                const SizedBox(height: 16),
                buildField("Phone", phoneController),
                const SizedBox(height: 16),
                buildField("Father Name", fatherNameController),
                const SizedBox(height: 16),
                buildField("Mother Name", motherNameController),
                const SizedBox(height: 16),
                buildField("Father Phone", fatherPhoneController),
                const SizedBox(height: 16),
                buildField("Mother Phone", motherPhoneController),
                const SizedBox(height: 16),
                buildField("Relation With Student", relationController),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateParent,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Update Parent"),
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