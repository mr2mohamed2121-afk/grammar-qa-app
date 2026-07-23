import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

// ==================== DOMAIN LAYER ====================

/// Question Answer Entity (Domain Layer)
class QuestionAnswerEntity extends Equatable {
  const QuestionAnswerEntity({
    required this.questionId,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.timeSpent,
  });

  final String questionId;
  final int selectedAnswer;
  final bool isCorrect;
  final int timeSpent; // in seconds

  @override
  List<Object?> get props => [questionId, selectedAnswer, isCorrect, timeSpent];
}

/// Question Answer Model (Data Layer)
class QuestionAnswerModel extends QuestionAnswerEntity {
  const QuestionAnswerModel({
    required super.questionId,
    required super.selectedAnswer,
    required super.isCorrect,
    required super.timeSpent,
  });

  factory QuestionAnswerModel.fromJson(Map<String, dynamic> json) => QuestionAnswerModel(
    questionId: json['questionId'] as String,
    selectedAnswer: json['selectedAnswer'] as int,
    isCorrect: json['isCorrect'] as bool,
    timeSpent: json['timeSpent'] as int,
  );

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'selectedAnswer': selectedAnswer,
    'isCorrect': isCorrect,
    'timeSpent': timeSpent,
  };
}

// ==================== DATA LAYER ====================

/// Quiz Result Entity (Domain Layer)
class QuizResultEntity extends Equatable {
  const QuizResultEntity({
    required this.id,
    required this.userId,
    required this.category,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.score,
    required this.completedAt,
    required this.answers,
  });

  final String id;
  final String userId;
  final String category;
  final int totalQuestions;
  final int correctAnswers;
  final int score;
  final DateTime completedAt;
  final List<QuestionAnswerEntity> answers;

  double get accuracy => totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0;

  @override
  List<Object?> get props => [id, userId, category, totalQuestions, correctAnswers, score, completedAt];
}

/// Quiz Result Model (Data Layer)
class QuizResultModel extends QuizResultEntity {
  const QuizResultModel({
    required super.id,
    required super.userId,
    required super.category,
    required super.totalQuestions,
    required super.correctAnswers,
    required super.score,
    required super.completedAt,
    required super.answers,
  });

  /// ✅ NEW: fromDocumentSnapshot factory
  factory QuizResultModel.fromDocumentSnapshot(DocumentSnapshot<Object?> doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return QuizResultModel.fromFirestore(data, doc.id);
  }

  factory QuizResultModel.fromFirestore(Map<String, dynamic> data, String documentId) => QuizResultModel(
      id: documentId,
      userId: data['userId'] as String,
      category: data['category'] as String,
      totalQuestions: data['totalQuestions'] as int,
      correctAnswers: data['correctAnswers'] as int,
      score: data['score'] as int,
      completedAt: _parseTimestamp(data['completedAt']),
      answers: (data['answers'] as List<dynamic>? ?? [])
          .map((e) => QuestionAnswerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

  factory QuizResultModel.fromJson(Map<String, dynamic> json) => QuizResultModel(
    id: json['id'] as String,
    userId: json['userId'] as String,
    category: json['category'] as String,
    totalQuestions: json['totalQuestions'] as int,
    correctAnswers: json['correctAnswers'] as int,
    score: json['score'] as int,
    completedAt: DateTime.parse(json['completedAt'] as String),
    answers: (json['answers'] as List<dynamic>)
        .map((e) => QuestionAnswerModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'category': category,
    'totalQuestions': totalQuestions,
    'correctAnswers': correctAnswers,
    'score': score,
    'completedAt': completedAt,
    'answers': answers.map((e) => (e as QuestionAnswerModel).toJson()).toList(),
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'category': category,
    'totalQuestions': totalQuestions,
    'correctAnswers': correctAnswers,
    'score': score,
    'completedAt': completedAt.toIso8601String(),
    'answers': answers.map((e) => (e as QuestionAnswerModel).toJson()).toList(),
  };

  // ==================== PRIVATE HELPERS ====================

  /// Parse Firestore Timestamp or ISO string to DateTime
  static DateTime _parseTimestamp(value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
