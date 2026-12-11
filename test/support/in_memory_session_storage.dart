import 'package:core/core.dart';

/// Implementação de [SessionStorage] em memória para testes determinísticos.
class InMemorySessionStorage implements SessionStorage {
  AuthSession? _session;
  String? _themeMode;
  bool _largeText = false;
  bool _highContrast = false;

  @override
  Future<AuthSession?> readSession() async => _session;

  @override
  Future<void> saveSession(AuthSession session) async => _session = session;

  @override
  Future<void> clearSession() async => _session = null;

  @override
  Future<String?> readToken() async => _session?.token;

  @override
  Future<String?> readThemeMode() async => _themeMode;

  @override
  Future<void> saveThemeMode(String mode) async => _themeMode = mode;

  @override
  Future<bool> readLargeText() async => _largeText;

  @override
  Future<void> saveLargeText(bool value) async => _largeText = value;

  @override
  Future<bool> readHighContrast() async => _highContrast;

  @override
  Future<void> saveHighContrast(bool value) async => _highContrast = value;

  void seedSession({
    required String token,
    String email = '',
    String cpf = '',
    String refreshToken = '',
  }) {
    _session = AuthSession(
      token: token,
      email: email,
      cpf: cpf,
      refreshToken: refreshToken,
    );
  }
}
