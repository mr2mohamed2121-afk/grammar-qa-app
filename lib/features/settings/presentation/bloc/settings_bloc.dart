import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/core/errors/failures.dart';
import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:grammar_qa_app/features/settings/domain/usecases/load_settings.dart';
import 'package:grammar_qa_app/features/settings/domain/usecases/save_settings.dart';
import 'package:grammar_qa_app/features/settings/presentation/bloc/settings_event.dart';
import 'package:grammar_qa_app/features/settings/presentation/bloc/settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({
    required LoadSettingsUseCase loadSettings,
    required SaveSettingsUseCase saveSettings,
    required AuthRepository authRepository,
  })  : _loadSettings = loadSettings,
        _saveSettings = saveSettings,
        _authRepository = authRepository,
        super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<SaveSettings>(_onSaveSettings);
    on<ToggleNotification>(_onToggleNotification);
    on<ToggleSound>(_onToggleSound);
    on<ToggleDarkMode>(_onToggleDarkMode);
    on<ChangeLanguage>(_onChangeLanguage);
    on<ChangePasswordRequested>(_onChangePassword);
    on<DeleteAccountRequested>(_onDeleteAccount);
  }

  final LoadSettingsUseCase _loadSettings;
  final SaveSettingsUseCase _saveSettings;
  final AuthRepository _authRepository;

  String _mapFailureToMessage(Failure failure) => switch (failure) {
        ServerFailure _ => 'حدث خطأ في الخادم. حاول مرة أخرى.',
        AuthFailure() => failure.message,
        _ => 'حدث خطأ غير متوقع',
      };

  void _onChangeLanguage(ChangeLanguage event, Emitter<SettingsState> emit) {
    final currentState = state;
    if (currentState is! SettingsLoaded) {
      return;
    }
    emit(currentState.copyWith(language: event.language));
  }

  Future<void> _onChangePassword(ChangePasswordRequested event, Emitter<SettingsState> emit) async {
    final currentState = state;
    if (currentState is! SettingsLoaded || currentState.user == null) {
      return;
    }
    final email = currentState.user!.email;
    if (email.isEmpty) {
      emit(const SettingsError('لا يوجد بريد إلكتروني مرتبط بهذا الحساب'));
      return;
    }

    try {
      await _authRepository.resetPassword(email);
      emit(PasswordResetSent());
    } on Object catch (e) {
      if (e is Failure) {
        emit(SettingsError(_mapFailureToMessage(e)));
      } else {
        emit(const SettingsError('حدث خطأ غير متوقع'));
      }
    }
  }

  Future<void> _onDeleteAccount(DeleteAccountRequested event, Emitter<SettingsState> emit) async {
    final currentState = state;
    if (currentState is! SettingsLoaded || currentState.user == null) {
      return;
    }
    emit(SettingsLoading());
    try {
      await _authRepository.deleteAccount();
      emit(AccountDeleted());
    } on Object catch (e) {
      if (e is Failure) {
        emit(SettingsError(_mapFailureToMessage(e)));
      } else {
        emit(const SettingsError('حدث خطأ غير متوقع'));
      }
    }
  }

  Future<void> _onLoadSettings(LoadSettings event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    final user = await _authRepository.getCurrentUser();
    if (user == null) {
      emit(const SettingsError('لا يوجد مستخدم مسجل الدخول'));
      return;
    }
    final result = await _loadSettings(user.id);
    result.fold(
      (failure) => emit(SettingsError(_mapFailureToMessage(failure))),
      (settings) => emit(
        SettingsLoaded(
          notifications: settings['notifications'] as bool? ?? true,
          sound: settings['sound'] as bool? ?? true,
          darkMode: settings['darkMode'] as bool? ?? true,
          language: settings['language'] as String? ?? 'ar',
          user: user,
        ),
      ),
    );
  }

  Future<void> _onSaveSettings(SaveSettings event, Emitter<SettingsState> emit) async {
    final currentState = state;
    if (currentState is! SettingsLoaded) {
      return;
    }

    emit(SettingsLoading());
    final user = currentState.user;
    if (user == null) {
      emit(const SettingsError('لا يوجد مستخدم مسجل الدخول'));
      return;
    }

    final result = await _saveSettings(user.id, {
      'notifications': event.notifications,
      'sound': event.sound,
      'darkMode': event.darkMode,
      'language': event.language,
    });

    result.fold(
      (failure) => emit(SettingsError(_mapFailureToMessage(failure))),
      (_) {
        emit(SettingsSaved());
        emit(
          currentState.copyWith(
            notifications: event.notifications,
            sound: event.sound,
            darkMode: event.darkMode,
            language: event.language,
          ),
        );
      },
    );
  }

  void _onToggleDarkMode(ToggleDarkMode event, Emitter<SettingsState> emit) {
    final currentState = state;
    if (currentState is! SettingsLoaded) {
      return;
    }
    emit(currentState.copyWith(darkMode: event.value));
  }

  void _onToggleNotification(ToggleNotification event, Emitter<SettingsState> emit) {
    final currentState = state;
    if (currentState is! SettingsLoaded) {
      return;
    }
    emit(currentState.copyWith(notifications: event.value));
  }

  void _onToggleSound(ToggleSound event, Emitter<SettingsState> emit) {
    final currentState = state;
    if (currentState is! SettingsLoaded) {
      return;
    }
    emit(currentState.copyWith(sound: event.value));
  }
}
