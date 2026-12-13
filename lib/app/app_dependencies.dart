import 'package:core/core.dart';
import 'package:flutter/material.dart';

import 'local_mode/local_store.dart';
import 'secure_session_storage.dart';

/// Raiz de composição: cria e expõe as dependências compartilhadas do app.
class AppDependencies {
  AppDependencies._({
    required this.sessionStorage,
    required this.apiClient,
    required this.authRepository,
    required this.balanceRepository,
    required this.userRepository,
    required this.localStore,
    required this.isLocalMode,
    required this.themeController,
    required this.largeTextController,
    required this.highContrastController,
  });

  /// Padrão: carteira_server local (web/desktop/iOS Simulator).
  /// Emulador Android: `--dart-define=API_BASE_URL=http://10.0.2.2:8080`.
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const bool defaultLocalMode =
      bool.fromEnvironment('LOCAL_MODE', defaultValue: false);

  final SessionStorage sessionStorage;
  final ApiClient apiClient;
  final AuthRepository authRepository;
  final BalanceRepository balanceRepository;
  final UserRepository userRepository;
  final LocalStore localStore;
  final bool isLocalMode;
  final ValueNotifier<ThemeMode> themeController;
  final ValueNotifier<bool> largeTextController;
  final ValueNotifier<bool> highContrastController;

  static Future<AppDependencies> create({
    String? baseUrl,
    SessionStorage? sessionStorage,
    ApiClient? apiClient,
    bool? localMode,
  }) async {
    final storage = sessionStorage ?? SecureSessionStorage();
    final api = apiClient ??
        ApiClient(
          baseUrl: baseUrl ?? defaultBaseUrl,
          storage: storage,
        );
    final savedTheme = await storage.readThemeMode();
    final largeText = await storage.readLargeText();
    final highContrast = await storage.readHighContrast();
    return AppDependencies._(
      sessionStorage: storage,
      apiClient: api,
      authRepository: AuthRepository(api),
      balanceRepository: BalanceRepository(api),
      userRepository: UserRepository(api),
      localStore: LocalStore(storage),
      isLocalMode: localMode ?? defaultLocalMode,
      themeController: ValueNotifier<ThemeMode>(
        savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light,
      ),
      largeTextController: ValueNotifier<bool>(largeText),
      highContrastController: ValueNotifier<bool>(highContrast),
    );
  }
}
