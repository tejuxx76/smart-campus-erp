import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_notice_screen.dart';

class NoticeScreen extends StatefulWidget {
  const NoticeScreen({super.key});

  @override
  State<NoticeScreen> createState() => _NoticeScreenState();
}

class _NoticeScreenState extends State<NoticeScreen> {

  List notices = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotices();
  }

  Future<void> loadNotices() async {

    setState(() {
      isLoading = true;
    });

    final response = await AdminService.getNotices();

    if (response["status"] == "success") {

      setState(() {
        notices = response["notices"];
        isLoading = false;
      });

    } else {

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteNotice(String noticeId) async {

    final response = await AdminService.deleteNotice(
      noticeId: noticeId,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response["message"].toString()),
      ),
    );

    if (response["status"] == "success") {
      loadNotices();
    }
  }

  void confirmDelete(String noticeId) {

    showDialog(
      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text("Delete Notice"),

          content: const Text(
            "Are you sure you want to delete this notice?",
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(

              onPressed: () {

                Navigator.pop(context);

                deleteNotice(noticeId);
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
        builder: (context) => const AddNoticeScreen(),
      ),
    );

    if (added == true) {
      loadNotices();
    }
  }

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.of(context).size.width;

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(

        title: const Text("Notices"),

        backgroundColor: AppColors.background,

        actions: [

          IconButton(
            icon: const Icon(Icons.add),
            onPressed: openAddScreen,
          ),
        ],
      ),

      body: isLoading

          ? const Center(
              child: CircularProgressIndicator(),
            )

          : notices.isEmpty

              ? const Center(
                  child: Text("No notices found"),
                )

              : Center(
                  child: Container(

                    width: width > 1000
                        ? 900
                        : double.infinity,

                    padding: const EdgeInsets.all(20),

                    child: ListView.builder(

                      itemCount: notices.length,

                      itemBuilder: (context, index) {

                        final notice = notices[index];

                        return Container(

                          margin: const EdgeInsets.only(bottom: 16),

                          padding: const EdgeInsets.all(20),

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

                          child: Column(

                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [

                              Row(

                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,

                                children: [

                                  Expanded(
                                    child: Text(

                                      notice["title"] ?? "",

                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                  IconButton(

                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),

                                    onPressed: () {

                                      confirmDelete(
                                        notice["notice_id"].toString(),
                                      );
                                    },
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              Text(
                                notice["description"] ?? "",
                                style: const TextStyle(fontSize: 15),
                              ),

                              const SizedBox(height: 16),

                              Row(
                                children: [

                                  const Icon(
                                    Icons.calendar_month,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),

                                  const SizedBox(width: 8),

                                  Text(
                                    notice["notice_date"] ?? "",
                                    style: const TextStyle(
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
    );
  }
}