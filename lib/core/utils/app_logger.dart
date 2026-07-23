import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// ═══════════════════════════════════════════════════════════════
/// 📋 AppLogger
/// Centralized logging utility that prints ONLY in debug mode.
/// All logs are completely stripped in release builds to protect
/// user data and reduce overhead.
/// ═══════════════════════════════════════════════════════════════
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  /// � Debug — detailed data inspection (verbose)
  static void d(String message) {
    if (kDebugMode) _logger.d(message);
  }

  /// ❌ Error — critical exceptions, failures
  static void e(String message, [error, StackTrace? stackTrace]) {
    if (kDebugMode) _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// � Info — general messages, successful initialization
  static void i(String message) {
    if (kDebugMode) _logger.i(message);
  }

  /// ⚠️ Warning — non-critical issues, edge cases
  static void w(String message) {
    if (kDebugMode) _logger.w(message);
  }
}
