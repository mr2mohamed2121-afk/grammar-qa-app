import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_event.dart';
part 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {

  ThemeBloc() : super(const ThemeState()) {
    on<LoadTheme>(_onLoadTheme);
    on<ToggleTheme>(_onToggleTheme);
  }
  static const String _themeKey = 'isDarkMode';

  Future<void> _onLoadTheme(LoadTheme event, Emitter<ThemeState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? true;
    emit(ThemeState(isDarkMode: isDark));
  }

  Future<void> _onToggleTheme(
      ToggleTheme event, Emitter<ThemeState> emit,) async {
    final prefs = await SharedPreferences.getInstance();
    final newState = !state.isDarkMode;
    await prefs.setBool(_themeKey, newState);
    emit(state.copyWith(isDarkMode: newState));
  }
}
