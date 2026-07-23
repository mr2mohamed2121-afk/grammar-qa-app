import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';

/// Logger للـ QuestionSeeder
final _logger = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    errorMethodCount: 5,
    lineLength: 50,
    // ❌ كل الـ defaults مش محتاجة:
    // colors: true (default)
    // printEmojis: true (default)
    // dateTimeFormat: DateTimeFormat.none (default)
  ),
);

/// ❌ لا يمكن إنشاء instance — كل الـ methods static
abstract class QuestionSeeder {
  const QuestionSeeder._(); // private constructor

  /// ✅ استخدم parameter بدل FirebaseFirestore.instance المباشر
  static Future<void> seedQuestions({FirebaseFirestore? firestore}) async {
    // ✅ شلت الـ underscore — ده local variable مش private
    final firestoreInstance = firestore ?? FirebaseFirestore.instance;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _logger.w('⚠️ No user logged in — seeding aborted');
      return;
    }

    // Check if admin
    final userDoc = await firestoreInstance.collection('users').doc(user.uid).get();

    if (!userDoc.exists || userDoc.data()?['role'] != 'admin') {
      _logger.e('❌ Admin access required for user: ${user.uid}');
      throw Exception('Admin access required');
    }

    _logger.i('🌱 Starting question seeding...');

    final batch = firestoreInstance.batch();

    // Primary questions (15)
    final primaryQuestions = [
      {
        'question': 'الجملة "الطالب مجتهد" هي جملة:',
        'type': 'multipleChoice',
        'difficulty': 'easy',
        'category': 'nahw',
        'options': ['اسمية', 'فعلية', 'شرطية'],
        'correctAnswerIndex': 0,
        'explanation': 'الجملة الاسمية: تبدأ باسم (المبتدأ) والخبر',
        'level': 'ابتدائي',
        'isActive': true,
      },
      // ... add all 15 primary questions
    ];

    // Prep questions (15)
    final prepQuestions = [
      {
        'question': 'كان وأخواتها ترفع:',
        'type': 'multipleChoice',
        'difficulty': 'medium',
        'category': 'nahw',
        'options': ['المبتدأ', 'الخبر', 'الفاعل'],
        'correctAnswerIndex': 0,
        'explanation': 'كان وأخواتها ترفع المبتدأ (الاسم) وتنصب الخبر',
        'level': 'إعدادي',
        'isActive': true,
      },
      // ... add all 15 prep questions
    ];

    // Secondary questions (15)
    final secondaryQuestions = [
      {
        'question': 'كان وأخواتها تُسمى:',
        'type': 'multipleChoice',
        'difficulty': 'hard',
        'category': 'nahw',
        'options': ['نواسخ', 'أفعال ماضية', 'أفعال مضارعة'],
        'correctAnswerIndex': 0,
        'explanation': 'كان وأخواتها: نواسخ تدخل على الجملة الاسمية',
        'level': 'ثانوي',
        'isActive': true,
      },
      // ... add all 15 secondary questions
    ];

    final allQuestions = [...primaryQuestions, ...prepQuestions, ...secondaryQuestions];

    _logger.i('📦 Preparing ${allQuestions.length} questions for batch write...');

    // Add all questions to batch
    for (final question in allQuestions) {
      final ref = firestoreInstance.collection('questions').doc();
      batch.set(ref, {
        ...question,
        'createdAt': Timestamp.now(),
        'createdBy': user.uid,
        'updatedAt': Timestamp.now(),
        'updatedBy': user.uid,
      });
    }

    await batch.commit();
    _logger.i('✅ ${allQuestions.length} questions seeded successfully!');
  }
}
