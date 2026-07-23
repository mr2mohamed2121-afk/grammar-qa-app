import 'package:equatable/equatable.dart';

/// ═══════════════════════════════════════════════════════════════
/// 👤 UserEntity
/// Core domain entity representing an authenticated user.
/// Pure — no external dependencies. Serialization logic lives
/// in the data layer (UserModel).
/// ═══════════════════════════════════════════════════════════════
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    this.name,
    this.photoUrl,
    this.isAdmin = false,
    this.isPremium = false,
    this.createdAt,
    this.premiumPlan,
    this.premiumExpiresAt,
    this.availableCards,
  });

  final String id;
  final String email;
  final String? name;
  final String? photoUrl;
  final bool isAdmin;
  final bool isPremium;
  final DateTime? createdAt;
  final String? premiumPlan;
  final DateTime? premiumExpiresAt;
  final int? availableCards;

  /// ─── Equatable ───

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        photoUrl,
        isAdmin,
        isPremium,
        createdAt,
        premiumPlan,
        premiumExpiresAt,
        availableCards,
      ];

  @override
  bool get stringify => true;

  /// ─── Copy ───

  UserEntity copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    bool? isAdmin,
    bool? isPremium,
    DateTime? createdAt,
    String? premiumPlan,
    DateTime? premiumExpiresAt,
    int? availableCards,
  }) =>
      UserEntity(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        photoUrl: photoUrl ?? this.photoUrl,
        isAdmin: isAdmin ?? this.isAdmin,
        isPremium: isPremium ?? this.isPremium,
        createdAt: createdAt ?? this.createdAt,
        premiumPlan: premiumPlan ?? this.premiumPlan,
        premiumExpiresAt: premiumExpiresAt ?? this.premiumExpiresAt,
        availableCards: availableCards ?? this.availableCards,
      );
}
