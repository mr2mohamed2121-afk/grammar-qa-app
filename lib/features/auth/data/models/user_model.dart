import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';

/// ═══════════════════════════════════════════════════════════════
/// 📦 UserModel
/// Data layer model for user data. Handles serialization /
/// deserialization between Firestore / FirebaseAuth and the
/// domain entity (UserEntity).
/// ═══════════════════════════════════════════════════════════════
class UserModel extends Equatable {
  const UserModel({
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

  /// ✅ NEW: fromDocumentSnapshot factory
  factory UserModel.fromDocumentSnapshot(DocumentSnapshot<Object?> doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel.fromFirestore(data, doc.id);
  }

  // ─── Factories ───

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
    id: entity.id,
    email: entity.email,
    name: entity.name,
    photoUrl: entity.photoUrl,
    isAdmin: entity.isAdmin,
    isPremium: entity.isPremium,
    createdAt: entity.createdAt,
    premiumPlan: entity.premiumPlan,
    premiumExpiresAt: entity.premiumExpiresAt,
    availableCards: entity.availableCards,
  );

  factory UserModel.fromFirebaseUser(User user) =>
      UserModel(id: user.uid, email: user.email ?? '', name: user.displayName, photoUrl: user.photoURL);

  /// ✅ CHANGED: Now accepts Map + documentId (consistent with QuizResultModel)
  factory UserModel.fromFirestore(Map<String, dynamic> data, String documentId) => UserModel(
    id: documentId,
    email: data['email']?.toString() ?? '',
    name: data['name']?.toString() ?? data['displayName']?.toString(),
    photoUrl: data['photoUrl']?.toString() ?? data['photoURL']?.toString(),
    isAdmin: data['isAdmin'] == true,
    isPremium: data['isPremium'] == true,
    createdAt: _toDateTime(data['createdAt']),
    premiumPlan: data['premiumPlan']?.toString(),
    premiumExpiresAt: _toDateTime(data['premiumExpiresAt']),
    availableCards: data['availableCards'] is int ? data['availableCards'] as int : null,
  );

  // ─── Fields ───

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

  // ─── Equatable ───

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

  // ─── Converters ───

  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    name: name,
    photoUrl: photoUrl,
    isAdmin: isAdmin,
    isPremium: isPremium,
    createdAt: createdAt,
    premiumPlan: premiumPlan,
    premiumExpiresAt: premiumExpiresAt,
    availableCards: availableCards,
  );

  Map<String, dynamic> toFirestore() => {
    'email': email,
    'name': name,
    'photoUrl': photoUrl,
    'isAdmin': isAdmin,
    'isPremium': isPremium,
    'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    'premiumPlan': premiumPlan,
    'premiumExpiresAt': premiumExpiresAt != null ? Timestamp.fromDate(premiumExpiresAt!) : null,
    'availableCards': availableCards,
  };

  // ─── Helpers ───

  static DateTime? _toDateTime(value) {
    if (value == null) {
      return null;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return DateTime.tryParse(value.toString());
  }
}
