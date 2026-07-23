import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/utils/app_colors.dart';

/// 📖 أزرار اختيار الصف الدراسي
///
/// يعرض أزرار الصفوف حسب المرحلة المختارة
/// - ابتدائي: 1-6
/// - إعدادي: 1-3
/// - ثانوي: 1-3
class GradeSelector extends StatelessWidget {
  const GradeSelector({
    required this.selectedLevel,
    required this.selectedGrade,
    required this.onGradeChanged,
    super.key,
  });
  final String selectedLevel;
  final int selectedGrade;
  final ValueChanged<int> onGradeChanged;

  /// الصفوف المتاحة لكل مرحلة
  List<int> get _grades {
    switch (selectedLevel) {
      case 'ابتدائي':
        return const [1, 2, 3, 4, 5, 6];
      case 'إعدادي':
      case 'ثانوي':
        return const [1, 2, 3];
      default:
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final grades = _grades;
    if (grades.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.surface,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: grades.map((grade) {
            final isSelected = selectedGrade == grade;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('الصف $grade'),
                selected: isSelected,
                onSelected: (_) => onGradeChanged(grade),
                selectedColor: AppColors.gold,
                backgroundColor: Colors.grey[800],
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
