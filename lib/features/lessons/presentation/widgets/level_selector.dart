import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/utils/app_colors.dart';

/// 🎓 أزرار اختيار المرحلة الدراسية
///
/// يعرض: ابتدائي | إعدادي | ثانوي
/// مع تمييز المرحلة المختارة باللون
class LevelSelector extends StatelessWidget {
  const LevelSelector({
    required this.selectedLevel,
    required this.onLevelChanged,
    super.key,
  });
  static const List<String> _levels = ['ابتدائي', 'إعدادي', 'ثانوي'];
  final String selectedLevel;

  final ValueChanged<String> onLevelChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        color: AppColors.surface,
        child: Row(
          children: _levels
              .map(
                (level) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: level != 'ثانوي' ? 8 : 0,
                    ),
                    child: _LevelButton(
                      level: level,
                      isSelected: selectedLevel == level,
                      onTap: () => onLevelChanged(level),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      );
}

class _LevelButton extends StatelessWidget {
  const _LevelButton({
    required this.level,
    required this.isSelected,
    required this.onTap,
  });
  final String level;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getLevelColor(level);

    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? color : Colors.grey[800],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: isSelected ? 4 : 0,
      ),
      child: Text(
        level,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}
