import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();

    return UserEntity(
      id: user.uid,
      email: user.email ?? '',
      name: data?['name'] ?? user.displayName ?? '',
      isAdmin: data?['isAdmin'] ?? false,
      isPremium: data?['isPremium'] ?? false,
      photoUrl: user.photoURL,
      createdAt: data?['createdAt'] != null
          ? DateTime.parse(data!['createdAt'])
          : DateTime.now(),
      premiumPlan: data?['premiumPlan'],
      premiumExpiresAt: data?['premiumExpiresAt'] != null
          ? DateTime.parse(data!['premiumExpiresAt'])
          : null,
      availableCards: data?['availableCards'],
    );
  }

  @override
  Future<UserEntity> signIn(String email, String password) async {
    final result = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return await getCurrentUser() ?? UserEntity(
      id: result.user!.uid,
      email: result.user!.email ?? '',
      name: result.user!.displayName ?? '',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserEntity> signUp(String email, String password, String name) async {
    final result = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    await user.updateDisplayName(name);

    await _firestore.collection('users').doc(user.uid).set({
      'id': user.uid,
      'email': email,
      'name': name,
      'isAdmin': false,
      'isPremium': false,
      'createdAt': DateTime.now().toIso8601String(),
    });

    return UserEntity(
      id: user.uid,
      email: user.email ?? '',
      name: name,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<void> resetPassword(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }
}