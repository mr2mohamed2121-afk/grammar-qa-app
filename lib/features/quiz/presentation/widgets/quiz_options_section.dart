import 'package:flutter/material.dart';
import 'package:grammar_qa_app/features/questions/data/models/question_models.dart'; // ✅ استخدام الموديل الموحد

/// ✅ Widget عرضي لخيارات الإجابة.
class QuizOptions extends StatelessWidget {
  const QuizOptions({
    required this.question,
    required this.onOptionSelected,
    super.key,
    this.selectedAnswer,
    this.answered = false,
  });
  final QuestionModel question;
  final int? selectedAnswer;
  final bool answered;
  final void Function(int) onOptionSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: List.generate(
      question.options.length,
      (index) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _buildAnswerButton(context, index)),
    ),
  );

  Widget _buildAnswerButton(BuildContext context, int index) {
    final isCorrect = index == question.correctAnswer;
    final isSelected = selectedAnswer == index;

    late final Color buttonColor;
    late final Color borderColor;
    const textColor = Colors.white;

    if (!answered) {
      buttonColor = Colors.white.withValues(alpha: 0.05);
      borderColor = Colors.white.withValues(alpha: 0.1);
    } else if (isCorrect) {
      buttonColor = Colors.green.withValues(alpha: 0.2);
      borderColor = Colors.green;
    } else if (isSelected && !isCorrect) {
      buttonColor = Colors.red.withValues(alpha: 0.2);
      borderColor = Colors.red;
    } else {
      buttonColor = Colors.white.withValues(alpha: 0.05);
      borderColor = Colors.white.withValues(alpha: 0.1);
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: answered ? null : () => onOptionSelected(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: textColor,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
          disabledBackgroundColor: buttonColor,
          disabledForegroundColor: textColor,
          elevation: 0,
        ),
        child: Row(
          children: [
            if (answered) ...[
              Icon(
                isCorrect ? Icons.check_circle : (isSelected ? Icons.cancel : null),
                color: isCorrect ? Colors.green : Colors.red,
                size: 20,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                question.options[index],
                style: const TextStyle(fontSize: 16, fontFamily: 'Cairo'),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
