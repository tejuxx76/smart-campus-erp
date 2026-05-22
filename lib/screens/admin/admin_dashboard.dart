import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/responsive.dart';
import '../../services/admin_service.dart';
import '../../services/session_service.dart';

import 'add_student_screen.dart';
import 'student_list_screen.dart';
import 'teacher_list_screen.dart';
import 'staff_list_screen.dart';
import 'parent_list_screen.dart';
import 'attendance_screen.dart';
import 'timetable_screen.dart';
import 'fees_screen.dart';
import 'results_screen.dart';
import 'notice_screen.dart';
import 'leave_requests_screen.dart';
import '../auth/login_screen.dart';
import 'analytics_screen.dart';
import 'upload_profile_screen.dart';
import 'notification_screen.dart';
import 'subject_list_screen.dart';

class AdminDashboard extends StatefulWidget {
  final Map<String, dynamic> user;

  const AdminDashboard({super.key, required this.user});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> fade;

  String totalStudents = "0";
  String totalTeachers = "0";
  String totalStaff = "0";
  String totalSubjects = "0";
  bool statsLoading = true;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    fade = CurvedAnimation(parent: controller, curve: Curves.easeIn);
    controller.forward();

    loadStats();
  }

  Future<void> loadStats() async {
    try {
      final response = await AdminService.getDashboardStats();

      if (response["status"] == "success") {
        setState(() {
          totalStudents = response["data"]["students"].toString();
          totalTeachers = response["data"]["teachers"].toString();
          totalStaff = response["data"]["staff"].toString();
          totalSubjects = response["data"]["subjects"].toString();
          statsLoading = false;
        });
      } else {
        setState(() => statsLoading = false);
      }
    } catch (e) {
      setState(() => statsLoading = false);
      debugPrint("Stats Error: $e");
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobile ? Drawer(child: sidebarContent()) : null,
      appBar: isMobile
          ? AppBar(
              title: const Text("Admin Dashboard"),
              backgroundColor: AppColors.background,
            )
          : null,
      body: Row(
        children: [
          if (!isMobile)
            Container(
              width: Responsive.isTablet(context) ? 220 : 260,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: sidebarContent(),
            ),
          Expanded(
            child: FadeTransition(
              opacity: fade,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 18 : 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    topHeader(context),
                    const SizedBox(height: 28),
                    statsGrid(context),
                    const SizedBox(height: 28),
                    bottomPanels(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sidebarContent() {
    return Column(
      children: [
        const SizedBox(height: 35),
        const Icon(
          Icons.school_rounded,
          color: Colors.white,
          size: 52,
        ),
        const SizedBox(height: 12),
        const Text(
          "Smart Campus",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 25),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                sidebarItem(Icons.dashboard, "Dashboard", true),
                sidebarItem(Icons.people, "Students", false),
                sidebarItem(Icons.person, "Teachers", false),
                sidebarItem(Icons.menu_book, "Subjects", false),
                sidebarItem(Icons.badge, "Staff", false),
                sidebarItem(Icons.family_restroom, "Parents", false),
                sidebarItem(Icons.check_circle, "Attendance", false),
                sidebarItem(Icons.campaign, "Notices", false),
                sidebarItem(Icons.payments, "Fees", false),
                sidebarItem(Icons.calendar_month, "Timetable", false),
                sidebarItem(Icons.bar_chart, "Results", false),
                sidebarItem(Icons.event_busy, "Leave Requests", false),
                sidebarItem(Icons.account_circle, "Profile Upload", false),
                sidebarItem(Icons.notifications, "Notifications", false),
                sidebarItem(Icons.analytics, "Analytics", false),
                const SizedBox(height: 30),
                sidebarItem(Icons.logout, "Logout", false),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget topHeader(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Container(
      padding: EdgeInsets.all(isMobile ? 22 : 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.25),
            blurRadius: 25,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                avatar(),
                const SizedBox(height: 18),
                headerText(isMobile),
              ],
            )
          : Row(
              children: [
                Expanded(child: headerText(isMobile)),
                avatar(),
              ],
            ),
    );
  }

  Widget headerText(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Welcome, ${widget.user['full_name']}",
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 24 : 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Modern smart school management dashboard",
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ],
    );
  }

  Widget avatar() {
    final profileImage = widget.user['profile_image'];
    final fullName = widget.user['full_name'].toString();

    String getInitials(String name) {
      final parts = name.trim().split(" ");

      if (parts.length >= 2) {
        return parts[0][0].toUpperCase() + parts[1][0].toUpperCase();
      }

      return name[0].toUpperCase();
    }

    if (profileImage != null && profileImage.toString().isNotEmpty) {
      return CircleAvatar(
        radius: 28,
        backgroundImage: NetworkImage(
          "http://localhost/school_management_system/$profileImage?v=${DateTime.now().millisecondsSinceEpoch}",
        ),
      );
    }

    return CircleAvatar(
      radius: 28,
      backgroundColor: Colors.white,
      child: Text(
        getInitials(fullName),
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget statsGrid(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount;

    if (width < 600) {
      crossAxisCount = 1;
    } else if (width < 1000) {
      crossAxisCount = 2;
    } else if (width < 1400) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 4;
    }

    if (statsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 18,
      mainAxisSpacing: 18,
      childAspectRatio: width < 600
          ? 3.2
          : width < 1000
              ? 2.6
              : width < 1400
                  ? 3.0
                  : 2.2,
      children: [
        StatCard(
          title: "Students",
          value: totalStudents,
          icon: Icons.groups,
          color: const Color(0xFF2563EB),
        ),
        StatCard(
          title: "Teachers",
          value: totalTeachers,
          icon: Icons.school,
          color: const Color(0xFF7C3AED),
        ),
        StatCard(
          title: "Staff",
          value: totalStaff,
          icon: Icons.people_alt,
          color: const Color(0xFF16A34A),
        ),
        StatCard(
          title: "Subjects",
          value: totalSubjects,
          icon: Icons.menu_book,
          color: const Color(0xFFF97316),
        ),
      ],
    );
  }

  Widget bottomPanels(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final quickActions = [
      ActionBox(
        Icons.person_add,
        "Add Student",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddStudentScreen()),
          );
        },
      ),
      ActionBox(
        Icons.note_add,
        "Add Notice",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoticeScreen()),
          );
        },
      ),
      ActionBox(
        Icons.event,
        "Create Event",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoticeScreen()),
          );
        },
      ),
      ActionBox(
        Icons.assignment,
        "Generate Report",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
          );
        },
      ),
    ];

    if (width < 1100) {
      return Column(
        children: [
          glassPanel(
            title: "Quick Actions",
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: quickActions,
            ),
          ),
          const SizedBox(height: 22),
          glassPanel(
            title: "Recent Activity",
            child: const Column(
              children: [
                ActivityTile("New student registered"),
                ActivityTile("Attendance updated"),
                ActivityTile("Fees payment received"),
                ActivityTile("Timetable modified"),
              ],
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: glassPanel(
            title: "Quick Actions",
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: quickActions,
            ),
          ),
        ),
        const SizedBox(width: 22),
        Expanded(
          child: glassPanel(
            title: "Recent Activity",
            child: const Column(
              children: [
                ActivityTile("New student registered"),
                ActivityTile("Attendance updated"),
                ActivityTile("Fees payment received"),
                ActivityTile("Timetable modified"),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void openScreen(String title) {
    if (title == "Students") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const StudentListScreen()),
      );
    } else if (title == "Teachers") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const TeacherListScreen()),
      );
    } 
    else if (title == "Subjects") {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const SubjectListScreen()),
  );
}

    else if (title == "Staff") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const StaffListScreen()),
      );
    } else if (title == "Parents") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ParentListScreen()),
      );
    } else if (title == "Attendance") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AttendanceScreen()),
      );
    } 
    
    
    
    else if (title == "Timetable") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const TimetableScreen()),
      );
    } else if (title == "Fees") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const FeesScreen()),
      );
    } else if (title == "Results") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ResultsScreen()),
      );
    } else if (title == "Notices") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NoticeScreen()),
      );
    } else if (title == "Leave Requests") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LeaveRequestsScreen()),
      );
    } else if (title == "Profile Upload") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UploadProfileScreen(user: widget.user),
        ),
      );
    } else if (title == "Notifications") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const NotificationScreen(
            role: "admin",
            isAdmin: true,
          ),
        ),
      );
    } else if (title == "Analytics") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
      );
    } else if (title == "Logout") {
      SessionService.logout();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Widget sidebarItem(IconData icon, String title, bool active) {
    return InkWell(
      onTap: () => openScreen(title),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: active ? Colors.white.withOpacity(0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget glassPanel({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.18),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 18),
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ActionBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ActionBox(
    this.icon,
    this.title, {
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: Responsive.isMobile(context) ? 130 : 150,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEFF6FF), Color(0xFFF8FAFC)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 34),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class ActivityTile extends StatelessWidget {
  final String title;

  const ActivityTile(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFE0F2FE),
        child: Icon(Icons.notifications, color: AppColors.primary),
      ),
      title: Text(title),
      subtitle: const Text("Just now"),
    );
  }
}