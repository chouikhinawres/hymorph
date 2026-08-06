// services/dream_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';                          // ← pour jsonEncode/jsonDecode
import 'package:http/http.dart' as http;        // ← pour http.post

class DreamService {
  Future<String> interpretDream(String text, List history) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Non authentifié');
    
    final token = await user.getIdToken();
    
    final response = await http.post(
      Uri.parse('http://localhost:8000'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'text': text, 'history': history}),
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['result'];
    }
    throw Exception('Erreur API: ${response.statusCode}');
  }
}