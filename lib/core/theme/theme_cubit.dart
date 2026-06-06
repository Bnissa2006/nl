import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeModeState {
  final ThemeMode themeMode;

  const ThemeModeState({required this.themeMode});
}

class ThemeCubit extends Cubit<ThemeModeState> {
  ThemeCubit() : super(const ThemeModeState(themeMode: ThemeMode.system)) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('theme_mode') ?? 0;
    emit(ThemeModeState(themeMode: ThemeMode.values[themeIndex]));
  }

  Future<void> setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
    emit(ThemeModeState(themeMode: mode));
  }
}
