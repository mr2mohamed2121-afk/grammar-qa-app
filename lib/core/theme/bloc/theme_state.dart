part of 'theme_bloc.dart';

class ThemeState extends Equatable {

  const ThemeState({this.isDarkMode = true});
  final bool isDarkMode;

  ThemeState copyWith({bool? isDarkMode}) => ThemeState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );

  @override
  List<Object?> get props => [isDarkMode];
}
