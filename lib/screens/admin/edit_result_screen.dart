import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditResultScreen extends StatefulWidget {
  final Map result;

  const EditResultScreen({super.key, required this.result});

  @override
  State<EditResultScreen> createState() => _EditResultScreenState();
}

class _EditResultScreenState extends State<EditResultScreen> {
  late TextEditingController examController;
  late TextEditingController marksController;
  late TextEditingController totalController;
  late TextEditingController remarksController;
  late TextEditingController dateController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    examController = TextEditingController(text: widget.result["exam_name"]);
    marksController = TextEditingController(text: widget.result["marks_obtained"]);
    totalController = TextEditingController(text: widget.result["total_marks"]);
    remarksController = TextEditingController(text: widget.result["remarks"] ?? "");
    dateController = TextEditingController(text: widget.result["result_date"]);
  }

  Future<void> updateResult() async {
    setState(() => isSaving = true);

    final response = await AdminService.updateResult(
      resultId: widget.result["result_id"].toString(),
      examName: examController.text.trim(),
      marksObtained: marksController.text.trim(),
      totalMarks: totalController.text.trim(),
      remarks: remarksController.text.trim(),
      resultDate: dateController.text.trim(),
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Edit Result")),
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
                field("Exam Name", examController),
                const SizedBox(height: 16),
                field("Marks Obtained", marksController),
                const SizedBox(height: 16),
                field("Total Marks", totalController),
                const SizedBox(height: 16),
                field("Remarks", remarksController),
                const SizedBox(height: 16),
                field("Result Date", dateController),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : updateResult,
                    child: isSaving
                        ? const CircularProgressIndicator()
                        : const Text("Update Result"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}