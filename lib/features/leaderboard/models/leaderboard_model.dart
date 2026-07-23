import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardEntry {
  LeaderboardEntry({
    required this.userId,
    required this.userName,
    required this.totalScore,
    required this.totalQuizzes,
    required this.averageScore,
    required this.bestScore,
    required this.lastUpdated,
    this.userPhotoUrl,
  });

  /// ✅ NEW: fromDocumentSnapshot factory
  factory LeaderboardEntry.fromDocumentSnapshot(DocumentSnapshot<Object?> doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return LeaderboardEntry.fromFirestore(data, doc.id);
  }

  /// ✅ CHANGED: Now accepts Map + documentId (consistent pattern)
  factory LeaderboardEntry.fromFirestore(Map<String, dynamic> data, String documentId) => LeaderboardEntry(
    userId: documentId,
    userName: data['userName'] as String? ?? 'مستخدم مجهول',
    userPhotoUrl: data['userPhotoUrl'] as String?,
    totalScore: data['totalScore'] as int? ?? 0,
    totalQuizzes: data['totalQuizzes'] as int? ?? 0,
    averageScore: (data['averageScore'] as num? ?? 0.0).toDouble(),
    bestScore: data['bestScore'] as int? ?? 0,
    lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final int totalScore;
  final int totalQuizzes;
  final double averageScore;
  final int bestScore;
  final DateTime lastUpdated;

  Map<String, dynamic> toFirestore() => {
    'userName': userName,
    'userPhotoUrl': userPhotoUrl,
    'totalScore': totalScore,
    'totalQuizzes': totalQuizzes,
    'averageScore': averageScore,
    'bestScore': bestScore,
    'lastUpdated': Timestamp.fromDate(lastUpdated),
  };
}
