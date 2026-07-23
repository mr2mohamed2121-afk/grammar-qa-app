import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ==================== ACHIEVEMENTS SYSTEM ====================
class AchievementsSystem {

  AchievementsSystem({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  // ==================== BADGES DEFINITIONS ====================
  static const Map<String, Map<String, dynamic>> _badges = {
    'first_quiz': {
      'name': 'أولى الخطوات',
      'description': 'أكمل أول اختبار نحوي',
      'icon': '🎯',
      'points': 50,
    },
    'perfect_score': {
      'name': 'الإتقان',
      'description': 'احصل على درجة كاملة في اختبار',
      'icon': '⭐',
      'points': 100,
    },
    'streak_7': {
      'name': 'المثابر',
      'description': 'درس 7 أيام متتالية',
      'icon': '🔥',
      'points': 200,
    },
    'streak_30': {
      'name': 'الملتزم',
      'description': 'درس 30 يوم متتالي',
      'icon': '🏆',
      'points': 500,
    },
    'level_5': {
      'name': 'المتقدم',
      'description': 'وصل للمستوى 5',
      'icon': '📈',
      'points': 300,
    },
    'level_10': {
      'name': 'الخبير',
      'description': 'وصل للمستوى 10',
      'icon': '👑',
      'points': 1000,
    },
    'live_session': {
      'name': 'التفاعل المباشر',
      'description': 'حضر حصة مباشرة مع الأستاذ',
      'icon': '🎓',
      'points': 150,
    },
    'premium_member': {
      'name': 'المميز',
      'description': 'اشترك في الباقة المميزة',
      'icon': '💎',
      'points': 300,
    },
    'share_certificate': {
      'name': 'الفخر',
      'description': 'شارك شهادتك على وسائل التواصل',
      'icon': '📢',
      'points': 100,
    },
    'help_friend': {
      'name': 'المساعد',
      'description': 'ساعد صديق في حل سؤال',
      'icon': '🤝',
      'points': 75,
    },
  };

  // ==================== POINTS REWARDS ====================
  static const Map<int, Map<String, dynamic>> _pointRewards = {
    100: {
      'reward': 'فتح 5 بطاقات جديدة',
      'value': 0.50,
    },
    500: {
      'reward': 'إزالة إعلانات ليوم',
      'value': 1.00,
    },
    1000: {
      'reward': 'شهر Premium مجاني',
      'value': 4.99,
    },
    5000: {
      'reward': 'سنة Premium مجانية',
      'value': 49.99,
    },
    10000: {
      'reward': 'بطاقات غير محدودة دائم',
      'value': 99.99,
    },
  };

  // ==================== GET USER ACHIEVEMENTS ====================
  Future<List<Map<String, dynamic>>> getUserAchievements() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final doc =
        await _firestore.collection('user_achievements').doc(user.uid).get();

    if (!doc.exists) return [];

    final data = doc.data()!;
    final achievements = data['achievements'] as List<dynamic>? ?? [];

    return achievements.map((a) => a as Map<String, dynamic>).toList();
  }

  // ==================== CHECK AND AWARD BADGE ====================
  Future<bool> checkAndAwardBadge(String badgeId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final badge = _badges[badgeId];
    if (badge == null) return false;

    // Check if already awarded
    final doc =
        await _firestore.collection('user_achievements').doc(user.uid).get();

    if (doc.exists) {
      final data = doc.data()!;
      final achievements = data['achievements'] as List<dynamic>? ?? [];

      final alreadyAwarded = achievements.any(
        (a) => (a as Map<String, dynamic>)['id'] == badgeId,
      );

      if (alreadyAwarded) return false;
    }

    // Award badge
    final achievement = {
      'id': badgeId,
      'name': badge['name'],
      'description': badge['description'],
      'icon': badge['icon'],
      'points': badge['points'],
      'awardedAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('user_achievements').doc(user.uid).set({
      'achievements': FieldValue.arrayUnion([achievement]),
      'totalPoints': FieldValue.increment(badge['points'] as int),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true),);

    return true;
  }

  // ==================== GET TOTAL POINTS ====================
  Future<int> getTotalPoints() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    final doc =
        await _firestore.collection('user_achievements').doc(user.uid).get();

    if (!doc.exists) return 0;

    final data = doc.data()!;
    return data['totalPoints'] as int? ?? 0;
  }

  // ==================== GET AVAILABLE REWARDS ====================
  List<Map<String, dynamic>> getAvailableRewards(int currentPoints) => _pointRewards.entries
        .where((entry) => currentPoints >= entry.key)
        .map((entry) => {
              'points': entry.key,
              'reward': entry.value['reward'],
              'value': entry.value['value'],
            },)
        .toList();

  // ==================== REDEEM REWARD ====================
  Future<bool> redeemReward(int pointsRequired) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final currentPoints = await getTotalPoints();
    if (currentPoints < pointsRequired) return false;

    await _firestore.collection('user_achievements').doc(user.uid).update({
      'totalPoints': FieldValue.increment(-pointsRequired),
      'redeemedRewards': FieldValue.arrayUnion([
        {
          'points': pointsRequired,
          'redeemedAt': FieldValue.serverTimestamp(),
        }
      ]),
    });

    return true;
  }

  // ==================== CHECK STREAK ====================
  Future<void> checkStreak() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('user_streaks').doc(user.uid).get();

    if (!doc.exists) {
      await _firestore.collection('user_streaks').doc(user.uid).set({
        'currentStreak': 1,
        'lastStudyDate': FieldValue.serverTimestamp(),
        'maxStreak': 1,
      });
      return;
    }

    final data = doc.data()!;
    final lastStudy = (data['lastStudyDate'] as Timestamp?)?.toDate();
    final now = DateTime.now();

    if (lastStudy == null) return;

    final difference = now.difference(lastStudy).inDays;

    if (difference == 0) {
      // Already studied today
      return;
    } else if (difference == 1) {
      // Consecutive day
      final currentStreak = (data['currentStreak'] as int? ?? 0) + 1;
      final maxStreak = data['maxStreak'] as int? ?? 0;

      await _firestore.collection('user_streaks').doc(user.uid).update({
        'currentStreak': currentStreak,
        'lastStudyDate': FieldValue.serverTimestamp(),
        'maxStreak': currentStreak > maxStreak ? currentStreak : maxStreak,
      });

      // Check streak achievements
      if (currentStreak == 7) {
        await checkAndAwardBadge('streak_7');
      } else if (currentStreak == 30) {
        await checkAndAwardBadge('streak_30');
      }
    } else {
      // Streak broken
      await _firestore.collection('user_streaks').doc(user.uid).update({
        'currentStreak': 1,
        'lastStudyDate': FieldValue.serverTimestamp(),
      });
    }
  }

  // ==================== GET ALL BADGES ====================
  static List<Map<String, dynamic>> getAllBadges() => _badges.entries
        .map((entry) => {
              'id': entry.key,
              ...entry.value,
            },)
        .toList();

  // ==================== GET LEADERBOARD ====================
  Future<List<Map<String, dynamic>>> getLeaderboard({int limit = 10}) async {
    final snapshot = await _firestore
        .collection('user_achievements')
        .orderBy('totalPoints', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'userId': doc.id,
        'totalPoints': data['totalPoints'] ?? 0,
        'achievementsCount': (data['achievements'] as List?)?.length ?? 0,
      };
    }).toList();
  }
}
