import 'package:flutter/material.dart';
import 'package:hocmay/view/widget/box.dart';

class BoundingBoxPainter extends StatelessWidget {
  final List<DetectionBox> boxes;
  final double imageWidth;
  final double imageHeight;

  const BoundingBoxPainter({
    super.key,
    required this.boxes,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (var box in boxes)
          Positioned(
            left: (box.x - box.w / 2) * imageWidth,
            top: (box.y - box.h / 2) * imageHeight,
            width: box.w * imageWidth,
            height: box.h * imageHeight,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: box.label == "Fire"
                      ? Colors.redAccent
                      : Colors.blueAccent,
                  width: 2, // Tăng độ dày cho dễ nhìn
                ),
              ),
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  color: box.label == "Fire"
                      ? Colors.red.withOpacity(0.7)
                      : Colors.blue.withOpacity(0.7),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  child: Text(
                    box.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
