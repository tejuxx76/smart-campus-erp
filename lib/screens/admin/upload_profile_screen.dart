import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';

class UploadProfileScreen extends StatefulWidget {
  final Map user;

  const UploadProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<UploadProfileScreen> createState() => _UploadProfileScreenState();
}

class _UploadProfileScreenState extends State<UploadProfileScreen> {
  XFile? selectedImage;
  Uint8List? selectedBytes;

  bool isUploading = false;

  final picker = ImagePicker();

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      final bytes = await picked.readAsBytes();

      setState(() {
        selectedImage = picked;
        selectedBytes = bytes;
      });
    }
  }

  Future<void> uploadImage() async {
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please choose image first")),
      );
      return;
    }

    setState(() => isUploading = true);

    try {
      final response = await AdminService.uploadProfileImage(
        userId: widget.user["user_id"].toString(),
        imageFile: selectedImage!,
      );

      setState(() => isUploading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"].toString())),
      );

      if (response["status"] == "success") {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => isUploading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload error: $e")),
      );
    }
  }

  String getInitials(String name) {
    final parts = name.trim().split(" ");

    if (parts.length >= 2) {
      return parts[0][0].toUpperCase() + parts[1][0].toUpperCase();
    }

    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Upload Profile")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 450,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              children: [
                selectedBytes != null
                    ? CircleAvatar(
                        radius: 70,
                        backgroundImage: MemoryImage(selectedBytes!),
                      )
                    : CircleAvatar(
                        radius: 70,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          getInitials(user["full_name"]),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                const SizedBox(height: 24),
                Text(
                  user["full_name"],
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user["role"],
                  style: const TextStyle(color: AppColors.textGrey),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: pickImage,
                    icon: const Icon(Icons.image),
                    label: const Text("Choose Image"),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: isUploading ? null : uploadImage,
                    icon: isUploading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.upload),
                    label: Text(
                      isUploading ? "Uploading..." : "Upload Profile",
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}