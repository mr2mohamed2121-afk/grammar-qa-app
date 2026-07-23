import 'package:equatable/equatable.dart';
import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';

class AccountDeleted extends SettingsState {}

class PasswordResetSent extends SettingsState {}

class SettingsError extends SettingsState {
  const SettingsError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class SettingsInitial extends SettingsState {}

class SettingsLoaded extends SettingsState {

  const SettingsLoaded({
    required this.notifications,
    required this.sound,
    required this.darkMode,
    required this.language,
    this.user,
  });
  final bool notifications;
  final bool sound;
  final bool darkMode;
  final String language;
  final UserEntity? user;

  @override
  List<Object?> get props => [notifications, sound, darkMode, language, user];

  SettingsLoaded copyWith({
    bool? notifications,
    bool? sound,
    bool? darkMode,
    String? language,
    UserEntity? user,
  }) =>
      SettingsLoaded(
        notifications: notifications ?? this.notifications,
        sound: sound ?? this.sound,
        darkMode: darkMode ?? this.darkMode,
        language: language ?? this.language,
        user: user ?? this.user,
      );
}

class SettingsLoading extends SettingsState {}

class SettingsSaved extends SettingsState {}

abstract class SettingsState extends Equatable {
  const SettingsState();
  @override
  List<Object?> get props => [];
}
