import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/utils/app_colors.dart';
import 'package:grammar_qa_app/features/lessons/data/lessons_data.dart';
import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';
import 'package:grammar_qa_app/features/lessons/presentation/widgets/grade_selector.dart';
import 'package:grammar_qa_app/features/lessons/presentation/widgets/lesson_card.dart';
import 'package:grammar_qa_app/features/lessons/presentation/widgets/level_selector.dart';

/// 📚 شاشة الدروس
///
/// تعرض قائمة الدروس حسب المرحلة والصف المختارين
/// - تستخدم [LessonsData] للحصول على البيانات
/// - تستخدم [LevelSelector] لاختيار المرحلة
/// - تستخدم [GradeSelector] لاختيار الصف
/// - تستخدم [LessonCard] لعرض كل درس
class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  String _selectedLevel = 'ابتدائي';
  int _selectedGrade = 1;

  @override
  Widget build(BuildContext context) {
    final lessons = LessonsData.getLessons(_selectedLevel, _selectedGrade);
    final levelColor = AppColors.getLevelColor(_selectedLevel);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'الدروس',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.appBarBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.gold),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // ✅ اختيار المرحلة
          LevelSelector(
            selectedLevel: _selectedLevel,
            onLevelChanged: _onLevelChanged,
          ),

          // ✅ اختيار الصف
          GradeSelector(
            selectedLevel: _selectedLevel,
            selectedGrade: _selectedGrade,
            onGradeChanged: _onGradeChanged,
          ),

          // ✅ قائمة الدروس
          Expanded(
            child: lessons.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: lessons.length,
                    itemBuilder: (context, index) {
                      final lesson = lessons[index];
                      return LessonCard(
                        lesson: lesson,
                        levelColor: levelColor,
                        onTap: () => _navigateToDetail(lesson),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// 📝 حالة عدم وجود دروس
  Widget _buildEmptyState() => Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 64,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد دروس متاحة',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
        ],
      ),
    );

  /// الانتقال لشاشة تفاصيل الدرس
  void _navigateToDetail(LessonEntity lesson) {
    final levelColor = AppColors.getLevelColor(_selectedLevel);

    Navigator.pushNamed(
      context,
      '/lesson-detail',
      arguments: {
        'lesson': lesson,
        'levelColor': levelColor,
      },
    );
  }

  /// تغيير الصف
  void _onGradeChanged(int grade) {
    setState(() {
      _selectedGrade = grade;
    });
  }

  /// تغيير المرحلة وإعادة تعيين الصف للأول
  void _onLevelChanged(String level) {
    setState(() {
      _selectedLevel = level;
      _selectedGrade = 1;
    });
  }
}
