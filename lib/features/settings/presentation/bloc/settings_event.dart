import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {}

class SaveSettings extends SettingsEvent {

  const SaveSettings({
    required this.notifications,
    required this.sound,
    required this.darkMode,
    required this.language,
  });
  final bool notifications;
  final bool sound;
  final bool darkMode;
  final String language;

  @override
  List<Object?> get props => [notifications, sound, darkMode, language];
}

class ToggleNotification extends SettingsEvent {
  const ToggleNotification(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class ToggleSound extends SettingsEvent {
  const ToggleSound(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class ToggleDarkMode extends SettingsEvent {
  const ToggleDarkMode(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class ChangeLanguage extends SettingsEvent {
  const ChangeLanguage(this.language);
  final String language;
  @override
  List<Object?> get props => [language];
}

class ChangePasswordRequested extends SettingsEvent {}

class DeleteAccountRequested extends SettingsEvent {}
