import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';

// ============================================
// 🎛️ RemoteConfigService - التحكم عن بُعد
// ============================================
class RemoteConfigService {
  factory RemoteConfigService() => _instance;
  RemoteConfigService._(); // private constructor
  static final RemoteConfigService _instance = RemoteConfigService._();

  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// التهيئة الأولى
  Future<void> initialize() async {
    try {
      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: const Duration(hours: 1),
      ),);

      // القيم الافتراضية (لو مفيش نت)
      await _remoteConfig.setDefaults(const {
        'welcome_message': 'أهلاً بك في أستاذ النحو العربي! 📚',
        'maintenance_mode': false,
        'maintenance_message': 'التطبيق في وضع الصيانة، نرجو المحاولة لاحقاً.',
        'app_version': '1.0.0',
        'force_update': false,
        'update_url': '',
        'show_ads': false,
        'max_questions_per_quiz': 10,
        'enable_ai_tutor': true,
        'enable_live_sessions': true,
        'show_confetti': true,
      });

      await _remoteConfig.fetchAndActivate();
      _initialized = true;

      debugPrint('✅ Remote Config initialized');
      debugPrint('📝 Welcome: ${_remoteConfig.getString('welcome_message')}');
    } catch (e) {
      debugPrint('❌ Remote Config error: $e');
      _initialized = false;
    }
  }

  // ============================================
  // getters للقيم
  // ============================================

  /// رسالة الترحيب
  String get welcomeMessage => _remoteConfig.getString('welcome_message');

  /// وضع الصيانة
  bool get isMaintenanceMode => _remoteConfig.getBool('maintenance_mode');

  /// رسالة الصيانة
  String get maintenanceMessage =>
      _remoteConfig.getString('maintenance_message');

  /// إجبار التحديث
  bool get forceUpdate => _remoteConfig.getBool('force_update');

  /// رابط التحديث
  String get updateUrl => _remoteConfig.getString('update_url');

  /// إظهار الإعلانات
  bool get showAds => _remoteConfig.getBool('show_ads');

  /// أقصى عدد أسئلة في الاختبار
  int get maxQuestionsPerQuiz => _remoteConfig.getInt('max_questions_per_quiz');

  /// تفعيل المعلم الذكي
  bool get enableAiTutor => _remoteConfig.getBool('enable_ai_tutor');

  /// تفعيل الجلسات المباشرة
  bool get enableLiveSessions => _remoteConfig.getBool('enable_live_sessions');

  /// إظهار الاحتفال
  bool get showConfetti => _remoteConfig.getBool('show_confetti');

  /// التحديث اليدوي
  Future<bool> fetchAndActivate() async {
    try {
      final updated = await _remoteConfig.fetchAndActivate();
      debugPrint(
          updated ? '🔄 Remote Config updated!' : '✓ Remote Config up to date',);
      return updated;
    } catch (e) {
      debugPrint('❌ Fetch error: $e');
      return false;
    }
  }
}
