import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:grammar_qa_app/features/questions/domain/entities/question_entity.dart';

/// Question Model (Data Layer)
/// Handles JSON serialization/deserialization and Firestore mapping
class QuestionModel extends QuestionEntity {
  const QuestionModel({
    required super.id,
    required super.questionText,
    required super.type,
    required super.difficulty,
    required super.category,
    required super.options,
    required super.correctAnswerIndex,
    required super.createdAt,
    super.explanation,
    super.imageUrl,
    super.isActive,
  });

  /// ✅ Factory: Create from Firestore DocumentSnapshot (للاستخدام مع .map())
  factory QuestionModel.fromDocumentSnapshot(DocumentSnapshot<Object?> doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return QuestionModel.fromFirestore(data, doc.id);
  }

  /// Factory: Create from Firestore data + documentId
  factory QuestionModel.fromFirestore(Map<String, dynamic> data, String documentId) => QuestionModel(
    id: documentId,
    questionText: data['questionText'] as String,
    type: _parseQuestionType(data['type']),
    difficulty: _parseDifficultyLevel(data['difficulty']),
    category: data['category'] as String,
    options: List<String>.from(data['options'] as List),
    correctAnswerIndex: data['correctAnswerIndex'] as int,
    createdAt: _parseTimestamp(data['createdAt']),
    explanation: data['explanation'] as String?,
    imageUrl: data['imageUrl'] as String?,
    isActive: data['isActive'] as bool? ?? true,
  );

  /// Factory: Create from JSON (API/Local storage)
  factory QuestionModel.fromJson(Map<String, dynamic> json) => QuestionModel(
    id: json['id'] as String,
    questionText: json['questionText'] as String,
    type: _parseQuestionType(json['type']),
    difficulty: _parseDifficultyLevel(json['difficulty']),
    category: json['category'] as String,
    options: List<String>.from(json['options'] as List),
    correctAnswerIndex: json['correctAnswerIndex'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
    explanation: json['explanation'] as String?,
    imageUrl: json['imageUrl'] as String?,
    isActive: json['isActive'] as bool? ?? true,
  );

  /// Copy with pattern for immutability
  QuestionModel copyWith({
    String? id,
    String? questionText,
    QuestionType? type,
    DifficultyLevel? difficulty,
    String? category,
    String? explanation,
    List<String>? options,
    int? correctAnswerIndex,
    String? imageUrl,
    DateTime? createdAt,
    bool? isActive,
  }) => QuestionModel(
    id: id ?? this.id,
    questionText: questionText ?? this.questionText,
    type: type ?? this.type,
    difficulty: difficulty ?? this.difficulty,
    category: category ?? this.category,
    explanation: explanation ?? this.explanation,
    options: options ?? this.options,
    correctAnswerIndex: correctAnswerIndex ?? this.correctAnswerIndex,
    imageUrl: imageUrl ?? this.imageUrl,
    createdAt: createdAt ?? this.createdAt,
    isActive: isActive ?? this.isActive,
  );

  /// ✅ Getter: Returns the correct answer text (used by quiz_bloc.dart)
  String get correctAnswer => options[correctAnswerIndex];

  /// Convert to Firestore map (for Firebase)
  Map<String, dynamic> toFirestore() => {
    'questionText': questionText,
    'type': type.name,
    'difficulty': difficulty.name,
    'category': category,
    'explanation': explanation,
    'options': options,
    'correctAnswerIndex': correctAnswerIndex,
    'imageUrl': imageUrl,
    'createdAt': createdAt,
    'isActive': isActive,
  };

  /// Alias for toFirestore — used by quiz_bloc.dart and other callers expecting toMap()
  Map<String, dynamic> toMap() => toFirestore();

  /// Convert to JSON (for API/Local storage)
  Map<String, dynamic> toJson() => {
    'id': id,
    'questionText': questionText,
    'type': type.name,
    'difficulty': difficulty.name,
    'category': category,
    'explanation': explanation,
    'options': options,
    'correctAnswerIndex': correctAnswerIndex,
    'imageUrl': imageUrl,
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
  };

  // ==================== PRIVATE HELPERS ====================

  /// Parse DifficultyLevel from dynamic value (String, enum, or null)
  static DifficultyLevel _parseDifficultyLevel(dynamic value) {
    if (value is DifficultyLevel) {
      return value;
    }
    if (value == null) {
      return DifficultyLevel.easy;
    }
    final str = value.toString().toLowerCase();
    return DifficultyLevel.values.firstWhere(
      (e) => e.name == str || e.name.toLowerCase() == str,
      orElse: () => DifficultyLevel.easy,
    );
  }

  /// Parse QuestionType from dynamic value (String, enum, or null)
  static QuestionType _parseQuestionType(dynamic value) {
    if (value is QuestionType) {
      return value;
    }
    if (value == null) {
      return QuestionType.multipleChoice;
    }
    final str = value.toString().toLowerCase();
    return QuestionType.values.firstWhere(
      (e) => e.name == str || e.name.toLowerCase() == str,
      orElse: () => QuestionType.multipleChoice,
    );
  }

  /// Parse Firestore Timestamp or ISO string to DateTime
  static DateTime _parseTimestamp(dynamic value) {
    if (value == null) {
      return DateTime.now();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
