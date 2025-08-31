import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class YoloModel {
  static Interpreter? _interpreter;

  static Future<void> loadModel() async {
    try {
      _interpreter ??= await Interpreter.fromAsset(
        'assets/best_float32.tflite',
      );
    } catch (e) {
      print('Error loading model: $e');
      rethrow;
    }
  }

  static Future<String> runOnImage(File imageFile) async {
    await loadModel();
    final bytes = await imageFile.readAsBytes();
    img.Image? oriImage = img.decodeImage(bytes);
    img.Image resized = img.copyResize(oriImage!, width: 640, height: 640);

    var input = List.generate(
      1,
      (_) => List.generate(
        640,
        (y) => List.generate(
          640,
          (x) => List.generate(3, (c) {
            var pixel = resized.getPixel(x, y);
            if (c == 0) return pixel.r / 255.0;
            if (c == 1) return pixel.g / 255.0;
            return pixel.b / 255.0;
          }),
        ),
      ),
    );
    var output = List.generate(
      1,
      (_) => List.generate(6, (_) => List.filled(8400, 0.0)),
    );
    _interpreter!.run(input, output);

    List<String> results = [];
    for (int i = 0; i < 8400; i++) {
      double conf = output[0][4][i];
      int classId = output[0][5][i].round();
      if (conf > 0.1) {
        double x = output[0][0][i];
        double y = output[0][1][i];
        double w = output[0][2][i];
        double h = output[0][3][i];
        String label = classId == 0 ? "Fire" : "Smoke";
        results.add(
          "$label detected (conf: ${conf.toStringAsFixed(2)}) "
          "box: [x: ${x.toStringAsFixed(1)}, y: ${y.toStringAsFixed(1)}, w: ${w.toStringAsFixed(1)}, h: ${h.toStringAsFixed(1)}]",
        );
      }
    }

    if (results.isEmpty) {
      return "No fire or smoke detected!";
    } else {
      return results.join('\n');
    }
  }
}
