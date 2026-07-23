import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/delete_account.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/reauthenticate.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/reset_password.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/send_email_verification.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/sign_in.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/sign_out.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/sign_up.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/update_email.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/update_password.dart';
import 'package:grammar_qa_app/features/auth/domain/usecases/update_profile.dart';
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_state.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🛡️ AuthBloc
/// Manages authentication state using Clean Architecture.
/// Zero direct Firebase dependencies — everything flows through
/// injected UseCases.
/// ═══════════════════════════════════════════════════════════════
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required DeleteAccountUseCase deleteAccount,
    required GetCurrentUserUseCase getCurrentUser,
    required ReauthenticateUseCase reauthenticate,
    required ResetPasswordUseCase resetPassword,
    required SendEmailVerificationUseCase sendEmailVerification,
    required SignInUseCase signIn,
    required SignInWithGoogleUseCase signInWithGoogle,
    required SignOutUseCase signOut,
    required SignUpUseCase signUp,
    required UpdateEmailUseCase updateEmail,
    required UpdatePasswordUseCase updatePassword,
    required UpdateProfileUseCase updateProfile,
  })  : _deleteAccount = deleteAccount,
        _getCurrentUser = getCurrentUser,
        _reauthenticate = reauthenticate,
        _resetPassword = resetPassword,
        _sendEmailVerification = sendEmailVerification,
        _signIn = signIn,
        _signInWithGoogle = signInWithGoogle,
        _signOut = signOut,
        _signUp = signUp,
        _updateEmail = updateEmail,
        _updatePassword = updatePassword,
        _updateProfile = updateProfile,
        super(const AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
    on<PasswordResetRequested>(_onPasswordResetRequested);
    on<DeleteAccountRequested>(_onDeleteAccountRequested);
    on<ReauthenticateRequested>(_onReauthenticateRequested);
    on<SendEmailVerificationRequested>(_onSendEmailVerificationRequested);
    on<UpdateEmailRequested>(_onUpdateEmailRequested);
    on<UpdatePasswordRequested>(_onUpdatePasswordRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
  }

  // ─── Use Cases ───
  final DeleteAccountUseCase _deleteAccount;
  final GetCurrentUserUseCase _getCurrentUser;
  final ReauthenticateUseCase _reauthenticate;
  final ResetPasswordUseCase _resetPassword;
  final SendEmailVerificationUseCase _sendEmailVerification;
  final SignInUseCase _signIn;
  final SignInWithGoogleUseCase _signInWithGoogle;
  final SignOutUseCase _signOut;
  final SignUpUseCase _signUp;
  final UpdateEmailUseCase _updateEmail;
  final UpdatePasswordUseCase _updatePassword;
  final UpdateProfileUseCase _updateProfile;

  // ─────────────────── App Started ───────────────────
  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user, isAdmin: user.isAdmin));
      } else {
        emit(const AuthUnauthenticated());
      }
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Delete Account ───────────────────
  Future<void> _onDeleteAccountRequested(
    DeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _deleteAccount();
      emit(const AuthUnauthenticated());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Google Sign-In ───────────────────
  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _signInWithGoogle();
      emit(AuthAuthenticated(user, isAdmin: user.isAdmin));
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Password Reset ───────────────────
  Future<void> _onPasswordResetRequested(
    PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _resetPassword(event.email);
      emit(const PasswordResetSent());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Reauthenticate ───────────────────
  Future<void> _onReauthenticateRequested(
    ReauthenticateRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _reauthenticate(event.password);
      emit(const Reauthenticated());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Send Email Verification ───────────────────
  Future<void> _onSendEmailVerificationRequested(
    SendEmailVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _sendEmailVerification();
      emit(const EmailVerificationSent());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Sign In ───────────────────
  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _signIn(
        SignInParams(email: event.email, password: event.password),
      );
      emit(AuthAuthenticated(user, isAdmin: user.isAdmin));
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Sign Out ───────────────────
  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _signOut();
      emit(const AuthUnauthenticated());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Sign Up ───────────────────
  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _signUp(
        SignUpParams(
          email: event.email,
          password: event.password,
          name: event.name,
        ),
      );
      emit(AuthAuthenticated(user, isAdmin: user.isAdmin));
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Update Email ───────────────────
  Future<void> _onUpdateEmailRequested(
    UpdateEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _updateEmail(event.newEmail);
      emit(const EmailUpdated());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Update Password ───────────────────
  Future<void> _onUpdatePasswordRequested(
    UpdatePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _updatePassword(event.newPassword);
      emit(const PasswordUpdated());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─────────────────── Update Profile ───────────────────
  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _updateProfile(
        name: event.name,
        photoUrl: event.photoUrl,
      );
      emit(const ProfileUpdated());
    } on Exception catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
