import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

/// خدمة البصمة المبسطة
class BiometricService {
  factory BiometricService() => _instance;
  BiometricService._internal();
  static final BiometricService _instance = BiometricService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();

  /// تشغيل المصادقة البيومترية
  Future<bool> authenticate() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'يرجى المصادقة للمتابعة',
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'المصادقة البيومترية',
            cancelButton: 'إلغاء',
          ),
          IOSAuthMessages(
            cancelButton: 'إلغاء',
          ),
        ],
      );
    } on Exception {
      return false;
    }
  }

  /// التحقق من وجود بصمة/وجه مسجلة
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } on Exception {
      return false;
    }
  }

  /// التحقق من دعم الجهاز للبيومترية
  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }
}
