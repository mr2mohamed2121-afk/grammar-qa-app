import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';

/// 📚 بيانات الدروس - المرحلة الابتدائية (الصفوف 1-6)
class PrimaryLessonsData {
  PrimaryLessonsData._();

  static const Map<int, List<LessonEntity>> allLessons = {
    1: _grade1,
    2: _grade2,
    3: _grade3,
    4: _grade4,
    5: _grade5,
    6: _grade6,
  };

  // ─── الصف الأول الابتدائي ───
  static const List<LessonEntity> _grade1 = [
    LessonEntity(
      id: '1-1-1',
      title: 'المعرفة والنكرة',
      content: 'الاسم إما معرفة (بأل) أو نكرة (من غير أل).',
      detailedContent: '''
📖 التعريف:
الاسم في اللغة العربية ينقسم إلى قسمين: المعرفة والنكرة.

🟢 المعرفة:
هو الاسم الذي يدل على معين بعينه، ويكون بألف ولام.
• مثال: الكتاب، القلم، المدرسة

🔵 النكرة:
هو الاسم الذي يدل على شيء مجهول، ويكون من غير ألف ولام.
• مثال: كتاب، قلم، مدرسة

✅ الفرق بينهما:
• المعرفة: الكتاب (معين)
• النكرة: كتاب (غير معين)

📝 تمرين:
حدد المعرفة والنكرة في الجمل التالية:
1. قرأ الطالب الدرس.
2. جاء رجل إلى المسجد.
''',
      videoUrl: '',
      duration: 10,
      points: 10,
      quizId: 'q1-1-1',
    ),
    LessonEntity(
      id: '1-1-2',
      title: 'المفرد والمثنى والجمع',
      content: 'المفرد: كتاب واحد، المثنى: كتابان، الجمع: كتب.',
      videoUrl: '',
      duration: 12,
      points: 10,
      quizId: 'q1-1-2',
    ),
    LessonEntity(
      id: '1-1-3',
      title: 'المذكر والمؤنث',
      content:
          'المذكر: ولد، المؤنث: بنت. المؤنث يُعرف بالتاء المربوطة أو الألف المقصورة.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-1-3',
    ),
  ];

  // ─── الصف الثاني الابتدائي ───
  static const List<LessonEntity> _grade2 = [
    LessonEntity(
      id: '1-2-1',
      title: 'الفعل الماضي',
      content: 'الفعل الماضي: فعل وقع في الزمن الماضي.',
      videoUrl: '',
      duration: 10,
      points: 10,
      quizId: 'q1-2-1',
    ),
    LessonEntity(
      id: '1-2-2',
      title: 'الفعل المضارع',
      content: 'الفعل المضارع: فعل يدل على الحاضر والمستقبل.',
      videoUrl: '',
      duration: 12,
      points: 10,
      quizId: 'q1-2-2',
    ),
    LessonEntity(
      id: '1-2-3',
      title: 'الفعل الأمر',
      content: 'الفعل الأمر: فعل يطلب فعلاً في المستقبل.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-2-3',
    ),
  ];

  // ─── الصف الثالث الابتدائي ───
  static const List<LessonEntity> _grade3 = [
    LessonEntity(
      id: '1-3-1',
      title: 'المرفوعات',
      content: 'الأسماء المرفوعة: الفاعل، نائب الفاعل، المبتدأ، الخبر...',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q1-3-1',
    ),
    LessonEntity(
      id: '1-3-2',
      title: 'المنصوبات',
      content: 'الأسماء المنصوبة: المفعول به، المفعول المطلق...',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q1-3-2',
    ),
    LessonEntity(
      id: '1-3-3',
      title: 'المجرورات',
      content: 'الأسماء المجرورة: اسم مجرور بحرف الجر...',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q1-3-3',
    ),
  ];

  // ─── الصف الرابع الابتدائي ───
  static const List<LessonEntity> _grade4 = [
    LessonEntity(
      id: '1-4-1',
      title: 'الإضافة',
      content: 'الإضافة: إضافة اسم لاسم آخر للتخصيص.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-4-1',
    ),
    LessonEntity(
      id: '1-4-2',
      title: 'التوابع',
      content: 'التوابع: النعت، العطف، التوكيد، البدل.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-4-2',
    ),
    LessonEntity(
      id: '1-4-3',
      title: 'النداء',
      content: 'النداء: يا + المنادى.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-4-3',
    ),
  ];

  // ─── الصف الخامس الابتدائي ───
  static const List<LessonEntity> _grade5 = [
    LessonEntity(
      id: '1-5-1',
      title: 'الاستفهام',
      content: 'أدوات الاستفهام: هل، من، ما، متى، أين، كيف...',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-5-1',
    ),
    LessonEntity(
      id: '1-5-2',
      title: 'النفي',
      content: 'أدوات النفي: لا، ما، لم، لن، ليس.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-5-2',
    ),
    LessonEntity(
      id: '1-5-3',
      title: 'الشرط',
      content: 'أدوات الشرط: إن، لو، إذا، لولا، لوما.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-5-3',
    ),
  ];

  // ─── الصف السادس الابتدائي ───
  static const List<LessonEntity> _grade6 = [
    LessonEntity(
      id: '1-6-1',
      title: 'الإعراب',
      content: 'الإعراب: تغيير أواخر الكلمات حسب موقعها.',
      videoUrl: '',
      duration: 20,
      points: 20,
      quizId: 'q1-6-1',
    ),
    LessonEntity(
      id: '1-6-2',
      title: 'الإمالة',
      content: 'الإمالة: ميل الصوت نحو الفتحة عند النطق بحرف الياء.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-6-2',
    ),
    LessonEntity(
      id: '1-6-3',
      title: 'التقليب',
      content: 'التقليب: تقليب اللسان عند النطق بحرف الراء.',
      videoUrl: '',
      duration: 15,
      points: 15,
      quizId: 'q1-6-3',
    ),
  ];
}
