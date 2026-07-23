import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grammar_qa_app/core/services/admob_service.dart';
import 'package:grammar_qa_app/core/services/local_storage_service.dart';
import 'package:grammar_qa_app/core/theme/bloc/theme_bloc.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_cubit.dart';
// ── Auth ──
import 'package:grammar_qa_app/features/auth/data/datasources/auth_local_source.dart';
import 'package:grammar_qa_app/features/auth/data/datasources/auth_remote_source.dart';
import 'package:grammar_qa_app/features/auth/data/datasources/auth_remote_source_impl.dart';
import 'package:grammar_qa_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';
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
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_event.dart';
// ── Settings ──
import 'package:grammar_qa_app/features/settings/data/datasources/settings_remote_source.dart';
import 'package:grammar_qa_app/features/settings/data/datasources/settings_remote_source_impl.dart';
import 'package:grammar_qa_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:grammar_qa_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:grammar_qa_app/features/settings/domain/usecases/load_settings.dart';
import 'package:grammar_qa_app/features/settings/domain/usecases/save_settings.dart';
import 'package:grammar_qa_app/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ═══════════════════════════════════════════════════════════════
/// 💉 Dependency Injection (GetIt)
/// ═══════════════════════════════════════════════════════════════

final GetIt getIt = GetIt.instance;

Future<void> initDependencies() async {
  // ── SharedPreferences (مطلوب مباشرة لـ LocalStorageService) ──
  final prefs = await SharedPreferences.getInstance();
  getIt
    ..registerLazySingleton<SharedPreferences>(() => prefs)
    // ── Firebase Core ──
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    // ✅ FirebaseFirestore.instance — الـ instance اللي تم configure عليه في main()
    ..registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance)
    // ── Google Sign In ──
    ..registerLazySingleton<GoogleSignIn>(GoogleSignIn.new)
    // ── Local Storage ──
    ..registerLazySingleton<LocalStorageService>(() => LocalStorageService(getIt<SharedPreferences>()))
    // ── AdMob ──
    ..registerLazySingleton<AdMobService>(AdMobService.new)
    // ═══════════════════════════════════════════════════════════
    // 🔐 Auth Layer
    // ═══════════════════════════════════════════════════════════
    // ── Auth Data Sources ──
    ..registerLazySingleton<AuthRemoteSource>(
      () =>
          AuthRemoteSourceImpl(getIt<FirebaseAuth>(), getIt<FirebaseFirestore>(), googleSignIn: getIt<GoogleSignIn>()),
    )
    ..registerLazySingleton<AuthLocalSource>(() => AuthLocalSource(getIt<LocalStorageService>()))
    // ── Auth Repositories ──
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteSource: getIt<AuthRemoteSource>(), localSource: getIt<AuthLocalSource>()),
    )
    // ── Auth Use Cases (12) ──
    ..registerFactory<DeleteAccountUseCase>(() => DeleteAccountUseCase(getIt<AuthRepository>()))
    ..registerFactory<GetCurrentUserUseCase>(() => GetCurrentUserUseCase(getIt<AuthRepository>()))
    ..registerFactory<ReauthenticateUseCase>(() => ReauthenticateUseCase(getIt<AuthRepository>()))
    ..registerFactory<ResetPasswordUseCase>(() => ResetPasswordUseCase(getIt<AuthRepository>()))
    ..registerFactory<SendEmailVerificationUseCase>(() => SendEmailVerificationUseCase(getIt<AuthRepository>()))
    ..registerFactory<SignInUseCase>(() => SignInUseCase(getIt<AuthRepository>()))
    ..registerFactory<SignInWithGoogleUseCase>(() => SignInWithGoogleUseCase(getIt<AuthRepository>()))
    ..registerFactory<SignOutUseCase>(() => SignOutUseCase(getIt<AuthRepository>()))
    ..registerFactory<SignUpUseCase>(() => SignUpUseCase(getIt<AuthRepository>()))
    ..registerFactory<UpdateEmailUseCase>(() => UpdateEmailUseCase(getIt<AuthRepository>()))
    ..registerFactory<UpdatePasswordUseCase>(() => UpdatePasswordUseCase(getIt<AuthRepository>()))
    ..registerFactory<UpdateProfileUseCase>(() => UpdateProfileUseCase(getIt<AuthRepository>()))
    // ═══════════════════════════════════════════════════════════
    // ⚙️ Settings Layer
    // ═══════════════════════════════════════════════════════════
    // ── Settings Data Sources ──
    ..registerLazySingleton<SettingsRemoteSource>(() => SettingsRemoteSourceImpl(getIt<FirebaseFirestore>()))
    // ── Settings Repositories ──
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(getIt<SettingsRemoteSource>()))
    // ── Settings Use Cases ──
    ..registerFactory<LoadSettingsUseCase>(() => LoadSettingsUseCase(getIt<SettingsRepository>()))
    ..registerFactory<SaveSettingsUseCase>(() => SaveSettingsUseCase(getIt<SettingsRepository>()))
    // ═══════════════════════════════════════════════════════════
    // 🧠 BLoCs / Cubits
    // ═══════════════════════════════════════════════════════════
    ..registerFactory<ThemeBloc>(() => ThemeBloc()..add(const LoadTheme()))
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        deleteAccount: getIt<DeleteAccountUseCase>(),
        getCurrentUser: getIt<GetCurrentUserUseCase>(),
        reauthenticate: getIt<ReauthenticateUseCase>(),
        resetPassword: getIt<ResetPasswordUseCase>(),
        sendEmailVerification: getIt<SendEmailVerificationUseCase>(),
        signIn: getIt<SignInUseCase>(),
        signInWithGoogle: getIt<SignInWithGoogleUseCase>(),
        signOut: getIt<SignOutUseCase>(),
        signUp: getIt<SignUpUseCase>(),
        updateEmail: getIt<UpdateEmailUseCase>(),
        updatePassword: getIt<UpdatePasswordUseCase>(),
        updateProfile: getIt<UpdateProfileUseCase>(),
      )..add(const AppStarted()),
    )
    ..registerFactory<SettingsBloc>(
      () => SettingsBloc(
        loadSettings: getIt<LoadSettingsUseCase>(),
        saveSettings: getIt<SaveSettingsUseCase>(),
        authRepository: getIt<AuthRepository>(),
      ),
    )
    ..registerFactory<AdCubit>(() => AdCubit(getIt<AdMobService>()));
}
