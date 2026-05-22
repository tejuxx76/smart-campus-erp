import 'package:flutter/material.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';

class ApplyLeaveScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const ApplyLeaveScreen({
    super.key,
    required this.user,
  });

  @override
  State<ApplyLeaveScreen> createState() => _ApplyLeaveScreenState();
}

class _ApplyLeaveScreenState extends State<ApplyLeaveScreen> {
  final leaveTypeController = TextEditingController();
  final fromDateController = TextEditingController();
  final toDateController = TextEditingController();
  final reasonController = TextEditingController();

  bool isLoading = false;

  Future<void> applyLeave() async {
    if (leaveTypeController.text.isEmpty ||
        fromDateController.text.isEmpty ||
        toDateController.text.isEmpty ||
        reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    final response = await StudentService.applyLeave(
      userId: widget.user["user_id"].toString(),
      leaveType: leaveTypeController.text.trim(),
      fromDate: fromDateController.text.trim(),
      toDate: toDateController.text.trim(),
      reason: reasonController.text.trim(),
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
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Apply Leave")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: width > 800 ? 650 : double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              children: [
                buildField("Leave Type", leaveTypeController),
                const SizedBox(height: 16),
                buildField("From Date (2026-05-20)", fromDateController),
                const SizedBox(height: 16),
                buildField("To Date (2026-05-21)", toDateController),
                const SizedBox(height: 16),
                buildField("Reason", reasonController, maxLines: 4),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : applyLeave,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Submit Leave Request"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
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