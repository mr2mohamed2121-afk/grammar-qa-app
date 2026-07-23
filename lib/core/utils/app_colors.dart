import 'package:flutter/material.dart';

/// 🎨 ألوان تطبيق "أستاذ النحو العربي"
///
/// جميع الألوان موحدة في مكان واحد لتسهيل:
/// - تغيير الثيم
/// - الصيانة
/// - التوافق بين الشاشات
class AppColors {
  AppColors._();

  // ─── الخلفيات ───
  static const Color background = Color(0xFF0A0A1A);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color surfaceLight = Color(0xFF2A2A2A);
  static const Color appBarBg = Color(0xFF0D0D0D);
  static const Color cardBg = Color(0xFF1A1A1A);

  // ─── الذهبي (اللون الرئيسي) ───
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF4E4BC);
  static const Color goldDark = Color(0xFF8B6914);
  static const Color goldMuted = Color(0xFFD4AF37);

  // ─── النصوص ───
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textMuted = Colors.white54;
  static const Color textDark = Colors.black;

  // ─── المراحل الدراسية ───
  static const Color primary = Colors.green;
  static const Color primaryDark = Color(0xFF2E7D32); // ✅ ADDED: أخضر داكن
  static const Color preparatory = Colors.orange;
  static const Color secondary = Colors.red;

  // ─── الحالات ───
  static const Color success = Colors.green;
  static const Color error = Colors.red;
  static const Color warning = Colors.orange;
  static const Color info = Colors.blue;

  // ─── الحدود والظلال ───
  static Color borderGold = gold.withValues(alpha: 0.3);
  static Color borderMuted = Colors.white.withValues(alpha: 0.1);
  static Color shadowGold = gold.withValues(alpha: 0.2);

  // ─── دوال مساعدة ───

  /// لون المرحلة الدراسية
  static Color getLevelColor(String level) {
    switch (level) {
      case 'ابتدائي':
        return primary;
      case 'إعدادي':
        return preparatory;
      case 'ثانوي':
        return secondary;
      default:
        return gold;
    }
  }

  /// لون مع شفافية
  static Color withOpacity(Color color, double opacity) => color.withValues(alpha: opacity);
}
