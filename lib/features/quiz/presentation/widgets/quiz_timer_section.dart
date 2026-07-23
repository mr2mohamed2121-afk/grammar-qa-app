import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/core/theme/bloc/theme_bloc.dart';

/// ⏱️ Widget عرضي للمؤقت.
///
/// يستقبل الوقت المتبقي فقط ويترك إدارة الـ Timer للشاشة الأم (QuizScreen).
/// هذا يمنع تضارب المؤقتات ويسهل اختبار الواجهة.
class QuizTimer extends StatelessWidget {

  const QuizTimer({
    required this.remainingSeconds, super.key,
    this.isLow = false,
  });
  final int remainingSeconds;
  final bool isLow;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeBloc>().state.isDarkMode;
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;

    final activeColor = isLow
        ? Colors.red
        : isDark
            ? const Color(0xFFD4AF37)
            : const Color(0xFF1E3A5F);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: activeColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: activeColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, color: activeColor, size: 18),
          const SizedBox(width: 8),
          Text(
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: TextStyle(
              color: activeColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }
}
