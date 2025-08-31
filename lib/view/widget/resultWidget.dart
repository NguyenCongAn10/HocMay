import 'dart:io';
import 'package:flutter/material.dart';

class ResultWidget extends StatelessWidget {
  final String? imagePath;
  final String result;
  const ResultWidget({super.key, this.imagePath, required this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (imagePath != null)
          Image.file(
            File(imagePath!),
            width: 320,
            height: 320,
            fit: BoxFit.cover,
          ),
        if (result.isNotEmpty) Text(result),
      ],
    );
  }
}
