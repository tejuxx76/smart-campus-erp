import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_teacher_screen.dart';
import 'edit_teacher_screen.dart';
import 'teacher_detail_screen.dart';

class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  List teachers = [];
  List filteredTeachers = [];

  final TextEditingController searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTeachers();
  }

  Future<void> loadTeachers() async {
    setState(() {
      isLoading = true;
    });

    final response = await AdminService.getTeachers();

    if (response["status"] == "success") {
      setState(() {
        teachers = response["teachers"];
        filteredTeachers = teachers;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void searchTeachers(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredTeachers = teachers.where((teacher) {
        final name = teacher["full_name"].toString().toLowerCase();
        final department = teacher["department"].toString().toLowerCase();
        final employeeId = teacher["employee_id"].toString().toLowerCase();

        return name.contains(query) ||
            department.contains(query) ||
            employeeId.contains(query);
      }).toList();
    });
  }

  Future<void> deleteTeacher(String teacherId) async {
    final response = await AdminService.deleteTeacher(
      teacherId: teacherId,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response["message"].toString()),
      ),
    );

    if (response["status"] == "success") {
      loadTeachers();
    }
  }

  void confirmDelete(String teacherId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Teacher"),
          content: const Text(
            "Are you sure you want to delete this teacher?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteTeacher(teacherId);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<void> openEditScreen(Map teacher) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTeacherScreen(
          teacher: teacher,
        ),
      ),
    );

    if (updated == true) {
      loadTeachers();
    }
  }

  Future<void> openAddScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTeacherScreen(),
      ),
    );

    loadTeachers();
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
        title: const Text("Teachers"),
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
          : teachers.isEmpty
              ? const Center(
                  child: Text(
                    "No teachers found",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : Center(
                  child: Container(
                    width: width > 1000 ? 900 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: searchTeachers,
                          decoration: InputDecoration(
                            hintText:
                                "Search by name, department, employee ID",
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
                          child: filteredTeachers.isEmpty
                              ? const Center(
                                  child: Text("No matching teachers"),
                                )
                              : ListView.builder(
                                  itemCount: filteredTeachers.length,
                                  itemBuilder: (context, index) {
                                    final teacher = filteredTeachers[index];

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.06),
                                            blurRadius: 16,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: ListTile(
                                        onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeacherDetailScreen(
          teacherId: teacher["teacher_id"].toString(),
        ),
      ),
    );
  },
                                        leading: const CircleAvatar(
                                          backgroundColor: Color(0xFFE0F2FE),
                                          child: Icon(
                                            Icons.school,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        title: Text(
                                          teacher["full_name"] ?? "",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "Department: ${teacher["department"] ?? "N/A"}\n"
                                          "Employee ID: ${teacher["employee_id"] ?? "N/A"}",
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                              ),
                                              onPressed: () {
                                                openEditScreen(teacher);
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              onPressed: () {
                                                confirmDelete(
                                                  teacher["teacher_id"]
                                                      .toString(),
                                                );
                                              },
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