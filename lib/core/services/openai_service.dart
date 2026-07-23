import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

// ============================================
// OpenAIService - OpenAI API Service
// ============================================
class OpenAIService {
  OpenAIService() : _apiKey = dotenv.env['OPENAI_API_KEY'] ?? '' {
    if (_apiKey.isEmpty || _apiKey == 'your_openai_api_key_here') {
      debugPrint('OPENAI_API_KEY not found in .env');
      _initialized = false;
      return;
    }
    _initialized = true;
    debugPrint('OpenAIService initialized');
  }
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  final String _apiKey;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  // ============================================
  // Grammar analysis
  // ============================================
  Future<String> analyzeGrammar(String sentence) async =>
      getEducationalResponse('Analyze this Arabic sentence in detail: "$sentence"', taskType: 'grammar');

  // ============================================
  // Explain rules
  // ============================================
  Future<String> explainRule(String rule) async =>
      getEducationalResponse('Explain this grammar rule in simple terms: "$rule"', taskType: 'explanation');

  // ============================================
  // NEW: generateContent - compatible with GeminiService
  // Throws exception on failure so fallback works
  // ============================================
  Future<String> generateContent(String prompt) async {
    if (!_initialized) {
      throw Exception('OpenAI service not initialized. Check API key.');
    }
    return getEducationalResponse(prompt);
  }

  // ============================================
  // Generate quiz
  // ============================================
  Future<String> generateQuiz(String topic, {int count = 5}) async => getEducationalResponse(
    'Generate $count multiple choice questions about: "$topic" with correct answers and explanations',
    taskType: 'quiz',
  );

  // ============================================
  // Core: send question and get response
  // Throws exception on failure so fallback works
  // ============================================
  Future<String> getEducationalResponse(String prompt, {String taskType = 'general'}) async {
    if (!_initialized) {
      throw Exception('OpenAI service not initialized. Check API key.');
    }

    final systemRole = _buildSystemRole(taskType);

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $_apiKey'},
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {'role': 'system', 'content': systemRole},
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.7,
          'max_tokens': 2048,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = data['choices'] as List<dynamic>;
        final firstChoice = choices[0] as Map<String, dynamic>;
        final message = firstChoice['message'] as Map<String, dynamic>;
        return message['content'] as String? ?? 'No answer';
      } else {
        debugPrint('OpenAI API error: ${response.statusCode} - ${response.body}');
        throw Exception('OpenAI API error: ${response.statusCode} - ${response.body}'); // FIXED: throw
      }
    } catch (e) {
      debugPrint('OpenAI error: $e');
      throw Exception('OpenAI failed: $e'); // FIXED: throw instead of return string
    }
  }

  // ============================================
  // Provide feedback
  // ============================================
  Future<String> provideFeedback(String studentAnswer, String correctAnswer) async => getEducationalResponse(
    'Correct student answer: "$studentAnswer" vs correct answer: "$correctAnswer"',
    taskType: 'feedback',
  );

  // ============================================
  // Summarize text
  // ============================================
  Future<String> summarizeText(String text) async =>
      getEducationalResponse('Summarize this text: "$text"', taskType: 'summary');

  // ============================================
  // System Role Builder
  // ============================================
  String _buildSystemRole(String taskType) {
    const baseRole = '''
You are "Ustaz Al-Nahw Al-Arabi" - an expert in Arabic language, grammar, morphology, and rhetoric.
Instructions:
- Always answer in formal Arabic (Fusha)
- Use examples from the Quran and Arabic poetry when possible
- Be precise in grammar and rules
- Explain in a simple style suitable for students
- Use proper formatting (headings, lists, examples)
''';

    switch (taskType) {
      case 'grammar':
        return '$baseRole\nTask: Analyze Arabic sentences with precision and detail.';
      case 'quiz':
        return '$baseRole\nTask: Generate multiple choice questions in Arabic grammar.';
      case 'explanation':
        return '$baseRole\nTask: Explain grammar rules in a simplified manner.';
      case 'feedback':
        return '$baseRole\nTask: Correct student mistakes and provide constructive advice.';
      case 'summary':
        return '$baseRole\nTask: Summarize Arabic texts.';
      default:
        return '$baseRole\nTask: Answer student questions in Arabic grammar.';
    }
  }
}
 