import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';
import 'edit_student_screen.dart';
import 'student_detail_screen.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  List students = [];
  List filteredStudents = [];

  final TextEditingController searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final response = await AdminService.getStudents();

    if (response["status"] == "success") {
      setState(() {
        students = response["students"];
        filteredStudents = students;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchStudents(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredStudents = students.where((student) {
        final name = student["full_name"].toString().toLowerCase();
        final roll = student["roll_no"].toString().toLowerCase();
        final studentClass = student["class"].toString().toLowerCase();

        return name.contains(query) ||
            roll.contains(query) ||
            studentClass.contains(query);
      }).toList();
    });
  }

  Future<void> deleteStudent(String studentId) async {
    final response = await AdminService.deleteStudent(studentId: studentId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadStudents();
    }
  }

  void confirmDelete(String studentId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Student"),
          content: const Text("Are you sure you want to delete this student?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteStudent(studentId);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<void> openEditScreen(Map student) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditStudentScreen(student: student),
      ),
    );

    if (updated == true) {
      loadStudents();
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Students")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : students.isEmpty
              ? const Center(child: Text("No students found"))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: searchController,
                        onChanged: searchStudents,
                        decoration: InputDecoration(
                          hintText: "Search by name, roll no, class",
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: filteredStudents.isEmpty
                          ? const Center(child: Text("No matching students"))
                          : ListView.builder(
                              padding: const EdgeInsets.all(20),
                              itemCount: filteredStudents.length,
                              itemBuilder: (context, index) {
                                final student = filteredStudents[index];

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  child: ListTile(
                                    onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => StudentDetailScreen(
        studentId: student["student_id"].toString(),
      ),
    ),
  );
},
                                    leading: const CircleAvatar(
                                      child: Icon(Icons.person),
                                    ),
                                    title: Text(student["full_name"]),
                                    subtitle: Text(
                                      "Class: ${student["class"]} | Roll: ${student["roll_no"]}",
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () =>
                                              openEditScreen(student),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () => confirmDelete(
                                            student["student_id"].toString(),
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
    );
  }
}