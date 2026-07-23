import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity?> get authStateChanges;

  bool get isEmailVerified;

  bool get isSignedIn;

  Future<void> deleteAccount();

  Future<UserEntity?> getCurrentUser();

  Future<void> reauthenticate(String password);

  Future<void> resetPassword(String email);

  Future<void> sendEmailVerification();

  Future<UserEntity> signIn(String email, String password);

  Future<UserEntity> signInWithGoogle();

  Future<void> signOut();

  Future<UserEntity> signUp(String email, String password, String name);

  Future<void> updateEmail(String newEmail);

  Future<void> updatePassword(String newPassword);

  Future<void> updateProfile({String? name, String? photoUrl});
}
