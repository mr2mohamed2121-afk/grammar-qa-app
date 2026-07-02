import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_remote_config/firebase_remote_config.dart';

class AiTutorService {
  static final AiTutorService _instance = AiTutorService._internal();
  factory AiTutorService() => _instance;
  AiTutorService._internal();

  String? _cachedApiKey;

  Future<String> _getApiKey() async {
    if (_cachedApiKey != null) return _cachedApiKey!;

    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.fetchAndActivate();
      _cachedApiKey = remoteConfig.getString('gemini_api_key');

      if (_cachedApiKey == null || _cachedApiKey!.isEmpty) {
        throw Exception('API key not configured in Remote Config');
      }

      return _cachedApiKey!;
    } catch (e) {
      throw Exception('Failed to get API key: $e');
    }
  }

  Future<String> explainConcept(String concept) async {
    final apiKey = await _getApiKey();

    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey'
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': 'Explain the concept of "' + concept + '" in Arabic grammar in detail and simple way for a student. Use clear examples. Write in formal Arabic.'
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 800,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('Connection failed: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> generateQuestion(String topic) async {
    final apiKey = await _getApiKey();

    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey'
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': 'Create a multiple choice question about "' + topic + '" in Arabic grammar. Make the question clear and options logical. Respond in JSON format only: {"question": "...", "answers": ["...", "...", "..."], "correct": 0, "explanation": "..."}'
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.8,
          'maxOutputTokens': 500,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]['text'];
      final jsonStr = text.replaceAll('```json', '').replaceAll('```', '').trim();
      return jsonDecode(jsonStr);
    } else {
      throw Exception('Failed to generate question: ${response.statusCode}');
    }
  }

  Future<String> chat(String message, List<Map<String, String>> history) async {
    final apiKey = await _getApiKey();

    final contents = history.map((h) => {
      'role': h['role'],
      'parts': [{'text': h['content']}]
    }).toList();

    contents.add({
      'role': 'user',
      'parts': [{'text': message}]
    });

    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey'
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': contents,
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 500,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('Failed to respond: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> getDailyChallenge() async {
    final apiKey = await _getApiKey();

    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey'
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': 'Create a daily challenge in Arabic grammar. Respond in JSON: {"title": "...", "description": "...", "question": "...", "answers": ["...", "...", "..."], "correct": 0, "points": 50}'
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.9,
          'maxOutputTokens': 500,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]['text'];
      final jsonStr = text.replaceAll('```json', '').replaceAll('```', '').trim();
      return jsonDecode(jsonStr);
    } else {
      throw Exception('Failed to get challenge: ${response.statusCode}');
    }
  }
}