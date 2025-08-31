import 'package:flutter/material.dart';
import 'package:hocmay/model/faster_rcnn_model.dart';
import 'package:hocmay/view/widget/cameraWidget.dart';
import 'package:hocmay/view/widget/imagePicker.dart';
import 'package:hocmay/view/widget/boundingBox.dart';
import 'package:hocmay/view/widget/box.dart';
import 'dart:io';

enum ModelType { yolov8, fasterrcnn }

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? imagePath;
  List<DetectionBox> detectionBoxes = [];
  bool showCamera = false;
  ModelType selectedModel = ModelType.yolov8;

  void onImageSelected(String path, List<DetectionBox> boxes) {
    setState(() {
      imagePath = path;
      detectionBoxes = boxes;
      showCamera = false;
    });
  }

  void onShowCamera() {
    setState(() {
      showCamera = true;
      imagePath = null;
      detectionBoxes = [];
    });
  }

  Future<List<DetectionBox>> runModel(File imageFile) async {
    if (selectedModel == ModelType.yolov8) {
      return await YoloModel.runOnImage(imageFile);
    } else {
      return await FasterRCNNModel.runOnImage(imageFile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App Demo'),
        actions: [
          Container(
            width: 140,
            margin: const EdgeInsets.only(right: 8),
            child: DropdownButton<ModelType>(
              value: selectedModel,
              isExpanded: true,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(
                  value: ModelType.yolov8,
                  child: Text('YOLOv8'),
                ),
                DropdownMenuItem(
                  value: ModelType.fasterrcnn,
                  child: Text('Faster R-CNN'),
                ),
              ],
              onChanged: (model) {
                if (model != null) {
                  setState(() {
                    selectedModel = model;
                  });
                }
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (imagePath != null && File(imagePath!).existsSync()) ...[
                    SizedBox(
                      width: 320,
                      height: 320,
                      child: Stack(
                        children: [
                          Image.file(
                            File(imagePath!),
                            width: 320,
                            height: 320,
                            fit: BoxFit.cover,
                          ),
                          BoundingBoxPainter(
                            boxes: detectionBoxes,
                            imageWidth: 320,
                            imageHeight: 320,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (detectionBoxes.isEmpty)
                      const Text(
                        "Không nhận dạng được đối tượng nào!",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],
                  ImagePickerWidget(
                    onImageSelected: (path, _) async {
                      final boxes = await runModel(File(path));
                      onImageSelected(path, boxes);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (!showCamera)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Capture & Run Model'),
                      onPressed: onShowCamera,
                    ),
                  if (showCamera)
                    CameraWidget(
                      onImageCaptured: (path, _) async {
                        final boxes = await runModel(File(path));
                        onImageSelected(path, boxes);
                      },
                      showCaptureButton: true,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
