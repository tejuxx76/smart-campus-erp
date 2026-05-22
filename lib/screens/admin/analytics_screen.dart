import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map data = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    final response = await AdminService.getAnalytics();

    if (response["status"] == "success") {
      setState(() {
        data = response["data"];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  double toDouble(dynamic value) {
    return double.tryParse(value.toString()) ?? 0;
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.14),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
    );
  }

  Widget chartBox({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 22),
          SizedBox(height: 260, child: child),
        ],
      ),
    );
  }

  Widget userBarChart(Map users) {
    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 36),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final labels = ["Stu", "Tea", "Staff", "Par"];
                if (value.toInt() < 0 || value.toInt() >= labels.length) {
                  return const SizedBox();
                }
                return Text(labels[value.toInt()]);
              },
            ),
          ),
        ),
        barGroups: [
          BarChartGroupData(x: 0, barRods: [
            BarChartRodData(toY: toDouble(users["students"]), width: 22)
          ]),
          BarChartGroupData(x: 1, barRods: [
            BarChartRodData(toY: toDouble(users["teachers"]), width: 22)
          ]),
          BarChartGroupData(x: 2, barRods: [
            BarChartRodData(toY: toDouble(users["staff"]), width: 22)
          ]),
          BarChartGroupData(x: 3, barRods: [
            BarChartRodData(toY: toDouble(users["parents"]), width: 22)
          ]),
        ],
      ),
    );
  }

  Widget attendancePieChart(Map attendance) {
    final present = toDouble(attendance["present"]);
    final absent = toDouble(attendance["absent"]);
    final late = toDouble(attendance["late"]);

    final total = present + absent + late;

    if (total == 0) {
      return const Center(child: Text("No attendance data"));
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 3,
        centerSpaceRadius: 45,
        sections: [
          PieChartSectionData(
            value: present,
            title: "Present",
            radius: 70,
          ),
          PieChartSectionData(
            value: absent,
            title: "Absent",
            radius: 70,
          ),
          PieChartSectionData(
            value: late,
            title: "Late",
            radius: 70,
          ),
        ],
      ),
    );
  }

  Widget feesPieChart(Map fees) {
    final paid = toDouble(fees["paid"]);
    final due = toDouble(fees["due"]);

    final total = paid + due;

    if (total == 0) {
      return const Center(child: Text("No fee data"));
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 3,
        centerSpaceRadius: 45,
        sections: [
          PieChartSectionData(
            value: paid,
            title: "Paid",
            radius: 70,
          ),
          PieChartSectionData(
            value: due,
            title: "Due",
            radius: 70,
          ),
        ],
      ),
    );
  }

  Widget leavesPieChart(Map leaves) {
    final pending = toDouble(leaves["pending"]);
    final approved = toDouble(leaves["approved"]);
    final rejected = toDouble(leaves["rejected"]);

    final total = pending + approved + rejected;

    if (total == 0) {
      return const Center(child: Text("No leave data"));
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 3,
        centerSpaceRadius: 45,
        sections: [
          PieChartSectionData(value: pending, title: "Pending", radius: 70),
          PieChartSectionData(value: approved, title: "Approved", radius: 70),
          PieChartSectionData(value: rejected, title: "Rejected", radius: 70),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final users = data["users"] ?? {};
    final attendance = data["attendance"] ?? {};
    final fees = data["fees"] ?? {};
    final leaves = data["leaves"] ?? {};

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Analytics Dashboard"),
        backgroundColor: AppColors.background,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      statCard(
                        "Students",
                        users["students"].toString(),
                        Icons.groups,
                        Colors.blue,
                      ),
                      statCard(
                        "Teachers",
                        users["teachers"].toString(),
                        Icons.school,
                        Colors.purple,
                      ),
                      statCard(
                        "Staff",
                        users["staff"].toString(),
                        Icons.badge,
                        Colors.green,
                      ),
                      statCard(
                        "Parents",
                        users["parents"].toString(),
                        Icons.family_restroom,
                        Colors.orange,
                      ),
                      statCard(
                        "Fees Paid",
                        "₹${fees["paid"]}",
                        Icons.payments,
                        Colors.teal,
                      ),
                      statCard(
                        "Fees Due",
                        "₹${fees["due"]}",
                        Icons.pending_actions,
                        Colors.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  chartBox(
                    title: "Users Overview",
                    child: userBarChart(users),
                  ),
                  const SizedBox(height: 24),
                  chartBox(
                    title: "Attendance Overview",
                    child: attendancePieChart(attendance),
                  ),
                  const SizedBox(height: 24),
                  chartBox(
                    title: "Fees Overview",
                    child: feesPieChart(fees),
                  ),
                  const SizedBox(height: 24),
                  chartBox(
                    title: "Leave Requests Overview",
                    child: leavesPieChart(leaves),
                  ),
                ],
              ),
            ),
    );
  }
}