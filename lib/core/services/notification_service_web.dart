import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  factory NotificationService() => _instance;
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  bool _isInitialized = false;

  Future<void> cancelAllNotifications() async {}

  Future<void> cancelNotification(int id) async {}

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    await _setupFirebaseMessaging();
    _isInitialized = true;
    debugPrint('🌐 Web Notifications initialized successfully');
  }

  Future<void> showDailyLessonReminder() async {}
  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    debugPrint('🌐 Web Foreground Notification: $title - $body');
  }

  Future<void> showQuizReminder() async {}
  Future<void> _setupFirebaseMessaging() async {
    await _firebaseMessaging.requestPermission();
    final token = await _firebaseMessaging.getToken();
    debugPrint('📱 Web FCM Token: $token');
  }
}
