import 'package:equatable/equatable.dart';

class LessonEntity extends Equatable {
  const LessonEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.videoUrl,
    required this.duration,
    required this.points,
    required this.quizId,
    this.detailedContent, // ⭐ اختياري
    this.isCompleted = false,
  });
  final String id;
  final String title;
  final String content;
  final String? detailedContent; // ⭐ جديد: شرح مفصل
  final String videoUrl;
  final int duration;
  final int points;
  final String quizId;
  final bool isCompleted;

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        detailedContent,
        videoUrl,
        duration,
        points,
        quizId,
        isCompleted,
      ];

  LessonEntity copyWith({
    String? id,
    String? title,
    String? content,
    String? detailedContent,
    String? videoUrl,
    int? duration,
    int? points,
    String? quizId,
    bool? isCompleted,
  }) =>
      LessonEntity(
        id: id ?? this.id,
        title: title ?? this.title,
        content: content ?? this.content,
        detailedContent: detailedContent ?? this.detailedContent,
        videoUrl: videoUrl ?? this.videoUrl,
        duration: duration ?? this.duration,
        points: points ?? this.points,
        quizId: quizId ?? this.quizId,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}
