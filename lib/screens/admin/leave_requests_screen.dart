import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class LeaveRequestsScreen extends StatefulWidget {
  const LeaveRequestsScreen({super.key});

  @override
  State<LeaveRequestsScreen> createState() => _LeaveRequestsScreenState();
}

class _LeaveRequestsScreenState extends State<LeaveRequestsScreen> {
  List leaves = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLeaves();
  }

  Future<void> loadLeaves() async {
    final response = await AdminService.getLeaveRequests();

    if (response["status"] == "success") {
      setState(() {
        leaves = response["leaves"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> updateStatus(String leaveId, String status) async {
    final response = await AdminService.updateLeaveStatus(
      leaveId: leaveId,
      status: status,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadLeaves();
    }
  }

  Color statusColor(String status) {
    if (status == "Approved") return Colors.green;
    if (status == "Rejected") return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Leave Requests"),
        backgroundColor: AppColors.background,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : leaves.isEmpty
              ? const Center(child: Text("No leave requests found"))
              : Center(
                  child: Container(
                    width: width > 1000 ? 900 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: ListView.builder(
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
                              leave["full_name"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "Role: ${leave["role"]}\n"
                              "Type: ${leave["leave_type"]}\n"
                              "From: ${leave["from_date"]} To: ${leave["to_date"]}\n"
                              "Reason: ${leave["reason"]}",
                            ),
                            trailing: Wrap(
                              spacing: 8,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  ),
                                  onPressed: () => updateStatus(
                                    leave["leave_id"].toString(),
                                    "Approved",
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => updateStatus(
                                    leave["leave_id"].toString(),
                                    "Rejected",
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
    );
  }
}