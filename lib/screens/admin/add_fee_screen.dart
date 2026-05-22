import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class AddFeeScreen extends StatefulWidget {
  const AddFeeScreen({super.key});

  @override
  State<AddFeeScreen> createState() => _AddFeeScreenState();
}

class _AddFeeScreenState extends State<AddFeeScreen> {
  List students = [];
  String? selectedStudentId;

  final totalController = TextEditingController();
  final paidController = TextEditingController();
  final methodController = TextEditingController();
  final transactionController = TextEditingController();
  final paymentDateController = TextEditingController();
  final dueDateController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final response = await AdminService.getStudents();

    if (response["status"] == "success") {
      setState(() {
        students = response["students"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> addFee() async {
    if (selectedStudentId == null ||
        totalController.text.isEmpty ||
        paidController.text.isEmpty ||
        dueDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    setState(() => isSaving = true);

    final response = await AdminService.addFee(
      studentId: selectedStudentId!,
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Add Fee")),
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
                      DropdownButtonFormField<String>(
                        value: selectedStudentId,
                        decoration: decoration("Select Student"),
                        items: students.map<DropdownMenuItem<String>>((s) {
                          return DropdownMenuItem(
                            value: s["student_id"].toString(),
                            child: Text("${s["full_name"]} - ${s["class"]}"),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedStudentId = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      field("Total Amount", totalController),
                      const SizedBox(height: 16),
                      field("Paid Amount", paidController),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(

  value: methodController.text.isEmpty
      ? null
      : methodController.text,

  decoration: decoration("Payment Method"),

  items: const [

    DropdownMenuItem(
      value: "Cash",
      child: Text("Cash"),
    ),

    DropdownMenuItem(
      value: "UPI",
      child: Text("UPI"),
    ),

    DropdownMenuItem(
      value: "Card",
      child: Text("Card"),
    ),

    DropdownMenuItem(
      value: "Bank Transfer",
      child: Text("Bank Transfer"),
    ),
  ],

  onChanged: (value) {

    setState(() {

      methodController.text = value!;
    });
  },
),
                      const SizedBox(height: 16),
                      field("Transaction ID", transactionController),
                      const SizedBox(height: 16),
                      field("Payment Date (2026-05-21)", paymentDateController),
                      const SizedBox(height: 16),
                      field("Due Date (2026-05-30)", dueDateController),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : addFee,
                          child: isSaving
                              ? const CircularProgressIndicator()
                              : const Text("Add Fee"),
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