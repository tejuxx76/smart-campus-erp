import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_timetable_screen.dart';
import 'edit_timetable_screen.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  List timetable = [];
  List filteredTimetable = [];

  final searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTimetable();
  }

  Future<void> loadTimetable() async {
    final response = await AdminService.getTimetable();

    if (response["status"] == "success") {
      setState(() {
        timetable = response["timetable"];
        filteredTimetable = timetable;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchTimetable(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredTimetable = timetable.where((item) {
        final day = item["day"].toString().toLowerCase();
        final subject = item["subject_name"].toString().toLowerCase();
        final teacher = item["teacher_name"].toString().toLowerCase();
        final studentClass = item["class"].toString().toLowerCase();
        final room = item["room_no"].toString().toLowerCase();

        return day.contains(query) ||
            subject.contains(query) ||
            teacher.contains(query) ||
            studentClass.contains(query) ||
            room.contains(query);
      }).toList();
    });
  }

  Future<void> deleteTimetable(String timetableId) async {
    final response = await AdminService.deleteTimetable(timetableId: timetableId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadTimetable();
    }
  }

  void confirmDelete(String timetableId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Timetable"),
        content: const Text("Are you sure you want to delete this timetable?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              deleteTimetable(timetableId);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Future<void> openAddScreen() async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTimetableScreen()),
    );

    if (added == true) loadTimetable();
  }

  Future<void> openEditScreen(Map item) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditTimetableScreen(timetable: item)),
    );

    if (updated == true) loadTimetable();
  }

  Color dayColor(String day) {
    switch (day) {
      case "Monday":
        return Colors.blue;
      case "Tuesday":
        return Colors.purple;
      case "Wednesday":
        return Colors.green;
      case "Thursday":
        return Colors.orange;
      case "Friday":
        return Colors.red;
      case "Saturday":
        return Colors.teal;
      default:
        return AppColors.primary;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Timetable"),
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: openAddScreen,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : timetable.isEmpty
              ? const Center(child: Text("No timetable records found"))
              : Center(
                  child: Container(
                    width: width > 1100 ? 1000 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: searchTimetable,
                          decoration: InputDecoration(
                            hintText: "Search by day, class, teacher, subject, room",
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: filteredTimetable.isEmpty
                              ? const Center(child: Text("No matching timetable"))
                              : ListView.builder(
                                  itemCount: filteredTimetable.length,
                                  itemBuilder: (context, index) {
                                    final item = filteredTimetable[index];

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.06),
                                            blurRadius: 16,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: dayColor(item["day"] ?? "").withOpacity(0.15),
                                          child: Icon(
                                            Icons.calendar_month,
                                            color: dayColor(item["day"] ?? ""),
                                          ),
                                        ),
                                        title: Text(
                                          "${item["day"] ?? ""} • ${item["subject_name"] ?? "N/A"}",
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text(
                                          "Class: ${item["class"] ?? ""} | Semester: ${item["semester"] ?? ""}\n"
                                          "Teacher: ${item["teacher_name"] ?? "N/A"} | Room: ${item["room_no"] ?? ""}\n"
                                          "Time: ${item["start_time"] ?? ""} - ${item["end_time"] ?? ""}",
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit, color: Colors.blue),
                                              onPressed: () => openEditScreen(item),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete, color: Colors.red),
                                              onPressed: () => confirmDelete(
                                                item["timetable_id"].toString(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}