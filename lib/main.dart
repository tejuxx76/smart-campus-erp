import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'services/session_service.dart';

import 'screens/auth/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/student/student_dashboard.dart';
import 'screens/teacher/teacher_dashboard.dart';
import 'screens/parent/parent_dashboard.dart';
import 'screens/staff/staff_dashboard.dart';
import 'screens/management/management_dashboard.dart';

void main() {
  runApp(const SchoolManagementApp());
}

class SchoolManagementApp extends StatelessWidget {
  const SchoolManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'School Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthCheck(),
    );
  }
}

class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: SessionService.getUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginScreen();
        }

        final user = snapshot.data!;
        final role = user["role"];

        if (role == "admin") {
          return AdminDashboard(user: user);
        } else if (role == "student") {
          return StudentDashboard(user: user);
        } else if (role == "teacher") {
          return TeacherDashboard(user: user);
        } else if (role == "parent") {
          return ParentDashboard(user: user);
        } else if (role == "staff") {
          return StaffDashboard(user: user);
        } else if (role == "management") {
          return ManagementDashboard(user: user);
        }

        return const LoginScreen();
      },
    );
  }
}