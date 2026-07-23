import 'package:equatable/equatable.dart';

enum DifficultyLevel {
  easy,
  medium,
  hard,
}

/// Base Question Entity (Domain Layer)
/// Contains only core business logic, no implementation details
class QuestionEntity extends Equatable {
  const QuestionEntity({
    required this.id,
    required this.questionText,
    required this.type,
    required this.difficulty,
    required this.category,
    required this.options,
    required this.correctAnswerIndex,
    required this.createdAt,
    this.explanation,
    this.imageUrl,
    this.isActive = true,
  });

  final String id;
  final String questionText;
  final QuestionType type;
  final DifficultyLevel difficulty;
  final String category;
  final String? explanation;
  final List<String> options;
  final int correctAnswerIndex;
  final String? imageUrl;
  final DateTime createdAt;
  final bool isActive;

  @override
  List<Object?> get props => [
        id,
        questionText,
        type,
        difficulty,
        category,
        explanation,
        options,
        correctAnswerIndex,
        imageUrl,
        createdAt,
        isActive,
      ];
}

enum QuestionType {
  multipleChoice,
  trueFalse,
  fillInBlank,
  matching,
}
