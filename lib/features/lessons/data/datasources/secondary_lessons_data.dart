import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';

/// 📚 بيانات الدروس - المرحلة الثانوية (الصفوف 1-3)
class SecondaryLessonsData {
  SecondaryLessonsData._();

  static const Map<int, List<LessonEntity>> allLessons = {
    1: _grade1,
    2: _grade2,
    3: _grade3,
  };

  // ─── الصف الأول الثانوي ───
  static const List<LessonEntity> _grade1 = [
    LessonEntity(
      id: '3-1-1',
      title: 'المصادر',
      content: 'أنواع المصادر: صريحة، مؤولة، ميمية.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q3-1-1',
    ),
    LessonEntity(
      id: '3-1-2',
      title: 'أسماء الزمان والمكان',
      content: 'اسم زمان: مدرسة، اسم مكان: مسجد.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q3-1-2',
    ),
    LessonEntity(
      id: '3-1-3',
      title: 'صيغ المبالغة',
      content: 'فَعّال، فَعول، فَعِل، مِفعال.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q3-1-3',
    ),
  ];

  // ─── الصف الثاني الثانوي ───
  static const List<LessonEntity> _grade2 = [
    LessonEntity(
      id: '3-2-1',
      title: 'الاستعارة',
      content: 'إبراز المعنى المجازي بلفظ حقيقي.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q3-2-1',
    ),
    LessonEntity(
      id: '3-2-2',
      title: 'الكناية',
      content: 'إطلاق لفظ على ما يقارنه لدلالة على معنى مجازي.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q3-2-2',
    ),
    LessonEntity(
      id: '3-2-3',
      title: 'المجاز المرسل',
      content: 'نسبة الشيء إلى غيره لعلاقة ليست مشابهة.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q3-2-3',
    ),
  ];

  // ─── الصف الثالث الثانوي ───
  static const List<LessonEntity> _grade3 = [
    LessonEntity(
      id: '3-3-1',
      title: 'البلاغة في القرآن',
      content: 'إعجاز القرآن البلاغي.',
      videoUrl: '',
      duration: 25,
      points: 25,
      quizId: 'q3-3-1',
    ),
    LessonEntity(
      id: '3-3-2',
      title: 'البديع',
      content: 'الجناس، الطباق، السجع، المقابلة...',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q3-3-2',
    ),
    LessonEntity(
      id: '3-3-3',
      title: 'الأساليب البلاغية',
      content: 'التشبيه، الاستعارة، الكناية، المجاز...',
      videoUrl: '',
      duration: 25,
      points: 25,
      quizId: 'q3-3-3',
    ),
  ];
}
