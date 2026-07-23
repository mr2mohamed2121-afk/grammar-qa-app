import 'package:equatable/equatable.dart';

class QuizResultEntity extends Equatable {
  const QuizResultEntity({
    required this.id,
    required this.userId,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    required this.category,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.accuracy = 0.0,
    this.timeTaken = 0,
    this.grade,
  });

  final String id;
  final String userId;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;
  final String category;
  final int correctAnswers;
  final int wrongAnswers;
  final double accuracy;
  final int timeTaken;
  final String? grade;

  @override
  List<Object?> get props => [
    id,
    userId,
    score,
    totalQuestions,
    completedAt,
    category,
    correctAnswers,
    wrongAnswers,
    accuracy,
    timeTaken,
    grade,
  ];
}
