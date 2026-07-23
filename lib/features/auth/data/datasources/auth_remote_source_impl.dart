// ignore_for_file: always_put_control_body_on_new_line

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grammar_qa_app/core/errors/exceptions.dart';
import 'package:grammar_qa_app/features/auth/data/datasources/auth_remote_source.dart';
import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🔐 AuthRemoteSourceImpl
/// Concrete implementation of [AuthRemoteSource] using Firebase
/// Auth, Firestore, and Google Sign-In.
/// ═══════════════════════════════════════════════════════════════
class AuthRemoteSourceImpl implements AuthRemoteSource {
  AuthRemoteSourceImpl(
    this._auth,
    this._firestore, {
    GoogleSignIn? googleSignIn,
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  // ─────────────────── Auth State Stream ───────────────────
  @override
  Stream<UserEntity?> get authStateChanges => _auth.authStateChanges().asyncMap((firebaseUser) async {
        if (firebaseUser == null) return null;
        return _getUserData(firebaseUser.uid);
      });

  // ─────────────────── User Data Retrieval ───────────────────
  @override
  User? get currentFirebaseUser => _auth.currentUser;

  // ─────────────────── Authentication State ───────────────────
  @override
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  @override
  bool get isSignedIn => _auth.currentUser != null;

  // ─────────────────── Account Management ───────────────────
  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('لا يوجد مستخدم مسجل الدخول');
    }
    try {
      await _firestore.collection('users').doc(user.uid).delete();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _getUserData(user.uid);
  }

  @override
  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthException('لا يوجد مستخدم مسجل الدخول');
    }
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    try {
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // ─────────────────── Sign In Methods ───────────────────
  @override
  Future<UserEntity> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result.user == null) {
        throw const AuthException('فشل تسجيل الدخول');
      }
      final user = await _getUserData(result.user!.uid);
      if (user == null) {
        throw const AuthException('لم يتم العثور على بيانات المستخدم');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    try {
      // Step 1: Trigger Google Sign-In flow
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('تم إلغاء تسجيل الدخول');
      }

      // Step 2: Obtain authentication tokens
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;
      if ((idToken == null || idToken.isEmpty) && (accessToken == null || accessToken.isEmpty)) {
        throw const AuthException('فشل الحصول على بيانات تسجيل دخول Google');
      }
      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      // Step 3: Sign in to Firebase with Google credential
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user == null) {
        throw const AuthException('فشل تسجيل الدخول بـ Google');
      }

      // Step 4: Check if user exists in Firestore
      final existingUser = await _getUserData(user.uid);
      final now = Timestamp.now();

      if (existingUser != null) {
        // 🔄 Update existing user with latest Google profile data
        await _firestore.collection('users').doc(user.uid).update({
          if (user.displayName != null && user.displayName!.isNotEmpty) 'name': user.displayName,
          if (user.photoURL != null && user.photoURL!.isNotEmpty) 'photoUrl': user.photoURL,
          'updatedAt': now,
        });
        // Return fresh data after update
        return (await _getUserData(user.uid))!;
      }

      // Step 5: Create new user document in Firestore
      final newUser = UserEntity(
        id: user.uid,
        email: user.email ?? '',
        name: user.displayName,
        photoUrl: user.photoURL,
        createdAt: now.toDate(),
      );

      await _firestore.collection('users').doc(newUser.id).set({
        'email': newUser.email,
        'name': newUser.name,
        'photoUrl': newUser.photoUrl,
        'isAdmin': false,
        'isPremium': false,
        'createdAt': now,
        'updatedAt': now,
      });

      return newUser;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ─────────────────── Sign Up ───────────────────
  @override
  Future<UserEntity> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result.user == null) {
        throw const AuthException('فشل إنشاء الحساب');
      }
      await result.user!.updateDisplayName(name);

      final now = Timestamp.now();
      final user = UserEntity(
        id: result.user!.uid,
        email: email,
        name: name,
        createdAt: now.toDate(),
      );

      await _firestore.collection('users').doc(user.id).set({
        'email': user.email,
        'name': user.name,
        'isAdmin': false,
        'isPremium': false,
        'createdAt': now,
        'updatedAt': now,
      });

      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // ─────────────────── Profile Updates ───────────────────
  @override
  Future<void> updateEmail(String newEmail) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('لا يوجد مستخدم مسجل الدخول');
    }
    try {
      await user.verifyBeforeUpdateEmail(newEmail);
      await _firestore.collection('users').doc(user.uid).update({
        'email': newEmail,
        'updatedAt': Timestamp.now(),
      });
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    }
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('لا يوجد مستخدم مسجل الدخول');
    }
    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    }
  }

  @override
  Future<void> updateProfile({String? name, String? photoUrl}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('لا يوجد مستخدم مسجل الدخول');
    }
    try {
      if (name != null) await user.updateDisplayName(name);
      if (photoUrl != null) await user.updatePhotoURL(photoUrl);
      await _firestore.collection('users').doc(user.uid).update({
        'name': ?name,
        'photoUrl': ?photoUrl,
        'updatedAt': Timestamp.now(),
      });
    } on FirebaseAuthException catch (e) {
      throw AuthException(_handleAuthError(e));
    }
  }

  // ─────────────────── Helper Methods ───────────────────
  /// Fetches user data from Firestore and maps it to [UserEntity].
  Future<UserEntity?> _getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;

    final data = doc.data()!;
    final createdAt = data['createdAt'];

    return UserEntity(
      id: uid,
      email: (data['email'] as String?) ?? '',
      name: data['name'] as String?,
      photoUrl: data['photoUrl'] as String?,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
    );
  }

  /// Maps FirebaseAuthException codes to user-friendly Arabic messages.
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'المستخدم غير موجود';
      case 'wrong-password':
        return 'كلمة المرور خاطئة';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'invalid-credential':
        return 'بيانات الاعتماد غير صالحة أو منتهية الصلاحية';
      case 'account-exists-with-different-credential':
        return 'الحساب مرتبط بوسيلة تسجيل مختلفة';
      case 'operation-not-allowed':
        return 'طريقة تسجيل الدخول غير مفعلة في Firebase Console';
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب';
      case 'too-many-requests':
        return 'تم حظر المحاولات مؤقتاً بسبب محاولات كثيرة. حاول لاحقاً';
      case 'network-request-failed':
        return 'فشل الاتصال بالشبكة. تحقق من اتصال الإنترنت';
      case 'requires-recent-login':
        return 'يجب إعادة تسجيل الدخول لتنفيذ هذه العملية';
      default:
        return e.message ?? 'حدث خطأ غير متوقع في عملية المصادقة';
    }
  }
}
