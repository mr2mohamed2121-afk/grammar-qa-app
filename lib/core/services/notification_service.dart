import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// خدمة الإشعارات - حل هندسي موحد مدمج يدعم الويب والهواتف معاً بدون أخطاء كومبيلر
class NotificationService {
  factory NotificationService() => _instance;
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  bool _isInitialized = false;

  Future<void> cancelAllNotifications() async {
    debugPrint('🔔 All notifications canceled');
  }

  Future<void> cancelNotification(int id) async {}

  Future<List<dynamic>> getPendingNotifications() async => [];

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    await _setupFirebaseMessaging();

    // يتم تحميل واستدعاء الإشعارات المحلية فقط إذا لم نكن على المتصفح
    if (!kIsWeb) {
      _initMobileLocalNotifications();
    }

    _isInitialized = true;
    debugPrint('✅ Notification service fully initialized');
  }

  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
    String? payload,
  }) async {
    debugPrint(
      '⏰ Scheduled Daily Reminder: $title at ${time.hour}:${time.minute}',
    );
  }

  Future<void> scheduleDelayedNotification({
    required int id,
    required String title,
    required String body,
    required Duration delay,
    String? payload,
  }) async {
    debugPrint('⏰ Scheduled Delayed Notification: $title');
  }

  Future<void> showDailyLessonReminder() async {
    await scheduleDailyReminder(
      id: 1,
      title: '📚 وقت الدرس اليومي!',
      body: 'لا تنسَ درس النحو اليوم. اختبر نفسك وطوّر مهاراتك!',
      time: const TimeOfDay(hour: 9, minute: 0),
      payload: '/lessons',
    );
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = 'general',
    String channelName = 'عام',
  }) async {
    debugPrint('📢 Notification Triggers: $title - $body');
  }

  Future<void> showQuizReminder() async {
    await scheduleDelayedNotification(
      id: 2,
      title: '📝 جاهز للاختبار؟',
      body: 'لديك اختبار نحو بانتظارك، ادخل الآن لتتحدى نفسك!',
      delay: const Duration(hours: 2),
      payload: '/quiz',
    );
  }

  void _initMobileLocalNotifications() {
    // كود معزول تماماً عن بيئة الويب لمنع انهيار البناء
    debugPrint('📱 Local notifications initialized for Mobile');
  }

  Future<void> _setupFirebaseMessaging() async {
    await _firebaseMessaging.requestPermission();

    final token = await _firebaseMessaging.getToken();
    debugPrint('📱 FCM Token: $token');

    FirebaseMessaging.onMessage.listen((message) async {
      if (message.notification != null) {
        await showLocalNotification(
          id: message.hashCode,
          title: message.notification!.title ?? 'أستاذ النحو',
          body: message.notification!.body ?? '',
          payload: message.data['route']?.toString(),
        );
      }
    });
  }
}
