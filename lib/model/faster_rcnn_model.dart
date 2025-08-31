import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hocmay/view/widget/box.dart';

class FasterRCNNModel {
  static Future<List<DetectionBox>> runOnImage(File imageFile) async {
    final uri = Uri.parse('http://192.168.1.39:5002/predict');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    final Map<String, dynamic> data = json.decode(responseBody);
    final List boxes = data['boxes'];
    final List labels = data['labels'];
    final List scores = data['scores'];

    // Debug: In ra dữ liệu trả về từ API
    print('API response: $data');
    for (int i = 0; i < boxes.length; i++) {
      print('Box: ${boxes[i]}, LabelId: ${labels[i]}, Score: ${scores[i]}');
    }

    List<DetectionBox> result = [];
    for (int i = 0; i < boxes.length; i++) {
      final box = boxes[i];
      final int labelId = labels[i];
      final double score = (scores[i] as num).toDouble();
      if (score < 0.1) continue;

      // Chuyển từ [x1, y1, x2, y2] sang [x, y, w, h]
      double x1 = (box[0] as num).toDouble();
      double y1 = (box[1] as num).toDouble();
      double x2 = (box[2] as num).toDouble();
      double y2 = (box[3] as num).toDouble();
      double w = x2 - x1;
      double h = y2 - y1;
      double x = x1 + w / 2;
      double y = y1 + h / 2;

      String label = labelId == 0
          ? "Fire"
          : (labelId == 1 ? "Fire-Smoke" : (labelId == 2 ? "Smoke" : ""));
      if (label.isNotEmpty) {
        result.add(DetectionBox(x / 640, y / 640, w / 640, h / 640, label));
      }
    }
    // Nếu không có box nào là Fire hoặc Smoke, trả về rỗng để UI hiển thị thông báo
    return result;
  }
}
