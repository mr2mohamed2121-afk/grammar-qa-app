import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class ErrorLoggerService {
  ErrorLoggerService(this._crashlytics);
  final FirebaseCrashlytics _crashlytics;

  Future<void> initialize() async {
    // Enable Crashlytics collection
    await _crashlytics.setCrashlyticsCollectionEnabled(true);

    // Pass all uncaught errors to Crashlytics
    FlutterError.onError = _crashlytics.recordFlutterFatalError;

    // Pass all uncaught asynchronous errors
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(_crashlytics.recordError(error, stack, fatal: true));
      return true;
    };
  }

  Future<void> logError(Object error, StackTrace? stackTrace, {String? reason, bool fatal = false}) async {
    await _crashlytics.recordError(error, stackTrace, reason: reason, fatal: fatal);
  }

  Future<void> logMessage(String message) async {
    await _crashlytics.log(message);
  }

  Future<void> setCustomKey(String key, Object value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  Future<void> setCustomKeys(Map<String, Object> keys) async {
    for (final entry in keys.entries) {
      await _crashlytics.setCustomKey(entry.key, entry.value);
    }
  }

  Future<void> setUserIdentifier(String userId) async {
    await _crashlytics.setUserIdentifier(userId);
  }
}
