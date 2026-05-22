import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_subject_screen.dart';
import 'edit_subject_screen.dart';

class SubjectListScreen extends StatefulWidget {
  const SubjectListScreen({super.key});

  @override
  State<SubjectListScreen> createState() => _SubjectListScreenState();
}

class _SubjectListScreenState extends State<SubjectListScreen> {
  List subjects = [];
  List filteredSubjects = [];

  final searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  Future<void> loadSubjects() async {
    setState(() => isLoading = true);

    final response = await AdminService.getSubjects();

    if (response["status"] == "success") {
      setState(() {
        subjects = response["subjects"];
        filteredSubjects = subjects;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchSubjects(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredSubjects = subjects.where((subject) {
        final name = subject["subject_name"].toString().toLowerCase();
        final code = subject["subject_code"].toString().toLowerCase();
        final className = subject["class"].toString().toLowerCase();
        final semester = subject["semester"].toString().toLowerCase();
        final teacher = subject["teacher_name"].toString().toLowerCase();

        return name.contains(query) ||
            code.contains(query) ||
            className.contains(query) ||
            semester.contains(query) ||
            teacher.contains(query);
      }).toList();
    });
  }

  Future<void> deleteSubject(String subjectId) async {
    final response = await AdminService.deleteSubject(subjectId: subjectId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadSubjects();
    }
  }

  void confirmDelete(String subjectId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Subject"),
          content: const Text("Are you sure you want to delete this subject?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteSubject(subjectId);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<void> openAddScreen() async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddSubjectScreen(),
      ),
    );

    if (added == true) {
      loadSubjects();
    }
  }

  Future<void> openEditScreen(Map subject) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditSubjectScreen(subject: subject),
      ),
    );

    if (updated == true) {
      loadSubjects();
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
        title: const Text("Subjects"),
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
          : subjects.isEmpty
              ? const Center(child: Text("No subjects found"))
              : Center(
                  child: Container(
                    width: width > 1000 ? 900 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: searchSubjects,
                          decoration: InputDecoration(
                            hintText:
                                "Search by subject, code, class, semester, teacher",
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
                          child: filteredSubjects.isEmpty
                              ? const Center(
                                  child: Text("No matching subjects"),
                                )
                              : ListView.builder(
                                  itemCount: filteredSubjects.length,
                                  itemBuilder: (context, index) {
                                    final subject = filteredSubjects[index];

                                    return Card(
                                      margin:
                                          const EdgeInsets.only(bottom: 14),
                                      child: ListTile(
                                        leading: const CircleAvatar(
                                          child: Icon(Icons.menu_book),
                                        ),
                                        title: Text(
                                          subject["subject_name"] ?? "",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "Code: ${subject["subject_code"] ?? "N/A"} | Class: ${subject["class"] ?? "N/A"}\n"
                                          "Semester: ${subject["semester"] ?? "N/A"} | Credits: ${subject["credits"] ?? "N/A"}\n"
                                          "Teacher: ${subject["teacher_name"] ?? "Not Assigned"}",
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
                                                  openEditScreen(subject),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              onPressed: () => confirmDelete(
                                                subject["subject_id"]
                                                    .toString(),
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