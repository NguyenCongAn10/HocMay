import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hocmay/view/widget/box.dart';

class ImagePickerWidget extends StatelessWidget {
  final Function(String, List<DetectionBox>) onImageSelected;
  const ImagePickerWidget({super.key, required this.onImageSelected});

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null && File(pickedFile.path).existsSync()) {
      onImageSelected(pickedFile.path, []);
    } else {
      print('File not found: ${pickedFile?.path}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.upload),
      label: const Text('Upload Image'),
      onPressed: () => _pickImage(context),
    );
  }
}
