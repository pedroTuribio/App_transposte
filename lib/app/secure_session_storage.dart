import 'package:core/core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'secure_key_value_store.dart';

/// Persistência local com separação de responsabilidades:
/// - token/e-mail/CPF vão para o armazenamento seguro do dispositivo;
/// - preferências visuais continuam no `shared_preferences`.
class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage({SecureKeyValueStore? secureStore})
      : _secure = secureStore ?? FlutterSecureKeyValueStore();

  static const _tokenKey = 'session.token';
  static const _refreshTokenKey = 'session.refresh_token';
  static const _emailKey = 'session.email';
  static const _cpfKey = 'session.cpf';
  static const _themeKey = 'prefs.theme_mode';
  static const _largeTextKey = 'prefs.large_text';
  static const _highContrastKey = 'prefs.high_contrast';

  final SecureKeyValueStore _secure;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> _readSecure(String key) async {
    try {
      final value = await _secure.read(key);
      if (value != null && value.isNotEmpty) return value;
    } catch (_) {}
    final prefs = await _prefs;
    return prefs.getString('fallback.$key');
  }

  Future<void> _writeSecure(String key, String value) async {
    var storedInSecure = false;
    try {
      await _secure.write(key, value);
      storedInSecure = await _secure.read(key) == value;
    } catch (_) {}
    final prefs = await _prefs;
    if (storedInSecure) {
      await prefs.remove('fallback.$key');
    } else {
      await prefs.setString('fallback.$key', value);
    }
  }

  Future<void> _deleteSecure(String key) async {
    try {
      await _secure.delete(key);
    } catch (_) {}
    final prefs = await _prefs;
    await prefs.remove('fallback.$key');
  }

  /// Move um token antigo salvo em `shared_preferences` para o cofre seguro.
  Future<void> _migrateLegacySession() async {
    final prefs = await _prefs;
    final legacyToken = prefs.getString(_tokenKey);
    if (legacyToken == null || legacyToken.isEmpty) return;

    await _writeSecure(_tokenKey, legacyToken);
    final email = prefs.getString(_emailKey);
    final cpf = prefs.getString(_cpfKey);
    if (email != null && email.isNotEmpty) {
      await _writeSecure(_emailKey, email);
    }
    if (cpf != null && cpf.isNotEmpty) {
      await _writeSecure(_cpfKey, cpf);
    }
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_cpfKey);
  }

  @override
  Future<AuthSession?> readSession() async {
    await _migrateLegacySession();
    final token = await _readSecure(_tokenKey);
    if (token == null || token.isEmpty) return null;
    return AuthSession(
      token: token,
      email: await _readSecure(_emailKey) ?? '',
      cpf: await _readSecure(_cpfKey) ?? '',
      refreshToken: await _readSecure(_refreshTokenKey) ?? '',
    );
  }

  @override
  Future<void> saveSession(AuthSession session) async {
    await _writeSecure(_tokenKey, session.token);
    await _writeSecure(_emailKey, session.email);
    await _writeSecure(_cpfKey, session.cpf);
    if (session.refreshToken.isEmpty) {
      await _deleteSecure(_refreshTokenKey);
    } else {
      await _writeSecure(_refreshTokenKey, session.refreshToken);
    }

    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_cpfKey);
  }

  @override
  Future<void> clearSession() async {
    await _deleteSecure(_tokenKey);
    await _deleteSecure(_refreshTokenKey);
    await _deleteSecure(_emailKey);
    await _deleteSecure(_cpfKey);

    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_cpfKey);
  }

  @override
  Future<String?> readToken() async {
    await _migrateLegacySession();
    return _readSecure(_tokenKey);
  }

  @override
  Future<String?> readThemeMode() async => (await _prefs).getString(_themeKey);

  @override
  Future<void> saveThemeMode(String mode) async =>
      (await _prefs).setString(_themeKey, mode);

  @override
  Future<bool> readLargeText() async =>
      (await _prefs).getBool(_largeTextKey) ?? false;

  @override
  Future<void> saveLargeText(bool value) async =>
      (await _prefs).setBool(_largeTextKey, value);

  @override
  Future<bool> readHighContrast() async =>
      (await _prefs).getBool(_highContrastKey) ?? false;

  @override
  Future<void> saveHighContrast(bool value) async =>
      (await _prefs).setBool(_highContrastKey, value);
}
