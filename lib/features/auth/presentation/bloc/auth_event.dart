import 'package:equatable/equatable.dart';

/// App started — check if user is already signed in.
class AppStarted extends AuthEvent {
  const AppStarted();
}

/// ═══════════════════════════════════════════════════════════════
/// 🔔 Auth Events
/// All possible user actions in the authentication flow.
/// ═══════════════════════════════════════════════════════════════

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// User requested account deletion.
class DeleteAccountRequested extends AuthEvent {
  const DeleteAccountRequested();
}

/// User requested Google sign in.
class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}

/// User requested password reset.
class PasswordResetRequested extends AuthEvent {
  const PasswordResetRequested({required this.email});

  final String email;

  @override
  List<Object?> get props => [email];
}

/// User requested re-authentication (for sensitive ops).
class ReauthenticateRequested extends AuthEvent {
  const ReauthenticateRequested({required this.password});

  final String password;

  @override
  List<Object?> get props => [password];
}

/// User requested email verification.
class SendEmailVerificationRequested extends AuthEvent {
  const SendEmailVerificationRequested();
}

/// User requested sign in with email and password.
class SignInRequested extends AuthEvent {
  const SignInRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

/// User requested sign out.
class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

/// User requested sign up with email, password, and name.
class SignUpRequested extends AuthEvent {
  const SignUpRequested({
    required this.email,
    required this.password,
    required this.name,
  });

  final String email;
  final String password;
  final String name;

  @override
  List<Object?> get props => [email, password, name];
}

/// User requested email update.
class UpdateEmailRequested extends AuthEvent {
  const UpdateEmailRequested({required this.newEmail});

  final String newEmail;

  @override
  List<Object?> get props => [newEmail];
}

/// User requested password update.
class UpdatePasswordRequested extends AuthEvent {
  const UpdatePasswordRequested({required this.newPassword});

  final String newPassword;

  @override
  List<Object?> get props => [newPassword];
}

/// User requested profile update.
class UpdateProfileRequested extends AuthEvent {
  const UpdateProfileRequested({this.name, this.photoUrl});

  final String? name;
  final String? photoUrl;

  @override
  List<Object?> get props => [name, photoUrl];
}
