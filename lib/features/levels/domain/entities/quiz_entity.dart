import 'package:equatable/equatable.dart';
import 'package:grammar_qa_app/features/questions/domain/entities/question_entity.dart';

class QuizEntity extends Equatable {

  const QuizEntity({
    required this.id,
    required this.title,
    required this.questions,
    this.userScore,
    this.isPassed,
  });
  final String id;
  final String title;
  final List<QuestionEntity> questions;
  final int? userScore;
  final bool? isPassed;

  QuizEntity copyWith({
    String? id,
    String? title,
    List<QuestionEntity>? questions,
    int? userScore,
    bool? isPassed,
  }) => QuizEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      questions: questions ?? this.questions,
      userScore: userScore ?? this.userScore,
      isPassed: isPassed ?? this.isPassed,
    );

  @override
  List<Object?> get props => [id, title, questions, userScore, isPassed];
}
