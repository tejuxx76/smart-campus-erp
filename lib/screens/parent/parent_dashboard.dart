import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../services/session_service.dart';

import '../auth/login_screen.dart';
import '../admin/notice_screen.dart';
import 'parent_attendance_screen.dart';
import 'parent_results_screen.dart';
import '../admin/notification_screen.dart';

class ParentDashboard extends StatelessWidget {

  final Map<String, dynamic> user;

  const ParentDashboard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(

        title: const Text("Parent Dashboard"),

        actions: [

          IconButton(

            icon: const Icon(Icons.logout),

            onPressed: () {

              SessionService.logout();

              Navigator.pushAndRemoveUntil(

                context,

                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),

                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Padding(

        padding: const EdgeInsets.all(24),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Text(
              "Welcome, ${user['full_name']}",

              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Parent portal",
              style: TextStyle(color: AppColors.textGrey),
            ),

            const SizedBox(height: 28),

            Wrap(

              spacing: 18,
              runSpacing: 18,

              children: [

                // Child Results
                dashboardCard(

                  context: context,

                  icon: Icons.bar_chart,

                  title: "Child Results",

                  onTap: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (context) =>
                            ParentResultsScreen(
                          user: user,
                        ),
                      ),
                    );
                  },
                ),

                // Notices
                dashboardCard(

                  context: context,

                  icon: Icons.campaign,

                  title: "Notices",

                  onTap: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (context) =>
                            const NoticeScreen(),
                      ),
                    );
                  },
                ),

                dashboardCard(
  context: context,
  icon: Icons.notifications,
  title: "Notifications",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationScreen(
          role: user["role"],
        ),
      ),
    );
  },
),

                dashboardCard(
  context: context,
  icon: Icons.check_circle,
  title: "Child Attendance",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ParentAttendanceScreen(user: user),
      ),
    );
  },
),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {

    return GestureDetector(

      onTap: onTap,

      child: Container(

        width: 220,

        padding: const EdgeInsets.all(22),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius: BorderRadius.circular(22),

          boxShadow: [

            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: Column(

          children: [

            Icon(
              icon,
              color: AppColors.primary,
              size: 42,
            ),

            const SizedBox(height: 12),

            Text(
              title,

              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}