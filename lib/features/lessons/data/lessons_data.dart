import 'package:grammar_qa_app/features/lessons/data/datasources/preparatory_lessons_data.dart';
import 'package:grammar_qa_app/features/lessons/data/datasources/primary_lessons_data.dart';
import 'package:grammar_qa_app/features/lessons/data/datasources/secondary_lessons_data.dart';
import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';

/// 📚 بيانات الدروس المنظمة حسب المرحلة والصف
///
/// تم تقسيم الدروس على 3 ملفات منفصلة:
/// - [PrimaryLessonsData] : المرحلة الابتدائية (صفوف 1-6)
/// - [PreparatoryLessonsData] : المرحلة الإعدادية (صفوف 1-3)
/// - [SecondaryLessonsData] : المرحلة الثانوية (صفوف 1-3)
///
/// هذا الملف هو Aggregator يجمع كل المراحل ويوفر واجهة موحدة للوصول للدروس.
class LessonsData {
  LessonsData._();

  static const Map<String, Map<int, List<LessonEntity>>> allLessons = {
    'ابتدائي': PrimaryLessonsData.allLessons,
    'إعدادي': PreparatoryLessonsData.allLessons,
    'ثانوي': SecondaryLessonsData.allLessons,
  };

  // ─── دوال مساعدة ───

  static List<LessonEntity> getLessons(String level, int grade) => allLessons[level]?[grade] ?? const [];

  static int getLessonsCount(String level, int grade) => allLessons[level]?[grade]?.length ?? 0;

  static int getTotalPoints(String level, int grade) {
    final lessons = allLessons[level]?[grade] ?? const [];
    return lessons.fold<int>(0, (sum, l) => sum + l.points);
  }

  static int getTotalDuration(String level, int grade) {
    final lessons = allLessons[level]?[grade] ?? const [];
    return lessons.fold<int>(0, (sum, l) => sum + l.duration);
  }

  static List<int> getGradesForLevel(String level) {
    switch (level) {
      case 'ابتدائي':
        return const [1, 2, 3, 4, 5, 6];
      case 'إعدادي':
      case 'ثانوي':
        return const [1, 2, 3];
      default:
        return const [];
    }
  }

  static List<String> get levels => const ['ابتدائي', 'إعدادي', 'ثانوي'];
}
