import 'package:grammar_qa_app/core/services/local_storage_service.dart';
import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';

/// ═══════════════════════════════════════════════════════════════
/// 💾 AuthLocalSource
/// Local cache for authenticated user data using LocalStorageService.
/// ═══════════════════════════════════════════════════════════════
class AuthLocalSource {
  AuthLocalSource(this._localStorage);
  final LocalStorageService _localStorage;

  // ─────────────────── Cache User ───────────────────

  Future<void> cacheUser(UserEntity user) async {
    try {
      await _localStorage.saveUserData({
        'id': user.id,
        'email': user.email,
        'name': user.name,
        'isAdmin': user.isAdmin,
        'isPremium': user.isPremium,
        'photoUrl': user.photoUrl,
        'createdAt': user.createdAt?.toIso8601String(),
        'premiumPlan': user.premiumPlan,
        'premiumExpiresAt': user.premiumExpiresAt?.toIso8601String(),
        'availableCards': user.availableCards,
      });
      await _localStorage.saveUserId(user.id);
      await _localStorage.setIsAdmin(isAdmin: user.isAdmin);
      await _localStorage.setPremiumStatus(isPremium: user.isPremium);
      if (user.premiumExpiresAt != null) {
        await _localStorage.setPremiumExpiry(user.premiumExpiresAt!);
      }
    } on Exception catch (e) {
      throw Exception('Failed to cache user: $e');
    }
  }

  // ─────────────────── Clear Cache ───────────────────

  Future<void> clearUser() async {
    try {
      await _localStorage.clearUserData();
      await _localStorage.clearUserId();
      await _localStorage.clearAuthToken();
    } on Exception catch (e) {
      throw Exception('Failed to clear user: $e');
    }
  }

  // ─────────────────── Retrieve Cached User ───────────────────

  Future<UserEntity?> getCachedUser() async {
    try {
      final data = _localStorage.getUserData();
      if (data == null) {
        return null;
      }

      return UserEntity(
        id: (data['id'] as String?) ?? '',
        email: (data['email'] as String?) ?? '',
        name: (data['name'] as String?) ?? '',
        isAdmin: (data['isAdmin'] as bool?) ?? false,
        isPremium: (data['isPremium'] as bool?) ?? false,
        photoUrl: data['photoUrl'] as String?,
        createdAt: DateTime.parse(data['createdAt'] as String),
        premiumPlan: data['premiumPlan'] as String?,
        premiumExpiresAt: data['premiumExpiresAt'] != null ? DateTime.parse(data['premiumExpiresAt'] as String) : null,
        availableCards: data['availableCards'] as int?,
      );
    } on Exception {
      return null;
    }
  }
}
