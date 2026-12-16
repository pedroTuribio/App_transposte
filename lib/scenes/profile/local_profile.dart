import 'package:core/core.dart';
import 'package:flutter/material.dart';

import '../../app/local_mode/local_store.dart';
import 'server_profile.dart';

class LocalProfileImpl implements ServerProfile {
  const LocalProfileImpl({
    required LocalStore store,
    required SessionStorage sessionStorage,
    required ValueNotifier<ThemeMode> themeController,
    required ValueNotifier<bool> largeTextController,
    required ValueNotifier<bool> highContrastController,
  })  : _store = store,
        _storage = sessionStorage,
        _theme = themeController,
        _largeText = largeTextController,
        _highContrast = highContrastController;

  final LocalStore _store;
  final SessionStorage _storage;
  final ValueNotifier<ThemeMode> _theme;
  final ValueNotifier<bool> _largeText;
  final ValueNotifier<bool> _highContrast;

  @override
  Future<Result<User>> loadUser() => _store.loadUser();

  @override
  Future<Result<Summary>> loadSummary() => _store.loadSummary();

  @override
  Future<Result<void>> logout() async {
    await _store.clearSession();
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> setPassword({required String password}) =>
      _store.setPassword(password: password);

  @override
  bool get isDarkTheme => _theme.value == ThemeMode.dark;

  @override
  Future<void> setDarkTheme(bool value) async {
    _theme.value = value ? ThemeMode.dark : ThemeMode.light;
    await _storage.saveThemeMode(value ? 'dark' : 'light');
  }

  @override
  bool get isLargeText => _largeText.value;

  @override
  Future<void> setLargeText(bool value) async {
    _largeText.value = value;
    await _storage.saveLargeText(value);
  }

  @override
  bool get isHighContrast => _highContrast.value;

  @override
  Future<void> setHighContrast(bool value) async {
    _highContrast.value = value;
    await _storage.saveHighContrast(value);
  }
}
