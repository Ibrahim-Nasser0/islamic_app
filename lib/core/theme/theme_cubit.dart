import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final SharedPreferences? _prefs;

  ThemeCubit({SharedPreferences? sharedPreferences})
      : _prefs = sharedPreferences,
        super(ThemeMode.dark) {
    _loadThemeMode();
  }

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ?? await SharedPreferences.getInstance();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await _getPrefs();
    final savedMode = prefs.getString(AppConstants.themeKey);
    if (savedMode == 'light') {
      emit(ThemeMode.light);
    } else if (savedMode == 'system') {
      emit(ThemeMode.system);
    } else {
      emit(ThemeMode.dark);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    final prefs = await _getPrefs();
    String val = 'system';
    if (mode == ThemeMode.light) {
      val = 'light';
    } else if (mode == ThemeMode.dark) {
      val = 'dark';
    }
    await prefs.setString(AppConstants.themeKey, val);
  }

  bool _resolvesDark(Brightness platformBrightness) =>
      state == ThemeMode.dark ||
      (state == ThemeMode.system && platformBrightness == Brightness.dark);

  IconData toggleIconFor(Brightness platformBrightness) =>
      _resolvesDark(platformBrightness)
          ? Icons.light_mode_rounded
          : Icons.dark_mode_rounded;

  String toggleTooltipKeyFor(Brightness platformBrightness) =>
      _resolvesDark(platformBrightness)
          ? 'switch_to_light_theme'
          : 'switch_to_dark_theme';

  Future<void> toggleTheme(Brightness platformBrightness) => setThemeMode(
        _resolvesDark(platformBrightness) ? ThemeMode.light : ThemeMode.dark,
      );
}
