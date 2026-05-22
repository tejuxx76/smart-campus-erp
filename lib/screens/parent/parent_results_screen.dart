import 'package:flutter/material.dart';

import '../../services/parent_service.dart';
import '../../theme/app_colors.dart';

class ParentResultsScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const ParentResultsScreen({
    super.key,
    required this.user,
  });

  @override
  State<ParentResultsScreen> createState() =>
      _ParentResultsScreenState();
}

class _ParentResultsScreenState
    extends State<ParentResultsScreen> {

  List results = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {

    final response =
        await ParentService.getChildResults(
      userId: widget.user["user_id"].toString(),
    );

    if (response["status"] == "success") {

      setState(() {
        results = response["results"];
        isLoading = false;
      });

    } else {

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text("Child Results"),
      ),

      body: isLoading

          ? const Center(
              child: CircularProgressIndicator(),
            )

          : results.isEmpty

              ? const Center(
                  child: Text("No results found"),
                )

              : ListView.builder(

                  padding: const EdgeInsets.all(20),

                  itemCount: results.length,

                  itemBuilder: (context, index) {

                    final item = results[index];

                    return Card(

                      margin: const EdgeInsets.only(bottom: 14),

                      child: ListTile(

                        leading: const CircleAvatar(
                          child: Icon(Icons.bar_chart),
                        ),

                        title: Text(
                          item["subject_name"] ?? "",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          "Exam: ${item["exam_name"]}\n"
                          "Marks: ${item["marks_obtained"]}/${item["total_marks"]}\n"
                          "Grade: ${item["grade"]}",
                        ),

                        trailing: Text(
                          item["result_date"] ?? "",
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}