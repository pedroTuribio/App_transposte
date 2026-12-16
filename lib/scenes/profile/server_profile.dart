import 'package:core/core.dart';
import 'package:flutter/material.dart';

abstract class ServerProfile {
  Future<Result<User>> loadUser();
  Future<Result<Summary>> loadSummary();

  /// POST /auth/logout + limpeza da sessão local.
  Future<Result<void>> logout();

  Future<Result<void>> setPassword({required String password});

  bool get isDarkTheme;
  Future<void> setDarkTheme(bool value);

  bool get isLargeText;
  Future<void> setLargeText(bool value);

  bool get isHighContrast;
  Future<void> setHighContrast(bool value);
}

class ServerProfileImpl implements ServerProfile {
  const ServerProfileImpl({
    required UserRepository userRepository,
    required BalanceRepository balanceRepository,
    required AuthRepository authRepository,
    required SessionStorage sessionStorage,
    required ValueNotifier<ThemeMode> themeController,
    required ValueNotifier<bool> largeTextController,
    required ValueNotifier<bool> highContrastController,
  })  : _users = userRepository,
        _balance = balanceRepository,
        _auth = authRepository,
        _storage = sessionStorage,
        _theme = themeController,
        _largeText = largeTextController,
        _highContrast = highContrastController;

  final UserRepository _users;
  final BalanceRepository _balance;
  final AuthRepository _auth;
  final SessionStorage _storage;
  final ValueNotifier<ThemeMode> _theme;
  final ValueNotifier<bool> _largeText;
  final ValueNotifier<bool> _highContrast;

  @override
  Future<Result<User>> loadUser() async {
    final result = await _users.getMe();
    if (result is Success<User> && result.data.cpf.isEmpty) {
      // O servidor pode não devolver CPF; usa o salvo no login.
      final session = await _storage.readSession();
      return Success<User>(result.data.copyWith(cpf: session?.cpf ?? ''));
    }
    return result;
  }

  @override
  Future<Result<Summary>> loadSummary() => _balance.getSummary();

  @override
  Future<Result<void>> logout() async {
    final result = await _auth.logout();
    // A sessão local é sempre limpa, mesmo se o servidor estiver offline.
    await _storage.clearSession();
    return result;
  }

  @override
  Future<Result<void>> setPassword({required String password}) =>
      _auth.setPassword(password: password);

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
