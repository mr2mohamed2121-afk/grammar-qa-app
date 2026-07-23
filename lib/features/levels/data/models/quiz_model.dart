import 'package:grammar_qa_app/features/levels/domain/entities/quiz_entity.dart';
import 'package:grammar_qa_app/features/questions/data/models/question_models.dart';

class QuizModel extends QuizEntity {
  const QuizModel({
    required super.id,
    required super.title,
    required super.questions,
    super.userScore,
    super.isPassed,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) => QuizModel(
        id: json['id'] as String,
        title: json['title'] as String,
        questions:
            (json['questions'] as List<dynamic>).map((e) => QuestionModel.fromJson(e as Map<String, dynamic>)).toList(),
        userScore: json['user_score'] as int?,
        isPassed: json['is_passed'] as bool?,
      );

  QuizModel copyWithModel({
    String? id,
    String? title,
    List<QuestionModel>? questions,
    int? userScore,
    bool? isPassed,
  }) =>
      QuizModel(
        id: id ?? this.id,
        title: title ?? this.title,
        questions: questions ?? this.questions.cast<QuestionModel>(),
        userScore: userScore ?? this.userScore,
        isPassed: isPassed ?? this.isPassed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'questions': questions.map((e) => (e as QuestionModel).toJson()).toList(),
        'user_score': userScore,
        'is_passed': isPassed,
      };
}
