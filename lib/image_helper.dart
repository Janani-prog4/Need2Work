// lib/image_helper.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// Function to show a dialog to choose between camera and gallery
Future<File?> pickImage(BuildContext context) async {
  File? imageFile;
  final ImagePicker picker = ImagePicker();

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Choose Profile Photo"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Select from Gallery"),
              onTap: () async {
                final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  imageFile = File(pickedFile.path);
                }
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Take a Photo"),
              onTap: () async {
                final pickedFile = await picker.pickImage(source: ImageSource.camera);
                if (pickedFile != null) {
                  imageFile = File(pickedFile.path);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      );
    },
  );
  return imageFile;
}
