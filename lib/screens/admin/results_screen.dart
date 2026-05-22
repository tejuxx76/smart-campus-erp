import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_result_screen.dart';
import 'edit_result_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  List results = [];
  List filteredResults = [];

  final searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {
    final response = await AdminService.getResults();

    if (response["status"] == "success") {
      setState(() {
        results = response["results"];
        filteredResults = results;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchResults(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredResults = results.where((item) {
        final name = item["student_name"].toString().toLowerCase();
        final subject = item["subject_name"].toString().toLowerCase();
        final exam = item["exam_name"].toString().toLowerCase();
        final grade = item["grade"].toString().toLowerCase();

        return name.contains(query) ||
            subject.contains(query) ||
            exam.contains(query) ||
            grade.contains(query);
      }).toList();
    });
  }

  Future<void> deleteResult(String resultId) async {
    final response = await AdminService.deleteResult(resultId: resultId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadResults();
    }
  }

  void confirmDelete(String resultId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Result"),
        content: const Text("Are you sure you want to delete this result?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              deleteResult(resultId);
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
      MaterialPageRoute(builder: (context) => const AddResultScreen()),
    );

    if (added == true) loadResults();
  }

  Future<void> openEditScreen(Map result) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditResultScreen(result: result)),
    );

    if (updated == true) loadResults();
  }

  Color gradeColor(String grade) {
    if (grade == "A+" || grade == "A") return Colors.green;
    if (grade == "B") return Colors.blue;
    if (grade == "C") return Colors.orange;
    return Colors.red;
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
        title: const Text("Results"),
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
          : results.isEmpty
              ? const Center(child: Text("No result records found"))
              : Center(
                  child: Container(
                    width: width > 1100 ? 1000 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: searchResults,
                          decoration: InputDecoration(
                            hintText: "Search by student, subject, exam, grade",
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
                          child: filteredResults.isEmpty
                              ? const Center(child: Text("No matching results"))
                              : ListView.builder(
                                  itemCount: filteredResults.length,
                                  itemBuilder: (context, index) {
                                    final item = filteredResults[index];

                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 14),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: gradeColor(item["grade"] ?? "").withOpacity(0.15),
                                          child: Text(
                                            item["grade"] ?? "-",
                                            style: TextStyle(
                                              color: gradeColor(item["grade"] ?? ""),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          item["student_name"] ?? "",
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text(
                                          "Class: ${item["class"] ?? ""} | Roll: ${item["roll_no"] ?? ""}\n"
                                          "Subject: ${item["subject_name"] ?? ""} | Exam: ${item["exam_name"] ?? ""}\n"
                                          "Marks: ${item["marks_obtained"] ?? ""}/${item["total_marks"] ?? ""} | Date: ${item["result_date"] ?? ""}",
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
                                                item["result_id"].toString(),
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