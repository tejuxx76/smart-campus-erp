import 'package:flutter/material.dart';

import '../../services/chat_service.dart';
import '../../theme/app_colors.dart';
import 'chat_screen.dart';

class ChatUsersScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const ChatUsersScreen({
    super.key,
    required this.user,
  });

  @override
  State<ChatUsersScreen> createState() => _ChatUsersScreenState();
}

class _ChatUsersScreenState extends State<ChatUsersScreen> {
  List users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    try {
      final response = await ChatService.getChatUsers(
        role: widget.user["role"].toString(),
      );

      if (!mounted) return;

      setState(() {
        if (response["status"] == "success") {
          users = response["users"];
        }
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Chats"),
        backgroundColor: AppColors.background,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : users.isEmpty
              ? const Center(child: Text("No users found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final chatUser = users[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                        title: Text(chatUser["full_name"] ?? ""),
                        subtitle: Text(chatUser["role"] ?? ""),
                        trailing: const Icon(Icons.chat),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                currentUser: widget.user,
                                receiverUser: chatUser,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}