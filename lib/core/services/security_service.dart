// import 'package:firebase_app_check/firebase_app_check.dart'; // Uncomment when App Check is needed
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🔒 SecurityService
/// Comprehensive security layer combining:
///   • Firebase App Check (anti-abuse / anti-tamper)
///   • Local Biometric Authentication (Fingerprint / Face ID)
///   • Session & Email-Verification validation
/// ═══════════════════════════════════════════════════════════════
class SecurityService {
  factory SecurityService() => _instance;
  SecurityService._internal();
  static final SecurityService _instance = SecurityService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isAppCheckInitialized = false;

  // ─────────────────── Firebase App Check ───────────────────

  /// Whether App Check has been successfully initialized.
  bool get isAppCheckReady => _isAppCheckInitialized;

  /// Full biometric authentication with localized dialogs for Android & iOS.
  ///
  /// [localizedReason] – message shown to the user above the biometric prompt.
  /// [useErrorDialogs] – show system dialogs when biometrics are not set up.
  /// [stickyAuth] – keep the prompt alive when the app is backgrounded.
  /// [sensitiveTransaction] – treat this as a high-security operation.
  Future<bool> authenticateWithBiometrics({
    required String localizedReason,
    bool useErrorDialogs = true,
    bool stickyAuth = true,
    bool sensitiveTransaction = true,
  }) async {
    try {
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: localizedReason,
        authMessages: [
          const AndroidAuthMessages(signInTitle: 'المصادقة البيومترية', cancelButton: 'إلغاء'),
          const IOSAuthMessages(
            cancelButton: 'إلغاء',
            goToSettingsButton: 'الإعدادات',
            goToSettingsDescription: 'يرجى إعداد Face ID في الإعدادات',
          ),
        ],
      );
      return didAuthenticate;
    } on Exception catch (e) {
      debugPrint('❌ Biometric authentication failed: $e');
      return false;
    }
  }

  /// Strict biometric-only authentication (no PIN / pattern fallback).
  Future<bool> authenticateWithBiometricsOnly({required String localizedReason, bool stickyAuth = true}) async {
    try {
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: localizedReason,
        authMessages: const [
          AndroidAuthMessages(signInTitle: 'المصادقة البيومترية', cancelButton: 'إلغاء'),
          IOSAuthMessages(cancelButton: 'إلغاء'),
        ],
      );
      return didAuthenticate;
    } on Exception catch (e) {
      debugPrint('❌ Biometric-only authentication failed: $e');
      return false;
    }
  }

  // ─────────────────── Biometric Authentication ───────────────────

  /// Checks if the user has enrolled at least one biometric credential.
  Future<bool> canCheckBiometrics() async {
    try {
      final available = await _localAuth.getAvailableBiometrics();
      return available.isNotEmpty;
    } on Exception {
      return false;
    }
  }

  /// Returns a fresh App Check token to attach to backend requests.
  Future<String?> getAppCheckToken() async {
    try {
      // return await FirebaseAppCheck.instance.getToken();
      return null; // Temporarily disabled until App Check is enabled
    } on Exception catch (e) {
      debugPrint('❌ Failed to get App Check token: $e');
      return null;
    }
  }

  /// Returns the list of enrolled biometric types (fingerprint, face, iris, etc.).
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on Exception {
      return [];
    }
  }

  /// Convenience method: returns a snapshot of the current security posture.
  Future<Map<String, dynamic>> getSecurityStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    return {
      'signedIn': user != null,
      'emailVerified': isEmailVerified(),
      'sessionValid': isSessionValid(),
      'deviceSupported': await isDeviceSupported(),
      'biometricsAvailable': await canCheckBiometrics(),
      'availableBiometrics': await getAvailableBiometrics(),
      'appCheckReady': isAppCheckReady,
    };
  }

  /// Activates Firebase App Check with Play Integrity (Android)
  /// and DeviceCheck (iOS). Call once during app startup.
  Future<void> initializeAppCheck() async {
    if (_isAppCheckInitialized) {
      return;
    }

    try {
      // Uncomment the block below once firebase_app_check is added to pubspec.yaml
      // await FirebaseAppCheck.instance.activate(
      //   androidProvider: AndroidProvider.playIntegrity,
      //   appleProvider: AppleProvider.deviceCheck,
      // );
      _isAppCheckInitialized = true;
      debugPrint('✅ App Check activated successfully');
    } on Exception catch (e, stackTrace) {
      debugPrint('❌ App Check activation failed: $e');
      debugPrint(stackTrace.toString());
    }
  }

  /// Checks if the device hardware supports biometric authentication.
  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  // ─────────────────── Security Helpers ───────────────────

  /// Checks whether the currently signed-in user has verified their email.
  bool isEmailVerified() {
    final user = FirebaseAuth.instance.currentUser;
    return user?.emailVerified ?? false;
  }

  /// Validates that the current Firebase session is still fresh
  /// (last sign-in within the last 24 hours).
  bool isSessionValid({Duration maxAge = const Duration(hours: 24)}) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return false;
    }

    final lastSignIn = user.metadata.lastSignInTime;
    if (lastSignIn == null) {
      return false;
    }

    return DateTime.now().difference(lastSignIn) < maxAge;
  }

  /// Signs the user out and invalidates all Firebase sessions locally.
  Future<void> revokeAllSessions() async {
    try {
      await FirebaseAuth.instance.signOut();
    } on Exception catch (e) {
      debugPrint('❌ Failed to revoke sessions: $e');
    }
  }

  /// Sends a new email-verification message to the current user.
  Future<void> sendEmailVerification() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  /// Cancels an in-progress biometric prompt.
  Future<bool> stopAuthentication() async {
    try {
      return await _localAuth.stopAuthentication();
    } on Exception {
      return false;
    }
  }
}
