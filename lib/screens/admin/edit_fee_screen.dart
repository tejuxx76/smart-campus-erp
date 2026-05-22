import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class EditFeeScreen extends StatefulWidget {
  final Map fee;

  const EditFeeScreen({
    super.key,
    required this.fee,
  });

  @override
  State<EditFeeScreen> createState() => _EditFeeScreenState();
}

class _EditFeeScreenState extends State<EditFeeScreen> {
  late TextEditingController totalController;
  late TextEditingController paidController;
  late TextEditingController methodController;
  late TextEditingController transactionController;
  late TextEditingController paymentDateController;
  late TextEditingController dueDateController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    totalController = TextEditingController(text: widget.fee["total_amount"]);
    paidController = TextEditingController(text: widget.fee["paid_amount"]);
    methodController = TextEditingController(text: widget.fee["payment_method"] ?? "");
    transactionController = TextEditingController(text: widget.fee["transaction_id"] ?? "");
    paymentDateController = TextEditingController(text: widget.fee["payment_date"] ?? "");
    dueDateController = TextEditingController(text: widget.fee["due_date"] ?? "");
  }

  Future<void> updateFee() async {
    if (totalController.text.isEmpty ||
        paidController.text.isEmpty ||
        dueDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Required fields missing")),
      );
      return;
    }

    setState(() => isSaving = true);

    final response = await AdminService.updateFee(
      feeId: widget.fee["fee_id"].toString(),
      totalAmount: totalController.text.trim(),
      paidAmount: paidController.text.trim(),
      paymentMethod: methodController.text.trim(),
      transactionId: transactionController.text.trim(),
      paymentDate: paymentDateController.text.trim(),
      dueDate: dueDateController.text.trim(),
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
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: label.contains("Amount") ? TextInputType.number : TextInputType.text,
      decoration: decoration(label),
    );
  }

  @override
  void dispose() {
    totalController.dispose();
    paidController.dispose();
    methodController.dispose();
    transactionController.dispose();
    paymentDateController.dispose();
    dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fee = widget.fee;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Edit Fee")),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fee["student_name"] ?? "",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Class: ${fee["class"] ?? ""} | Roll: ${fee["roll_no"] ?? ""}",
                  style: const TextStyle(color: AppColors.textGrey),
                ),
                const SizedBox(height: 24),
                field("Total Amount", totalController),
                const SizedBox(height: 16),
                field("Paid Amount", paidController),
                const SizedBox(height: 16),
                field("Payment Method", methodController),
                const SizedBox(height: 16),
                field("Transaction ID", transactionController),
                const SizedBox(height: 16),
                field("Payment Date", paymentDateController),
                const SizedBox(height: 16),
                field("Due Date", dueDateController),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : updateFee,
                    child: isSaving
                        ? const CircularProgressIndicator()
                        : const Text("Update Fee"),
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