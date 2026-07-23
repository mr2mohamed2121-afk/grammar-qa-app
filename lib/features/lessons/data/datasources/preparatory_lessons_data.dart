import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';

/// 📚 بيانات الدروس - المرحلة الإعدادية (الصفوف 1-3)
class PreparatoryLessonsData {
  PreparatoryLessonsData._();

  static const Map<int, List<LessonEntity>> allLessons = {
    1: _grade1,
    2: _grade2,
    3: _grade3,
  };

  // ─── الصف الأول الإعدادي ───
  static const List<LessonEntity> _grade1 = [
    LessonEntity(
      id: '2-1-1',
      title: 'المبني والمعرب',
      content: 'المبني: ما لا يتغير في أواخره. المعرب: ما يتغير.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q2-1-1',
    ),
    LessonEntity(
      id: '2-1-2',
      title: 'النواسخ',
      content: 'نواسخ الفعل: كان وأخواتها.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q2-1-2',
    ),
    LessonEntity(
      id: '2-1-3',
      title: 'العوامل الداخلة على الجملة',
      content: 'ظننت، علمت، ألفيت، وجدت...',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q2-1-3',
    ),
  ];

  // ─── الصف الثاني الإعدادي ───
  static const List<LessonEntity> _grade2 = [
    LessonEntity(
      id: '2-2-1',
      title: 'إعراب الفعل المضارع',
      content: 'يرفع بالثبوت، ينصب بالنون، يجزم بحذف النون.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q2-2-1',
    ),
    LessonEntity(
      id: '2-2-2',
      title: 'إعراب المثنى والجمع',
      content: 'المثنى: يرفع بالألف، ينصب ويجزم بالياء.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q2-2-2',
    ),
    LessonEntity(
      id: '2-2-3',
      title: 'إعراب الممنوع من الصرف',
      content: 'يُرفع بالضمة، ويُنصب ويُجر بالفتحة.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q2-2-3',
    ),
  ];

  // ─── الصف الثالث الإعدادي ───
  static const List<LessonEntity> _grade3 = [
    LessonEntity(
      id: '2-3-1',
      title: 'الإعراب التقديري',
      content: 'ما لا يظهر إعرابه لمانع لغوي أو عرفي.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q2-3-1',
    ),
    LessonEntity(
      id: '2-3-2',
      title: 'الإعراب بالحروف',
      content: 'حروف الجر تجر، حروف النصب تنصب.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q2-3-2',
    ),
    LessonEntity(
      id: '2-3-3',
      title: 'التقديم والتأخير',
      content: 'تقديم الخبر على المبتدأ، تقديم المفعول به.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q2-3-3',
    ),
  ];
}
