import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// خدمة التخزين المؤقت - Hive + Offline Mode
class CacheService {
  factory CacheService() => _instance;
  CacheService._internal();
  static final CacheService _instance = CacheService._internal();

  // أسماء الصناديق
  static const String _userBox = 'userBox';

  static const String _questionsBox = 'questionsBox';
  static const String _progressBox = 'progressBox';
  static const String _settingsBox = 'settingsBox';
  static const String _cacheBox = 'cacheBox';
  bool _isInitialized = false;

  // ==================== Initialization ====================

  /// مسح كل الكاش
  Future<void> clearAllCache() async {
    await Hive.box<dynamic>(_userBox).clear();
    await Hive.box<dynamic>(_questionsBox).clear();
    await Hive.box<dynamic>(_progressBox).clear();
    await Hive.box<dynamic>(_settingsBox).clear();
    await Hive.box<dynamic>(_cacheBox).clear();
    debugPrint('✅ All cache cleared');
  }

  // ==================== User Cache ====================

  /// مسح الكاش المنتهي
  Future<void> clearExpiredCache() async {
    final box = Hive.box<dynamic>(_cacheBox);
    final keysToDelete = <String>[];

    for (final key in box.keys) {
      final entry = box.get(key) as Map<String, dynamic>?;
      if (entry != null) {
        final expiresAt = DateTime.parse(entry['expires_at'] as String);
        if (DateTime.now().isAfter(expiresAt)) {
          keysToDelete.add(key.toString());
        }
      }
    }

    for (final key in keysToDelete) {
      await box.delete(key);
    }
  }

  /// إغلاق كل الصناديق
  Future<void> close() async {
    await Hive.box<dynamic>(_userBox).close();
    await Hive.box<dynamic>(_questionsBox).close();
    await Hive.box<dynamic>(_progressBox).close();
    await Hive.box<dynamic>(_settingsBox).close();
    await Hive.box<dynamic>(_cacheBox).close();
    _isInitialized = false;
  }

  /// حذف كاش محدد
  Future<void> deleteCache(String key) async {
    final box = Hive.box<dynamic>(_cacheBox);
    await box.delete(key);
  }

  /// جلب بيانات من الكاش
  dynamic getCache(String key) {
    final box = Hive.box<dynamic>(_cacheBox);
    final entry = box.get(key) as Map<String, dynamic>?;
    if (entry == null) {
      return null;
    }

    final expiresAt = DateTime.parse(entry['expires_at'] as String);
    if (DateTime.now().isAfter(expiresAt)) {
      unawaited(box.delete(key));
      return null;
    }

    return entry['value'];
  }

  // ==================== Questions Cache ====================

  /// الحصول على حجم الكاش
  Future<Map<String, int>> getCacheSize() async => {
        'user': Hive.box<dynamic>(_userBox).length,
        'questions': Hive.box<dynamic>(_questionsBox).length,
        'progress': Hive.box<dynamic>(_progressBox).length,
        'settings': Hive.box<dynamic>(_settingsBox).length,
        'general': Hive.box<dynamic>(_cacheBox).length,
      };

  /// جلب الأسئلة
  List<Map<String, dynamic>>? getQuestions({String? level}) {
    final box = Hive.box<dynamic>(_questionsBox);
    final key = level != null ? 'questions_$level' : 'questions_all';
    final data = box.get(key) as List<dynamic>?;
    if (data == null) {
      return null;
    }
    return data.cast<Map<String, dynamic>>();
  }

  /// جلب إعدادات المستخدم
  Map<String, dynamic> getSettings() {
    final box = Hive.box<dynamic>(_settingsBox);
    return box.get('user_settings', defaultValue: {}) as Map<String, dynamic>;
  }

  // ==================== Progress Cache ====================

  /// جلب البيانات غير المتزامنة
  List<Map<String, dynamic>> getUnsyncedProgress() {
    final box = Hive.box<dynamic>(_progressBox);
    final unsynced = <Map<String, dynamic>>[];

    for (final key in box.keys) {
      final data = box.get(key) as Map<String, dynamic>?;
      if (data != null && data['synced'] == false) {
        unsynced.add(data);
      }
    }

    return unsynced;
  }

  /// جلب بيانات المستخدم
  Map<String, dynamic>? getUserData() {
    final box = Hive.box<dynamic>(_userBox);
    return box.get('user_data') as Map<String, dynamic>?;
  }

  /// جلب تقدم المستخدم
  List<Map<String, dynamic>> getUserProgress(String userId) {
    final box = Hive.box<dynamic>(_progressBox);
    final progress = <Map<String, dynamic>>[];

    for (final key in box.keys) {
      if (key.toString().startsWith('progress_$userId')) {
        final data = box.get(key) as Map<String, dynamic>?;
        if (data != null) {
          progress.add(data);
        }
      }
    }

    return progress;
  }

  /// تهيئة Hive
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    try {
      await Hive.initFlutter();

      // فتح الصناديق
      await Hive.openBox<dynamic>(_userBox);
      await Hive.openBox<dynamic>(_questionsBox);
      await Hive.openBox<dynamic>(_progressBox);
      await Hive.openBox<dynamic>(_settingsBox);
      await Hive.openBox<dynamic>(_cacheBox);

      _isInitialized = true;
      debugPrint('✅ Hive initialized successfully');
    } on Object catch (e) {
      debugPrint('❌ Hive initialization failed: $e');
    }
  }

  // ==================== Settings Cache ====================

  /// التحقق من حالة تسجيل الدخول
  bool isLoggedIn() {
    final box = Hive.box<dynamic>(_userBox);
    return box.get('is_logged_in', defaultValue: false) as bool;
  }

  /// التحقق من وضع عدم الاتصال
  bool isOfflineMode() {
    final box = Hive.box<dynamic>(_settingsBox);
    return box.get('offline_mode', defaultValue: false) as bool;
  }

  /// التحقق من صلاحية الكاش (أقل من 24 ساعة)
  bool isQuestionsCacheValid({String? level}) {
    final box = Hive.box<dynamic>(_questionsBox);
    final key = level != null ? 'questions_$level' : 'questions_all';
    final timestamp = box.get('${key}_timestamp') as String?;
    if (timestamp == null) {
      return false;
    }

    final cacheTime = DateTime.parse(timestamp);
    final difference = DateTime.now().difference(cacheTime);
    return difference.inHours < 24;
  }

  /// تحديث حالة التزامن
  Future<void> markAsSynced(String key) async {
    final box = Hive.box<dynamic>(_progressBox);
    final data = box.get(key) as Map<String, dynamic>?;
    if (data != null) {
      data['synced'] = true;
      await box.put(key, data);
    }
  }

  // ==================== General Cache ====================

  /// حفظ الأسئلة
  Future<void> saveQuestions(
    List<Map<String, dynamic>> questions, {
    String? level,
  }) async {
    final box = Hive.box<dynamic>(_questionsBox);
    final key = level != null ? 'questions_$level' : 'questions_all';
    await box.put(key, questions);
    await box.put('${key}_timestamp', DateTime.now().toIso8601String());
  }

  /// حفظ تقدم الاختبار
  Future<void> saveQuizProgress({
    required String userId,
    required String level,
    required int score,
    required int totalQuestions,
    required double percentage,
  }) async {
    final box = Hive.box<dynamic>(_progressBox);
    final progress = {
      'user_id': userId,
      'level': level,
      'score': score,
      'total_questions': totalQuestions,
      'percentage': percentage,
      'timestamp': DateTime.now().toIso8601String(),
      'synced': false,
    };

    final key = 'progress_${userId}_$level';
    await box.put(key, progress);
  }

  /// حفظ إعدادات المستخدم
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final box = Hive.box<dynamic>(_settingsBox);
    await box.put('user_settings', settings);
  }

  /// حفظ بيانات المستخدم
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    final box = Hive.box<dynamic>(_userBox);
    await box.put('user_data', userData);
    await box.put('user_data_timestamp', DateTime.now().toIso8601String());
  }

  // ==================== Cache Management ====================

  /// حفظ بيانات عامة مع TTL
  Future<void> setCache({
    required String key,
    required Object? value,
    Duration ttl = const Duration(hours: 1),
  }) async {
    final box = Hive.box<dynamic>(_cacheBox);
    final cacheEntry = {
      'value': value,
      'expires_at': DateTime.now().add(ttl).toIso8601String(),
    };
    await box.put(key, cacheEntry);
  }

  /// حفظ حالة تسجيل الدخول
  Future<void> setLoggedIn({required bool value}) async {
    final box = Hive.box<dynamic>(_userBox);
    await box.put('is_logged_in', value);
  }

  /// حفظ وضع عدم الاتصال
  Future<void> setOfflineMode({required bool enabled}) async {
    final box = Hive.box<dynamic>(_settingsBox);
    await box.put('offline_mode', enabled);
  }
}
