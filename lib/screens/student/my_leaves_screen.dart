import 'package:flutter/material.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';

class MyLeavesScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const MyLeavesScreen({
    super.key,
    required this.user,
  });

  @override
  State<MyLeavesScreen> createState() => _MyLeavesScreenState();
}

class _MyLeavesScreenState extends State<MyLeavesScreen> {
  List leaves = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLeaves();
  }

  Future<void> loadLeaves() async {
    final response = await StudentService.getMyLeaves(
      userId: widget.user["user_id"].toString(),
    );

    if (response["status"] == "success") {
      setState(() {
        leaves = response["leaves"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Color statusColor(String status) {
    if (status == "Approved") return Colors.green;
    if (status == "Rejected") return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("My Leave Requests")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : leaves.isEmpty
              ? const Center(child: Text("No leave requests found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: leaves.length,
                  itemBuilder: (context, index) {
                    final leave = leaves[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              statusColor(leave["status"]).withOpacity(0.15),
                          child: Icon(
                            Icons.event_busy,
                            color: statusColor(leave["status"]),
                          ),
                        ),
                        title: Text(
                          leave["leave_type"] ?? "",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "From: ${leave["from_date"]}\n"
                          "To: ${leave["to_date"]}\n"
                          "Reason: ${leave["reason"]}",
                        ),
                        trailing: Text(
                          leave["status"] ?? "",
                          style: TextStyle(
                            color: statusColor(leave["status"]),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}