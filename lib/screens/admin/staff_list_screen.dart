import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_staff_screen.dart';
import 'edit_staff_screen.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  List staff = [];
  List filteredStaff = [];

  final TextEditingController searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStaff();
  }

  Future<void> loadStaff() async {
    setState(() => isLoading = true);

    final response = await AdminService.getStaff();

    if (response["status"] == "success") {
      setState(() {
        staff = response["staff"];
        filteredStaff = staff;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchStaff(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredStaff = staff.where((item) {
        final name = item["full_name"].toString().toLowerCase();
        final department = item["department"].toString().toLowerCase();
        final employeeId = item["employee_id"].toString().toLowerCase();
        final designation = item["designation"].toString().toLowerCase();

        return name.contains(query) ||
            department.contains(query) ||
            employeeId.contains(query) ||
            designation.contains(query);
      }).toList();
    });
  }

  Future<void> deleteStaff(String staffId) async {
    final response = await AdminService.deleteStaff(staffId: staffId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadStaff();
    }
  }

  void confirmDelete(String staffId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Staff"),
          content: const Text(
            "Are you sure you want to delete this staff member?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteStaff(staffId);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<void> openEditScreen(Map item) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditStaffScreen(staff: item),
      ),
    );

    if (updated == true) {
      loadStaff();
    }
  }

  Future<void> openAddScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddStaffScreen(),
      ),
    );

    loadStaff();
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
        title: const Text("Staff"),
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
          : staff.isEmpty
              ? const Center(child: Text("No staff found"))
              : Center(
                  child: Container(
                    width: width > 1000 ? 900 : double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: searchStaff,
                          decoration: InputDecoration(
                            hintText:
                                "Search by name, department, employee ID, designation",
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
                          child: filteredStaff.isEmpty
                              ? const Center(child: Text("No matching staff"))
                              : ListView.builder(
                                  itemCount: filteredStaff.length,
                                  itemBuilder: (context, index) {
                                    final item = filteredStaff[index];

                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 14),
                                      child: ListTile(
                                        leading: const CircleAvatar(
                                          child: Icon(Icons.badge),
                                        ),
                                        title: Text(item["full_name"] ?? ""),
                                        subtitle: Text(
                                          "${item["designation"] ?? "N/A"} • ${item["department"] ?? "N/A"}\n"
                                          "Employee ID: ${item["employee_id"] ?? "N/A"}",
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
                                                  openEditScreen(item),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              onPressed: () => confirmDelete(
                                                item["staff_id"].toString(),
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