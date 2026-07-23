import 'package:equatable/equatable.dart';

/// نموذج نتيجة إجابة على سؤال واحد
class QuizResult extends Equatable {
  const QuizResult({
    required this.id,
    required this.userId,
    required this.questionId,
    required this.isCorrect,
    required this.timestamp,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
    id: json['id'] as String? ?? '',
    userId: json['userId'] as String? ?? '',
    questionId: json['questionId'] as String? ?? '',
    isCorrect: json['isCorrect'] as bool? ?? false,
    timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
  );

  final String id;
  final String userId;
  final String questionId;
  final bool isCorrect;
  final DateTime timestamp;

  @override
  List<Object?> get props => [id, userId, questionId, isCorrect, timestamp];

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'questionId': questionId,
    'isCorrect': isCorrect,
    'timestamp': timestamp.toIso8601String(),
  };
}
