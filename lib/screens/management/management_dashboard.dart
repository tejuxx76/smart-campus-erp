import 'package:flutter/material.dart';

class ManagementDashboard extends StatelessWidget {
  final Map<String, dynamic> user;

  const ManagementDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Management Dashboard")),
      body: Center(
        child: Text("Welcome Management ${user['full_name']}"),
      ),
    );
  }
}