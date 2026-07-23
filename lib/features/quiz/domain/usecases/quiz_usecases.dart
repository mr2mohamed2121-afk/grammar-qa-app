import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:grammar_qa_app/core/errors/failures.dart';
import 'package:grammar_qa_app/core/usecases/usecase.dart';
import 'package:injectable/injectable.dart';

enum DifficultyLevel {
  easy,
  medium,
  hard,
}

class GetQuestionsParams extends Equatable {
  const GetQuestionsParams({this.category, this.difficulty, this.limit = 50});
  final String? category;
  final DifficultyLevel? difficulty;
  final int limit;

  @override
  List<Object?> get props => [category, difficulty, limit];
}

@injectable
class GetQuestionsUseCase implements UseCase<Either<Failure, List<Question>>, GetQuestionsParams> {
  GetQuestionsUseCase(this._repository);
  final QuizRepositoryInterface _repository;

  @override
  Future<Either<Failure, List<Question>>> call(
    GetQuestionsParams params,
  ) async =>
      _repository.getQuestions(
        category: params.category,
        difficulty: params.difficulty,
        limit: params.limit,
      );
}

class GetQuizHistoryParams extends Equatable {
  const GetQuizHistoryParams({required this.userId, this.limit = 50});
  final String userId;
  final int limit;

  @override
  List<Object?> get props => [userId, limit];
}

@injectable
class GetQuizHistoryUseCase implements UseCase<Either<Failure, List<QuizResult>>, GetQuizHistoryParams> {
  GetQuizHistoryUseCase(this._repository);
  final QuizRepositoryInterface _repository;

  @override
  Future<Either<Failure, List<QuizResult>>> call(
    GetQuizHistoryParams params,
  ) async =>
      _repository.getUserQuizResults(
        params.userId,
        limit: params.limit,
      );
}

// Local lightweight Question entity to avoid missing import during quick edits.
// Replace with the real entity import when available.
class Question extends Equatable {
  const Question();

  @override
  List<Object?> get props => [];
}

// Define repository interface locally to avoid import issues. The real
// implementation should implement this interface.
abstract class QuizRepositoryInterface {
  Future<Either<Failure, List<Question>>> getQuestions({
    String? category,
    DifficultyLevel? difficulty,
    int limit = 50,
  });

  Future<Either<Failure, List<QuizResult>>> getUserQuizResults(
    String userId, {
    int limit = 50,
  });

  Future<Either<Failure, void>> saveQuizResult(QuizResult result);
}

class QuizResult extends Equatable {
  const QuizResult();

  @override
  List<Object?> get props => [];
}

class SubmitQuizParams extends Equatable {
  const SubmitQuizParams({required this.result});
  final QuizResult result;

  @override
  List<Object?> get props => [result];
}

@injectable
class SubmitQuizUseCase implements UseCase<Either<Failure, void>, SubmitQuizParams> {
  SubmitQuizUseCase(this._repository);
  final QuizRepositoryInterface _repository;

  @override
  Future<Either<Failure, void>> call(SubmitQuizParams params) async => _repository.saveQuizResult(params.result);
}
