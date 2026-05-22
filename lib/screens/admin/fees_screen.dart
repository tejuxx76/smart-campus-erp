import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_fee_screen.dart';
import 'edit_fee_screen.dart';

class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  List fees = [];
  List filteredFees = [];

  final searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFees();
  }

  Future<void> loadFees() async {
    setState(() => isLoading = true);

    final response = await AdminService.getFees();

    if (response["status"] == "success") {
      setState(() {
        fees = response["fees"];
        filteredFees = fees;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchFees(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredFees = fees.where((item) {
        final name = item["student_name"].toString().toLowerCase();
        final studentClass = item["class"].toString().toLowerCase();
        final roll = item["roll_no"].toString().toLowerCase();
        final status = item["payment_status"].toString().toLowerCase();
        final dueDate = item["due_date"].toString().toLowerCase();

        return name.contains(query) ||
            studentClass.contains(query) ||
            roll.contains(query) ||
            status.contains(query) ||
            dueDate.contains(query);
      }).toList();
    });
  }

  Future<void> deleteFee(String feeId) async {
    final response = await AdminService.deleteFee(feeId: feeId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadFees();
    }
  }

  void confirmDelete(String feeId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Fee"),
          content: const Text("Are you sure you want to delete this fee record?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteFee(feeId);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<void> openAddScreen() async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddFeeScreen()),
    );

    if (added == true) {
      loadFees();
    }
  }

  Future<void> openEditScreen(Map fee) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditFeeScreen(fee: fee)),
    );

    if (updated == true) {
      loadFees();
    }
  }

  Color statusColor(String status) {
    if (status == "Paid") return Colors.green;
    if (status == "Pending") return Colors.red;
    if (status == "Partial") return Colors.orange;
    return AppColors.primary;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Fees"),
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: openAddScreen,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : fees.isEmpty
              ? const Center(child: Text("No fee records found"))
              : Center(
                  child: Container(
                    width: width > 1100 ? 1000 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: searchFees,
                          decoration: InputDecoration(
                            hintText: "Search by student, class, roll, status, due date",
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: filteredFees.isEmpty
                              ? const Center(child: Text("No matching fees"))
                              : ListView.builder(
                                  itemCount: filteredFees.length,
                                  itemBuilder: (context, index) {
                                    final item = filteredFees[index];

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.06),
                                            blurRadius: 16,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              statusColor(item["payment_status"] ?? "").withOpacity(0.15),
                                          child: Icon(
                                            Icons.payments,
                                            color: statusColor(item["payment_status"] ?? ""),
                                          ),
                                        ),
                                        title: Text(
                                          item["student_name"] ?? "",
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text(
                                          "Class: ${item["class"] ?? ""} | Roll: ${item["roll_no"] ?? ""}\n"
                                          "Total: ₹${item["total_amount"] ?? ""} | Paid: ₹${item["paid_amount"] ?? ""} | Due: ₹${item["due_amount"] ?? ""}\n"
                                          "Due Date: ${item["due_date"] ?? ""} | Method: ${item["payment_method"] ?? "N/A"}",
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              item["payment_status"] ?? "",
                                              style: TextStyle(
                                                color: statusColor(item["payment_status"] ?? ""),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.edit, color: Colors.blue),
                                              onPressed: () => openEditScreen(item),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete, color: Colors.red),
                                              onPressed: () => confirmDelete(
                                                item["fee_id"].toString(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}