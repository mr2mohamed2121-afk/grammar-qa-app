import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:grammar_qa_app/core/services/firestore_service.dart';
import 'package:grammar_qa_app/features/leaderboard/services/leaderboard_service.dart';
import 'package:grammar_qa_app/features/questions/data/models/question_models.dart';
import 'package:grammar_qa_app/features/quiz/models/quiz_result_model.dart';

class AnswerQuestion extends QuizEvent {
  const AnswerQuestion({required this.questionIndex, required this.selectedAnswer});
  final int questionIndex;
  final int selectedAnswer;

  @override
  List<Object?> get props => [questionIndex, selectedAnswer];
}

class GoToQuestion extends QuizEvent {
  const GoToQuestion(this.questionIndex);
  final int questionIndex;

  @override
  List<Object?> get props => [questionIndex];
}

class LoadQuestions extends QuizEvent {
  const LoadQuestions({this.category, this.difficulty, this.limit});
  final String? category;
  final String? difficulty;
  final int? limit;

  @override
  List<Object?> get props => [category, difficulty, limit];
}

// ==================== BLoC ====================
class QuizBloc extends Bloc<QuizEvent, QuizState> {
  QuizBloc({required FirestoreService firestoreService}) : _firestoreService = firestoreService, super(QuizInitial()) {
    on<LoadQuestions>(_onLoadQuestions);
    on<AnswerQuestion>(_onAnswerQuestion);
    on<GoToQuestion>(_onGoToQuestion);
    on<SubmitQuiz>(_onSubmitQuiz);
    on<ResetQuiz>(_onResetQuiz);
  }
  final FirestoreService _firestoreService;

  void _onAnswerQuestion(AnswerQuestion event, Emitter<QuizState> emit) {
    if (state is QuizLoaded) {
      final currentState = state as QuizLoaded;
      final newAnswers = Map<int, int>.from(currentState.answers);
      newAnswers[event.questionIndex] = event.selectedAnswer;

      if (currentState.isLastQuestion) {
        emit(currentState.copyWith(answers: newAnswers));
      } else {
        emit(currentState.copyWith(answers: newAnswers, currentQuestionIndex: currentState.currentQuestionIndex + 1));
      }
    }
  }

  void _onGoToQuestion(GoToQuestion event, Emitter<QuizState> emit) {
    if (state is QuizLoaded) {
      final currentState = state as QuizLoaded;
      if (event.questionIndex >= 0 && event.questionIndex < currentState.questions.length) {
        emit(currentState.copyWith(currentQuestionIndex: event.questionIndex));
      }
    }
  }

  Future<void> _onLoadQuestions(LoadQuestions event, Emitter<QuizState> emit) async {
    emit(QuizLoading());
    try {
      final questions = await _firestoreService.getQuestions(limit: event.limit ?? 5);
      emit(QuizLoaded(questions: questions, answers: const {}));
    } on Exception catch (e) {
      emit(QuizError('فشل تحميل الأسئلة: $e'));
    }
  }

  void _onResetQuiz(ResetQuiz event, Emitter<QuizState> emit) {
    emit(QuizInitial());
  }

  Future<void> _onSubmitQuiz(SubmitQuiz event, Emitter<QuizState> emit) async {
    if (state is QuizLoaded) {
      final currentState = state as QuizLoaded;
      final score = currentState.score;
      final total = currentState.questions.length;
      final percentage = total > 0 ? (score / total) * 100 : 0;

      String message;
      if (percentage >= 90) {
        message = '🎉 ممتاز! أداء رائع!';
      } else if (percentage >= 70) {
        message = '👏 جيد جداً! استمر!';
      } else if (percentage >= 50) {
        message = '💪 مقبول، تحتاج لمزيد من التدريب';
      } else {
        message = '📚 استمر في التعلم، ستتحسن!';
      }

      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          // بناء قائمة الإجابات
          final answersList = currentState.answers.entries.map((entry) {
            final question = currentState.questions[entry.key];
            return QuestionAnswerModel(
              questionId: question.id,
              selectedAnswer: entry.value,
              // ✅ FIXED: Use correctAnswerIndex (int) instead of correctAnswer (String)
              isCorrect: question.correctAnswerIndex == entry.value,
              timeSpent: 0, // يمكن إضافة timer لاحقاً
            );
          }).toList();

          final result = QuizResultModel(
            id: '${user.uid}_${DateTime.now().millisecondsSinceEpoch}',
            userId: user.uid,
            category: currentState.questions.isNotEmpty ? currentState.questions.first.category : 'عام',
            totalQuestions: total,
            correctAnswers: score,
            score: score,
            completedAt: DateTime.now(),
            answers: answersList,
          );

          await _firestoreService.saveQuizResult(result);
          await _firestoreService.updateLeaderboard(user.uid, user.displayName ?? user.email ?? 'User', score);
          await _firestoreService.updateUserScore(user.uid, score);

          try {
            final leaderboardService = GetIt.instance<LeaderboardService>();
            await leaderboardService.updateUserScore(score, total);
          } on Exception catch (e, stack) {
            debugPrint('Leaderboard update error: $e');
            debugPrint(stack.toString());
          }
        }
      } on Exception catch (e, stack) {
        debugPrint('Error saving quiz result: $e');
        debugPrint(stack.toString());
      }

      emit(QuizCompleted(score: score, totalQuestions: total, percentage: percentage.toDouble(), message: message));
    }
  }
}

class QuizCompleted extends QuizState {
  const QuizCompleted({
    required this.score,
    required this.totalQuestions,
    required this.percentage,
    required this.message,
  });
  final int score;
  final int totalQuestions;
  final double percentage;
  final String message;

  @override
  List<Object?> get props => [score, totalQuestions, percentage, message];
}

class QuizError extends QuizState {
  const QuizError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

// ==================== EVENTS ====================
abstract class QuizEvent extends Equatable {
  const QuizEvent();
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}

class QuizLoaded extends QuizState {
  const QuizLoaded({required this.questions, required this.answers, this.currentQuestionIndex = 0});
  final List<QuestionModel> questions;
  final Map<int, int> answers;
  final int currentQuestionIndex;

  bool get hasAnsweredCurrent => answers.containsKey(currentQuestionIndex);
  bool get isFirstQuestion => currentQuestionIndex == 0;
  bool get isLastQuestion => currentQuestionIndex >= questions.length - 1;

  @override
  List<Object?> get props => [questions, answers, currentQuestionIndex];

  int get score {
    var total = 0;
    answers.forEach((index, answer) {
      // ✅ FIXED: Use correctAnswerIndex (int) instead of correctAnswer (String)
      if (index < questions.length && questions[index].correctAnswerIndex == answer) {
        total++;
      }
    });
    return total;
  }

  QuizLoaded copyWith({List<QuestionModel>? questions, Map<int, int>? answers, int? currentQuestionIndex}) =>
      QuizLoaded(
        questions: questions ?? this.questions,
        answers: answers ?? this.answers,
        currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      );
}

class QuizLoading extends QuizState {}

// ==================== STATES ====================
abstract class QuizState extends Equatable {
  const QuizState();
  @override
  List<Object?> get props => [];
}

class ResetQuiz extends QuizEvent {
  const ResetQuiz();
}

class SubmitQuiz extends QuizEvent {
  const SubmitQuiz();
}
