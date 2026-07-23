import 'package:equatable/equatable.dart';
import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';

/// Account deleted successfully.
class AccountDeleted extends AuthState {
  const AccountDeleted();
}

/// User is authenticated.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user, {this.isAdmin = false});

  final UserEntity user;
  final bool isAdmin;

  @override
  List<Object?> get props => [user, isAdmin];
}

/// Authentication error occurred.
class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Initial state before any auth check.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state during async operations.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// ═══════════════════════════════════════════════════════════════
/// 🛡️ Auth States
/// All possible states of the authentication flow.
/// ═══════════════════════════════════════════════════════════════

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// User is not authenticated.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Email updated successfully.
class EmailUpdated extends AuthState {
  const EmailUpdated();
}

/// Email verification sent successfully.
class EmailVerificationSent extends AuthState {
  const EmailVerificationSent();
}

/// Password reset email sent successfully.
class PasswordResetSent extends AuthState {
  const PasswordResetSent();
}

/// Password updated successfully.
class PasswordUpdated extends AuthState {
  const PasswordUpdated();
}

/// Profile updated successfully.
class ProfileUpdated extends AuthState {
  const ProfileUpdated();
}

/// Re-authentication succeeded.
class Reauthenticated extends AuthState {
  const Reauthenticated();
}
