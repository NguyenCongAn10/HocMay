import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:hocmay/view/widget/box.dart';

class CameraWidget extends StatefulWidget {
  final Function(String, List<DetectionBox>) onImageCaptured;
  final bool showCaptureButton;
  const CameraWidget({
    super.key,
    required this.onImageCaptured,
    this.showCaptureButton = true,
  });

  @override
  State<CameraWidget> createState() => _CameraWidgetState();
}

class _CameraWidgetState extends State<CameraWidget> {
  CameraController? _controller;
  bool _isCameraReady = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    _controller = CameraController(cameras[0], ResolutionPreset.medium);
    await _controller!.initialize();
    setState(() {
      _isCameraReady = true;
    });
  }

  Future<void> _captureImage() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    final image = await _controller!.takePicture();
    widget.onImageCaptured(image.path, []);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraReady) return const CircularProgressIndicator();
    return Column(
      children: [
        SizedBox(width: 320, height: 320, child: CameraPreview(_controller!)),
        ElevatedButton.icon(
          icon: const Icon(Icons.camera),
          label: Text(
            widget.showCaptureButton ? 'Capture' : 'Capture & Run Model',
          ),
          onPressed: _captureImage,
        ),
      ],
    );
  }
}
