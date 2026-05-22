import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class NotificationScreen extends StatefulWidget {
  final String role;
  final bool isAdmin;

  const NotificationScreen({
    super.key,
    required this.role,
    this.isAdmin = false,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List notifications = [];

  bool isLoading = true;
  bool isSending = false;

  final titleController = TextEditingController();
  final messageController = TextEditingController();

  String targetRole = "all";

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    final response = await AdminService.getNotifications(role: widget.role);

    if (response["status"] == "success") {
      setState(() {
        notifications = response["notifications"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> sendNotification() async {
    if (titleController.text.isEmpty || messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill title and message")),
      );
      return;
    }

    setState(() => isSending = true);

    final response = await AdminService.addNotification(
      title: titleController.text.trim(),
      message: messageController.text.trim(),
      targetRole: targetRole,
    );

    setState(() => isSending = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      titleController.clear();
      messageController.clear();
      loadNotifications();
    }
  }

  Future<void> deleteNotification(String id) async {
    final response = await AdminService.deleteNotification(
      notificationId: id,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadNotifications();
    }
  }

  InputDecoration decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Widget adminSendBox() {
    if (!widget.isAdmin) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          TextField(
            controller: titleController,
            decoration: decoration("Notification Title"),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: messageController,
            maxLines: 4,
            decoration: decoration("Message"),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: targetRole,
            decoration: decoration("Send To"),
            items: const [
              DropdownMenuItem(value: "all", child: Text("All")),
              DropdownMenuItem(value: "student", child: Text("Students")),
              DropdownMenuItem(value: "teacher", child: Text("Teachers")),
              DropdownMenuItem(value: "parent", child: Text("Parents")),
              DropdownMenuItem(value: "staff", child: Text("Staff")),
              DropdownMenuItem(value: "management", child: Text("Management")),
            ],
            onChanged: (value) {
              setState(() => targetRole = value!);
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: isSending ? null : sendNotification,
              icon: const Icon(Icons.send),
              label: Text(isSending ? "Sending..." : "Send Notification"),
            ),
          ),
        ],
      ),
    );
  }

  Widget notificationCard(Map item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.notifications),
        ),
        title: Text(
          item["title"] ?? "",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${item["message"] ?? ""}\nTarget: ${item["target_role"] ?? ""}\n${item["created_at"] ?? ""}",
        ),
        trailing: widget.isAdmin
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  deleteNotification(item["notification_id"].toString());
                },
              )
            : null,
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: AppColors.background,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  adminSendBox(),
                  notifications.isEmpty
                      ? const Center(child: Text("No notifications found"))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            return notificationCard(notifications[index]);
                          },
                        ),
                ],
              ),
            ),
    );
  }
}