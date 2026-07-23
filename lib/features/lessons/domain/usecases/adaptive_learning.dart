import 'package:grammar_qa_app/core/services/local_storage_service.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AdaptiveLearningService {

  AdaptiveLearningService(this._localStorage);
  final LocalStorageService _localStorage;

  // Analyze user performance and adjust difficulty
  Future<AdaptiveLevel> analyzeUserLevel(
      String userId, List<QuizResult> results,) async {
    if (results.isEmpty) {
      return AdaptiveLevel.beginner;
    }

    // Calculate accuracy for each difficulty
    final easyAccuracy = _calculateAccuracyForDifficulty(results, 'easy');
    final mediumAccuracy = _calculateAccuracyForDifficulty(results, 'medium');
    final hardAccuracy = _calculateAccuracyForDifficulty(results, 'hard');

    // Determine adaptive level
    if (hardAccuracy > 0.8) {
      return AdaptiveLevel.advanced;
    } else if (mediumAccuracy > 0.7) {
      return AdaptiveLevel.intermediate;
    } else if (easyAccuracy > 0.6) {
      return AdaptiveLevel.beginner;
    } else {
      return AdaptiveLevel.newbie;
    }
  }

  double _calculateAccuracyForDifficulty(
      List<QuizResult> results, String difficulty,) {
    final filtered = results.where((r) => r.difficulty == difficulty).toList();
    if (filtered.isEmpty) {
      return 0;
    }

    final totalCorrect =
        filtered.fold<int>(0, (sum, r) => sum + r.correctAnswers);
    final totalQuestions =
        filtered.fold<int>(0, (sum, r) => sum + r.totalQuestions);

    return totalQuestions > 0 ? totalCorrect / totalQuestions : 0.0;
  }

  // Get recommended difficulty for next quiz
  String getRecommendedDifficulty(AdaptiveLevel level) {
    switch (level) {
      case AdaptiveLevel.newbie:
        return 'easy';
      case AdaptiveLevel.beginner:
        return 'easy'; // 70% easy, 30% medium
      case AdaptiveLevel.intermediate:
        return 'medium'; // 50% medium, 30% easy, 20% hard
      case AdaptiveLevel.advanced:
        return 'hard'; // 60% hard, 40% medium
    }
  }

  // Generate adaptive question mix
  List<QuestionDifficulty> generateAdaptiveMix(
      AdaptiveLevel level, int totalQuestions,) {
    final mix = <QuestionDifficulty>[];

    switch (level) {
      case AdaptiveLevel.newbie:
        // 100% easy
        for (var i = 0; i < totalQuestions; i++) {
          mix.add(QuestionDifficulty.easy);
        }

      case AdaptiveLevel.beginner:
        // 70% easy, 30% medium
        for (var i = 0; i < totalQuestions; i++) {
          mix.add(i < totalQuestions * 0.7
              ? QuestionDifficulty.easy
              : QuestionDifficulty.medium,);
        }

      case AdaptiveLevel.intermediate:
        // 50% medium, 30% easy, 20% hard
        for (var i = 0; i < totalQuestions; i++) {
          if (i < totalQuestions * 0.3) {
            mix.add(QuestionDifficulty.easy);
          } else if (i < totalQuestions * 0.8) {
            mix.add(QuestionDifficulty.medium);
          } else {
            mix.add(QuestionDifficulty.hard);
          }
        }

      case AdaptiveLevel.advanced:
        // 60% hard, 40% medium
        for (var i = 0; i < totalQuestions; i++) {
          mix.add(i < totalQuestions * 0.6
              ? QuestionDifficulty.hard
              : QuestionDifficulty.medium,);
        }
    }

    return mix;
  }

  // Track weak areas for focused practice
  Future<void> trackWeakArea(String userId, String category,
      String questionType, {required bool isCorrect}) async {
    final key = 'weak_areas_$userId';
    final data = _localStorage.getUserData() ?? <String, dynamic>{};

    if (!data.containsKey(key)) {
      data[key] = <String, dynamic>{};
    }

    final weakAreas = data[key]! as Map<String, dynamic>;
    final categoryKey = '${category}_$questionType';

    if (!weakAreas.containsKey(categoryKey)) {
      weakAreas[categoryKey] = <String, int>{'correct': 0, 'total': 0};
    }

    final weakAreaData = weakAreas[categoryKey]! as Map<String, int>;
    weakAreaData['total'] = (weakAreaData['total'] ?? 0) + 1;
    if (isCorrect) {
      weakAreaData['correct'] = (weakAreaData['correct'] ?? 0) + 1;
    }

    data[key] = weakAreas;
    await _localStorage.saveUserData(data);
  }

  // Get weak areas for focused practice
  List<String> getWeakAreas(String userId) {
    final data = _localStorage.getUserData();
    if (data == null) {
      return [];
    }

    final key = 'weak_areas_$userId';
    final weakAreas = data[key] as Map<String, dynamic>?;
    if (weakAreas == null) {
      return [];
    }

    // Sort by accuracy (ascending) - weakest first
    final sorted = weakAreas.entries.toList()
      ..sort((a, b) {
        final aValue = a.value as Map<String, dynamic>;
        final bValue = b.value as Map<String, dynamic>;
        final aCorrect = aValue['correct'] as int? ?? 0;
        final aTotal = aValue['total'] as int? ?? 1;
        final bCorrect = bValue['correct'] as int? ?? 0;
        final bTotal = bValue['total'] as int? ?? 1;
        final aAccuracy = aCorrect / aTotal;
        final bAccuracy = bCorrect / bTotal;
        return aAccuracy.compareTo(bAccuracy);
      });

    return sorted.map((e) => e.key).toList();
  }

  // Generate personalized study plan
  Future<StudyPlan> generateStudyPlan(String userId, List<QuizResult> results) async {
    final weakAreas = getWeakAreas(userId);
    final level = await analyzeUserLevel(userId, results);

    return StudyPlan(
      level: level,
      weakAreas: weakAreas.take(5).toList(), // Top 5 weak areas
      recommendedDailyQuestions: _getRecommendedDailyQuestions(level),
      focusCategories:
          weakAreas.map((area) => area.split('_')[0]).toSet().toList(),
    );
  }

  int _getRecommendedDailyQuestions(AdaptiveLevel level) {
    switch (level) {
      case AdaptiveLevel.newbie:
        return 10;
      case AdaptiveLevel.beginner:
        return 15;
      case AdaptiveLevel.intermediate:
        return 20;
      case AdaptiveLevel.advanced:
        return 25;
    }
  }
}

enum AdaptiveLevel { newbie, beginner, intermediate, advanced }

enum QuestionDifficulty { easy, medium, hard }

class QuizResult {

  QuizResult({
    required this.difficulty,
    required this.correctAnswers,
    required this.totalQuestions,
  });
  final String difficulty;
  final int correctAnswers;
  final int totalQuestions;
}

class StudyPlan {

  StudyPlan({
    required this.level,
    required this.weakAreas,
    required this.recommendedDailyQuestions,
    required this.focusCategories,
  });
  final AdaptiveLevel level;
  final List<String> weakAreas;
  final int recommendedDailyQuestions;
  final List<String> focusCategories;
}
