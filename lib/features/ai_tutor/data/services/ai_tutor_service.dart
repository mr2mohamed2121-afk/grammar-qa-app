import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AiTutorService {
  static final AiTutorService _instance = AiTutorService._internal();
  factory AiTutorService() => _instance;
  AiTutorService._internal();

  String? _cachedApiKey;
  final _functions = FirebaseFunctions.instance;

  // Try Cloud Functions first, fallback to direct API if unavailable
  bool _useCloudFunctions = true;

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

  /// Main chat method - uses Cloud Functions proxy (secure)
  Future<String> chat(String message, List<Map<String, dynamic>> history) async {
    if (_useCloudFunctions) {
      try {
        return await _chatViaCloudFunction(message, history);
      } catch (e) {
        // Fallback to direct API if Cloud Functions fail
        _useCloudFunctions = false;
        return await _chatViaDirectApi(message, history);
      }
    } else {
      return await _chatViaDirectApi(message, history);
    }
  }

  /// Secure method: Cloud Functions Proxy
  Future<String> _chatViaCloudFunction(String message, List<Map<String, dynamic>> history) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('الرجاء تسجيل الدخول أولاً');
    }

    final callable = _functions.httpsCallable('askGemini');

    final result = await callable.call({
      'message': message,
      'conversationHistory': history,
    });

    final data = result.data as Map<String, dynamic>;

    if (data['success'] == true) {
      return data['response'] as String;
    } else {
      throw Exception(data['error'] ?? 'حدث خطأ غير معروف');
    }
  }

  /// Fallback method: Direct API (less secure, only if Cloud Functions unavailable)
  Future<String> _chatViaDirectApi(String message, List<Map<String, dynamic>> history) async {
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
          'maxOutputTokens': 800,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('فشل الاتصال: ${response.statusCode}');
    }
  }

  /// Explain concept using best available method
  Future<String> explainConcept(String concept) async {
    final message = 'اشرح مفهوم "$concept" في النحو العربي بطريقة مفصلة ومبسطة للطالب. استخدم أمثلة واضحة. اكتب بالعربية الفصحى.';
    return await chat(message, []);
  }

  /// Generate question using best available method
  Future<Map<String, dynamic>> generateQuestion(String topic) async {
    final message = 'أنشئ سؤال اختيار من متعدد عن "$topic" في النحو العربي. اجعل السؤال واضحاً والخيارات منطقية. رد بصيغة JSON فقط: {"question": "...", "answers": ["...", "...", "..."], "correct": 0, "explanation": "..."}';

    final response = await chat(message, []);

    try {
      final jsonStr = response.replaceAll('```json', '').replaceAll('```', '').trim();
      return jsonDecode(jsonStr);
    } catch (e) {
      throw Exception('فشل تحليل السؤال: $e');
    }
  }

  /// Get daily challenge
  Future<Map<String, dynamic>> getDailyChallenge() async {
    final message = 'أنشئ تحدي يومي في النحو العربي. رد بصيغة JSON: {"title": "...", "description": "...", "question": "...", "answers": ["...", "...", "..."], "correct": 0, "points": 50}';

    final response = await chat(message, []);

    try {
      final jsonStr = response.replaceAll('```json', '').replaceAll('```', '').trim();
      return jsonDecode(jsonStr);
    } catch (e) {
      throw Exception('فشل تحليل التحدي: $e');
    }
  }

  /// Health check for Cloud Functions
  Future<bool> healthCheck() async {
    try {
      final callable = _functions.httpsCallable('healthCheck');
      final result = await callable.call();
      final data = result.data as Map<String, dynamic>;
      return data['status'] == 'ok';
    } catch (e) {
      return false;
    }
  }

  /// Check which method is being used
  bool get isUsingCloudFunctions => _useCloudFunctions;
}
