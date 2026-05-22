import 'package:flutter/material.dart';

class StaffDashboard extends StatelessWidget {
  final Map<String, dynamic> user;

  const StaffDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Staff Dashboard")),
      body: Center(
        child: Text("Welcome Staff ${user['full_name']}"),
      ),
    );
  }
}