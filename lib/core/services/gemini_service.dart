import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

// ============================================
// GeminiService - Google Gemini AI Service
// ============================================
class GeminiService {

  GeminiService() : _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '' {
    if (_apiKey.isEmpty || _apiKey == 'your_gemini_api_key_here') {
      debugPrint('GEMINI_API_KEY not found in .env');
      _initialized = false;
      return;
    }

    try {
      _model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: _apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          maxOutputTokens: 2048,
        ),
      );
      _initialized = true;
      debugPrint('GeminiService initialized');
    } catch (e) {
      debugPrint('GeminiService init error: $e');
      _initialized = false;
    }
  }
  late final GenerativeModel _model;
  final String _apiKey;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  // ============================================
  // Core: send question and get response
  // Throws exception on failure so fallback works
  // ============================================
  Future<String> generateContent(String prompt) async {
    if (!_initialized) {
      throw Exception('Gemini service not initialized. Check API key.');
    }

    try {
      final response = await _model.generateContent([
        Content.text(_buildArabicPrompt(prompt)),
      ]);

      return response.text ?? 'No answer';
    } catch (e) {
      debugPrint('Gemini error: $e');
      throw Exception(
          'Gemini failed: $e',); // FIXED: throw instead of return string
    }
  }

  // ============================================
  // Grammar analysis
  // ============================================
  Future<String> analyzeGrammar(String sentence) async {
    final prompt = '''
You are an expert Arabic grammar teacher. Analyze the following sentence in detail:

Sentence: "$sentence"

Write the analysis as follows:
1. Sentence type
2. Grammatical parsing of each word
3. Grammatical issues (if any)
4. Important notes
''';
    return generateContent(prompt);
  }

  // ============================================
  // Generate quiz
  // ============================================
  Future<String> generateQuiz(String topic, {int count = 5}) async {
    final prompt = '''
You are an Arabic grammar teacher. Generate $count multiple choice questions about: "$topic"

Write the questions in this format:

**Question 1:** [Question text]
A) [First option]
B) [Second option]
C) [Third option]
D) [Fourth option]
**Correct Answer:** [A/B/C/D]
**Explanation:** [Why this answer is correct]
''';
    return generateContent(prompt);
  }

  // ============================================
  // Explain grammar rules
  // ============================================
  Future<String> explainRule(String rule) async {
    final prompt = '''
You are an outstanding Arabic grammar teacher. Explain the following rule in a simple and understandable way for students:

Rule: "$rule"

Write the explanation in this format:
1. Definition
2. Examples
3. Exceptions (if any)
4. Practical exercises
''';
    return generateContent(prompt);
  }

  // ============================================
  // Summarize text
  // ============================================
  Future<String> summarizeText(String text) async {
    final prompt = '''
Summarize the following text in a simple and understandable way:

Text: "$text"

Write the summary with main points.
''';
    return generateContent(prompt);
  }

  // ============================================
  // Provide feedback
  // ============================================
  Future<String> provideFeedback(
      String studentAnswer, String correctAnswer,) async {
    final prompt = '''
You are an Arabic grammar teacher. Correct the student's answer and provide constructive feedback:

Student answer: "$studentAnswer"
Correct answer: "$correctAnswer"

Write the feedback in this format:
1. Overall evaluation
2. Errors and how to correct them
3. Positive points
4. Tips for improvement
''';
    return generateContent(prompt);
  }

  // ============================================
  // Prompt Builder (adds Arabic context)
  // ============================================
  String _buildArabicPrompt(String userPrompt) => '''
You are "Ustaz Al-Nahw Al-Arabi" - an intelligent assistant specialized in teaching Arabic grammar, morphology, and rhetoric rules.

Instructions:
- Always answer in formal Arabic (Fusha)
- Use clear examples from the Quran or Arabic poetry when possible
- Be precise in grammatical parsing and rules
- Explain in a simple style suitable for students
- Use proper formatting (headings, lists, examples)

Student question: $userPrompt
''';
}
