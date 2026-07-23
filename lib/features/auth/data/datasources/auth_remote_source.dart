import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🔐 AuthRemoteSource (Contract)
/// Abstract remote data source for Firebase Authentication & Firestore.
/// This contract defines the boundary between the data layer and
/// the Firebase implementation, enabling testability and swappability.
/// ═══════════════════════════════════════════════════════════════
abstract class AuthRemoteSource {
  /// Stream of authentication state changes.
  /// Emits [UserEntity] when signed in, or null when signed out.
  Stream<UserEntity?> get authStateChanges;

  /// Returns the currently signed-in Firebase user (raw).
  /// Prefer [getCurrentUser] for domain-layer consumption.
  dynamic get currentFirebaseUser;

  /// Whether the current user's email is verified.
  bool get isEmailVerified;

  /// Whether a user is currently signed in.
  bool get isSignedIn;

  /// Permanently deletes the current user account and their Firestore data.
  Future<void> deleteAccount();

  /// Retrieves the current user from Firebase + Firestore.
  /// Returns null if no user is signed in.
  Future<UserEntity?> getCurrentUser();

  /// Re-authenticates the current user with their password.
  /// Required for sensitive operations (delete, update email, etc.).
  Future<void> reauthenticate(String password);

  /// Sends a password reset email to the given address.
  Future<void> resetPassword(String email);

  /// Sends an email verification link to the current user.
  Future<void> sendEmailVerification();

  /// Signs in with email and password.
  Future<UserEntity> signInWithEmailAndPassword(String email, String password);

  /// Signs in with Google account.
  /// Creates a new Firestore document if the user doesn't exist,
  /// or updates existing user data with latest Google profile info.
  Future<UserEntity> signInWithGoogle();

  /// Signs out from both Firebase and Google.
  Future<void> signOut();

  /// Registers a new user with email, password, and display name.
  Future<UserEntity> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  });

  /// Updates the user's email address (requires recent authentication).
  /// Sends a verification email to the new address before applying.
  Future<void> updateEmail(String newEmail);

  /// Updates the user's password (requires recent authentication).
  Future<void> updatePassword(String newPassword);

  /// Updates the user's display name and/or photo URL in Firebase & Firestore.
  Future<void> updateProfile({String? name, String? photoUrl});
}
