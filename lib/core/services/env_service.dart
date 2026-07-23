import 'package:flutter/material.dart'; // ← أضف ده
import 'package:flutter_dotenv/flutter_dotenv.dart';

// ============================================
// 🔐 EnvService - قراءة المتغيرات من .env
// ============================================
class EnvService {
  EnvService._(); // private constructor

  static String get appName => dotenv.env['APP_NAME'] ?? 'أستاذ النحو العربي';

  /// App Config
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
  static String get firebaseAuthDomain => dotenv.env['FIREBASE_AUTH_DOMAIN'] ?? '';
  static String get firebaseMeasurementId => dotenv.env['FIREBASE_MEASUREMENT_ID'] ?? '';
  static String get firebaseMessagingSenderId => dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '';
  static String get firebaseProjectId => dotenv.env['FIREBASE_PROJECT_ID'] ?? '';
  static String get firebaseStorageBucket => dotenv.env['FIREBASE_STORAGE_BUCKET'] ?? '';

  /// Firebase Config
  static String get firebaseWebApiKey => dotenv.env['FIREBASE_WEB_API_KEY'] ?? '';

  static String get firebaseWebAppId => dotenv.env['FIREBASE_WEB_APP_ID'] ?? '';

  /// API Keys
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static String get openaiApiKey => dotenv.env['OPENAI_API_KEY'] ?? '';

  /// قراءة أي متغير من .env
  static String? get(String key) => dotenv.env[key];

  /// التحقق من وجود المفتاح
  static bool hasKey(String key) =>
      dotenv.env.containsKey(key) && dotenv.env[key] != null && dotenv.env[key]!.isNotEmpty;

  /// طباعة كل المتغيرات (للتصحيح فقط - لا تستخدم في الإنتاج!)
  static void printAll() {
    for (final entry in dotenv.env.entries) {
      final value = entry.value;
      final masked = value.length > 10 ? '${value.substring(0, 10)}...' : value;
      debugPrint('📝 ${entry.key}: $masked');
    }
  }
}

// ============================================
// Extension للوصول السريع
// ============================================
extension EnvExtension on String {
  String? get env => dotenv.env[this];
}
