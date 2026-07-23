import 'package:dartz/dartz.dart';
import 'package:grammar_qa_app/core/errors/failures.dart';
import 'package:grammar_qa_app/features/questions/domain/entities/question_entity.dart';
import 'package:grammar_qa_app/features/quiz/domain/entities/quiz_result_entity.dart';

abstract class QuizRepositoryInterface {
  Future<Either<Failure, List<Map<String, dynamic>>>> getCategories();
  Future<Either<Failure, QuestionEntity?>> getQuestion(String questionId);
  Future<Either<Failure, List<QuestionEntity>>> getQuestions({
    String? category,
    DifficultyLevel? difficulty,
    int limit = 50,
  });
  Future<Either<Failure, List<QuizResultEntity>>> getUserQuizResults(
    String userId, {
    int limit = 50,
  });
  Future<Either<Failure, void>> saveQuizResult(QuizResultEntity result);
}
