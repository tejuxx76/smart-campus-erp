import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

import 'add_parent_screen.dart';
import 'edit_parent_screen.dart';

class ParentListScreen extends StatefulWidget {
  const ParentListScreen({super.key});

  @override
  State<ParentListScreen> createState() => _ParentListScreenState();
}

class _ParentListScreenState extends State<ParentListScreen> {
  List parents = [];
  List filteredParents = [];

  final TextEditingController searchController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadParents();
  }

  Future<void> loadParents() async {
    setState(() => isLoading = true);

    final response = await AdminService.getParents();

    if (response["status"] == "success") {
      setState(() {
        parents = response["parents"];
        filteredParents = parents;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void searchParents(String value) {
    final query = value.toLowerCase();

    setState(() {
      filteredParents = parents.where((item) {
        final parentUser = item["full_name"].toString().toLowerCase();
        final fatherName = item["father_name"].toString().toLowerCase();
        final motherName = item["mother_name"].toString().toLowerCase();
        final relation =
            item["relation_with_student"].toString().toLowerCase();
        final phone = item["father_phone"].toString().toLowerCase();
        final email = item["email"].toString().toLowerCase();

        return parentUser.contains(query) ||
            fatherName.contains(query) ||
            motherName.contains(query) ||
            relation.contains(query) ||
            phone.contains(query) ||
            email.contains(query);
      }).toList();
    });
  }

  Future<void> deleteParent(String parentId) async {
    final response = await AdminService.deleteParent(parentId: parentId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"].toString())),
    );

    if (response["status"] == "success") {
      loadParents();
    }
  }

  void confirmDelete(String parentId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Parent"),
          content: const Text("Are you sure you want to delete this parent?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteParent(parentId);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<void> openEditScreen(Map parent) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditParentScreen(parent: parent),
      ),
    );

    if (updated == true) {
      loadParents();
    }
  }

  Future<void> openAddScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddParentScreen(),
      ),
    );

    loadParents();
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
      appBar: AppBar(
        title: const Text("Parents"),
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
          : parents.isEmpty
              ? const Center(child: Text("No parents found"))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: searchController,
                        onChanged: searchParents,
                        decoration: InputDecoration(
                          hintText:
                              "Search by parent name, phone, email, relation",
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
                      child: filteredParents.isEmpty
                          ? const Center(child: Text("No matching parents"))
                          : ListView.builder(
                              padding: const EdgeInsets.all(20),
                              itemCount: filteredParents.length,
                              itemBuilder: (context, index) {
                                final item = filteredParents[index];

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      child: Icon(Icons.family_restroom),
                                    ),
                                    title: Text(item["father_name"] ?? ""),
                                    subtitle: Text(
                                      "Parent User: ${item["full_name"] ?? ""}\n"
                                      "Relation: ${item["relation_with_student"] ?? ""}\n"
                                      "Father Phone: ${item["father_phone"] ?? ""}",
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
                                            item["parent_id"].toString(),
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