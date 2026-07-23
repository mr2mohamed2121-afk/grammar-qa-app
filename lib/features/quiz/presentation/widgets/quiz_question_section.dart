import 'package:flutter/material.dart';
import 'package:grammar_qa_app/features/questions/data/models/question_models.dart'; // ✅ استخدام الموديل الموحد

/// ❓ Widget عرضي لبطاقة السؤال.
class QuizQuestion extends StatelessWidget {
  const QuizQuestion({required this.question, super.key});
  final QuestionModel question;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3)),
    ),
    child: Text(
      question.questionText, // ✅ FIXED: was question.question
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Cairo'),
      textAlign: TextAlign.center,
    ),
  );
}
