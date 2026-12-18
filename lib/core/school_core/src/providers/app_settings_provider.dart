import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core_providers.dart';

/// User preferences that persist across app restarts.
class AppSettings {
  final ThemeMode themeMode;
  final List<String> recentModules;
  final bool onboardingSeen;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.recentModules = const [],
    this.onboardingSeen = false,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    List<String>? recentModules,
    bool? onboardingSeen,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      recentModules: recentModules ?? this.recentModules,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  final SharedPreferences _prefs;
  final String _prefix;

  AppSettingsNotifier({
    required SharedPreferences prefs,
    required String prefix,
  })  : _prefs = prefs,
        _prefix = prefix,
        super(const AppSettings()) {
    state = AppSettings(
      themeMode: _readThemeMode(),
      recentModules: _prefs.getStringList(_recentKey) ?? const [],
      onboardingSeen: _prefs.getBool(_onboardingKey) ?? false,
    );
  }

  String get _themeKey => '${_prefix}_theme_mode';
  String get _recentKey => '${_prefix}_recent_modules';
  String get _onboardingKey => '${_prefix}_onboarding_seen';

  ThemeMode _readThemeMode() {
    switch (_prefs.getString(_themeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  /// Stores [title] first, removes duplicates, and keeps at most 5 items.
  Future<void> addRecentModule(String title) async {
    final next = <String>[
      title,
      ...state.recentModules.where((t) => t != title),
    ].take(5).toList();
    await _prefs.setStringList(_recentKey, next);
    state = state.copyWith(recentModules: next);
  }

  Future<void> completeOnboarding() async {
    await _prefs.setBool(_onboardingKey, true);
    state = state.copyWith(onboardingSeen: true);
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  return AppSettingsNotifier(
    prefs: ref.watch(sharedPreferencesProvider),
    prefix: ref.watch(appPrefixProvider),
  );
});
