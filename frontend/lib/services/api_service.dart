import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_ai_trainer/services/constants.dart';

class ApiService {
  static const String baseUrl = backendIp;
  static const String analyzeEndpoint = '/analyze/';

  static Future<Map<String, dynamic>> sendFrameToBackend({
    required Uint8List bytes,
    required String exerciseType,
  }) async {
    try {
      final uri = Uri.parse(baseUrl + analyzeEndpoint);

      final request =
          http.MultipartRequest('POST', uri)
            ..fields['exercise_type'] = exerciseType
            ..files.add(
              http.MultipartFile.fromBytes(
                'file',
                bytes,
                filename: 'frame.jpg',
                contentType: MediaType('image', 'jpeg'),
              ),
            );

      final response = await request.send();

      if (response.statusCode == 200) {
        final respStr = await response.stream.bytesToString();
        return json.decode(respStr);
      } else {
        return {'feedback': 'Error: ${response.statusCode}', 'count': 0};
      }
    } catch (e) {
      return {'feedback': 'Error sending frame: $e', 'count': 0};
    }
  }
}
