import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  static const String baseUrl = 'http://10.0.2.2:8000';

  // STEP 1: start request
  static Future<String> sendDream(String text, List messages) async {

    final res = await http.post(
      Uri.parse("$baseUrl/interpret"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "text": text,
        "history": messages
      }),
    );

    final data = jsonDecode(res.body);
    String requestId = data["request_id"];

    // STEP 2: poll result
    return await _waitResult(requestId);
  }

  static Future<String> _waitResult(String id) async {

    for (int i = 0; i < 30; i++) {

      await Future.delayed(Duration(seconds: 2));

      final res = await http.get(
        Uri.parse("$baseUrl/result/$id"),
      );

      final data = jsonDecode(res.body);

      if (data["status"] == "done") {
        return data["result"];
      }
    }

    return "Unable to reach the cosmos 🌌 (processing took too long)";
  }
}