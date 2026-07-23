import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:injectable/injectable.dart';

// 🔥 debugPrint helper
void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}

@lazySingleton
class AiTutorService {
  factory AiTutorService() => _instance;
  AiTutorService._internal();
  static final AiTutorService _instance = AiTutorService._internal();

  String? _cachedApiKey;
  final _functions = FirebaseFunctions.instance;

  // 🔥 CHANGED: false على الويب (CORS)، true على الموبايل
  bool _useCloudFunctions = !kIsWeb;

  /// Check which method is being used
  bool get isUsingCloudFunctions => _useCloudFunctions;

  // Answer student question
  Future<String> answerStudentQuestion(String question) async {
    final prompt = '''
    أنت مدرس نحو عربي متخصج. الطالب يسأل:
    "$question"

    اجب بشكل:
    1. مبسط ومفهوم
    2. مع أمثلة توضيحية
    3. مع ذكر القاعدة النحوية
    4. تشجيعي ومحفز
    ''';

    return chat(prompt, []);
  }

  /// Main chat method
  Future<String> chat(
    String message,
    List<Map<String, dynamic>> history,
  ) async {
    if (_useCloudFunctions) {
      try {
        return _chatViaCloudFunction(message, history);
      } catch (e) {
        _useCloudFunctions = false;
        return _chatViaDirectApi(message, history);
      }
    } else {
      return _chatViaDirectApi(message, history);
    }
  }

  /// Explain concept
  Future<String> explainConcept(String concept) async {
    final message =
        'اشرح مفهوم "$concept" في النحو العربي بطريقة مفصلة ومبسطة للطالب. استخدم أمثلة واضحة. اكتب بالعربية الفصحى.';
    return chat(message, []);
  }

  // Generate explanation for grammar question
  Future<String> explainGrammarQuestion({
    required String question,
    required String correctAnswer,
    required String userAnswer,
    required String category,
  }) async {
    final prompt = '''
    أنت مدرس نحو عربي متخصص. سؤال الطالب:
    "$question"

    الإجابة الصحيحة: $correctAnswer
    إجابة الطالب: $userAnswer

    اشرح بالعربية بشكل مبسط:
    1. لماذا الإجابة الصحيحة صحيحة
    2. الخطأ في إجابة الطالب (إذا كانت خاطئة)
    3. القاعدة النحوية المستخدمة
    4. مثال إضافي

    اجعل الشرح بسيطاً ومفهوماً للمبتدئين.
    ''';

    return chat(prompt, []);
  }

  // Generate daily challenge
  Future<Map<String, dynamic>> generateDailyChallenge() async {
    const prompt = '''
    أنشئ تحدي يومي في النحو العربي.
    التحدي يجب أن يكون:
    1. ممتع ومشوق
    2. قصير (5-10 دقائق)
    3. تدريجي الصعوبة
    4. مع مكافأة عند الإنجاز

    اجعل الرد في تنسيق JSON:
    {
      "title": "عنوان التحدي",
      "description": "وصف التحدي",
      "questions": [
        {
          "question": "السؤال",
          "options": ["أ", "ب", "ج", "د"],
          "correct": 0
        }
      ],
      "reward": "المكافأة",
      "timeLimit": 10
    }
    ''';

    final response = await chat(prompt, []);
    try {
      final decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      // If the model returned a JSON string for the map, try parsing again
      if (decoded is String) {
        final decoded2 = jsonDecode(decoded);
        if (decoded2 is Map<String, dynamic>) return decoded2;
      }
      throw Exception('Invalid JSON format for daily challenge');
    } on FormatException {
      return {
        'title': 'Daily Challenge',
        'description': 'Practice Arabic Grammar',
        'questions': [],
        'reward': '50 Points',
        'timeLimit': 10,
      };
    }
  }

  // Generate new question based on topic
  Future<Map<String, dynamic>> generateQuestion(
    String topic,
    String difficulty,
  ) async {
    final prompt = '''
    أنشئ سؤال نحو عربي في موضوع: $topic
    المستوى: $difficulty

    اجعل السؤال في هذا التنسيق JSON:
    {
      "question": "نص السؤال",
      "options": ["خيار1", "خيار2", "خيار3", "خيار4"],
      "correctAnswer": 0,
      "explanation": "الشرح التفصيلي",
      "rule": "القاعدة النحوية"
    }
    ''';

    final response = await chat(prompt, []);
    try {
      final decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is String) {
        final decoded2 = jsonDecode(decoded);
        if (decoded2 is Map<String, dynamic>) return decoded2;
      }
      throw Exception('Invalid JSON format for generated question');
    } on FormatException catch (e) {
      return {
        'question': 'Failed to generate question',
        'options': ['A', 'B', 'C', 'D'],
        'correctAnswer': 0,
        'explanation': 'Error: $e',
        'rule': '',
      };
    }
  }

  // Generate study tips
  Future<String> generateStudyTips(String weakArea) async {
    final prompt = '''
    الطالب يواجه صعوبة في: $weakArea
    قدم 5 نصائح عملية للتحسن في هذا المجال.
    اجعل النصائح محددة وقابلة للتطبيق.
    ''';

    return chat(prompt, []);
  }

  /// Get daily challenge (alias)
  Future<Map<String, dynamic>> getDailyChallenge() async => generateDailyChallenge();

  /// 🔥 UPDATED: Health check
  Future<bool> healthCheck() async {
    if (kIsWeb) return true;
    try {
      final callable = _functions.httpsCallable('healthCheck');
      final result = await callable.call<Map<String, dynamic>>();
      final data = result.data;
      return data['status'] == 'ok';
    } catch (e) {
      return false;
    }
  }

  /// Secure method: Cloud Functions Proxy
  Future<String> _chatViaCloudFunction(
    String message,
    List<Map<String, dynamic>> history,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('الرجاء تسجيل الدخول أولاّ');
    }

    final callable = _functions.httpsCallable('askGemini');

    final result = await callable.call<Map<String, dynamic>>({
      'message': message,
      'conversationHistory': history,
    });

    final data = result.data;

    if (data['success'] == true) {
      return data['response'] as String;
    } else {
      throw Exception(data['error'] ?? 'حدث خطأ غير معروف');
    }
  }

  /// Fallback method: Direct API using google_generative_ai package
  Future<String> _chatViaDirectApi(
    String message,
    List<Map<String, dynamic>> history,
  ) async {
    final apiKey = await _getApiKey();

    // 🔥 NEW: Use google_generative_ai package instead of manual HTTP
    final model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );

    // Convert history to Content
    final contents = <Content>[];
    for (final msg in history) {
      if (msg['role'] == 'user') {
        final contentText = msg['content'];
        contents.add(Content.text(contentText is String ? contentText : ''));
      }
    }
    contents.add(Content.text(message));

    final response = await model.generateContent(contents);
    return response.text ?? 'لم يتم الحصول على رد';
  }

  /// 🔥 UPDATED: Try Remote Config first, then .env as fallback
  Future<String> _getApiKey() async {
    if (_cachedApiKey != null) return _cachedApiKey!;

    // Method 1: Firebase Remote Config
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.fetchAndActivate();
      final key = remoteConfig.getString('gemini_api_key');
      if (key.isNotEmpty) {
        _cachedApiKey = key;
        debugPrint('✅ API Key loaded from Remote Config');
        return _cachedApiKey!;
      }
    } catch (e) {
      debugPrint('⚠️ Remote Config failed: $e');
    }

    // Method 2: .env file (fallback)
    try {
      final key = dotenv.env['GEMINI_API_KEY'] ?? '';
      if (key.isNotEmpty && key != 'your_gemini_api_key_here') {
        _cachedApiKey = key;
        debugPrint('✅ API Key loaded from .env');
        return _cachedApiKey!;
      }
    } catch (e) {
      debugPrint('⚠️ .env failed: $e');
    }

    throw Exception(
      'لم يتم العثور على API Key. تأكد من Remote Config أو ملف .env',
    );
  }
}
