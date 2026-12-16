import 'package:core/core.dart';
import 'package:flutter/foundation.dart';

import 'profile_coordinator.dart';
import 'server_profile.dart';

enum ProfileStatus { loading, ready, error }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required ServerProfile server,
    required ProfileCoordinator coordinator,
  })  : _server = server,
        _coordinator = coordinator,
        _isDark = server.isDarkTheme,
        _isLargeText = server.isLargeText,
        _isHighContrast = server.isHighContrast;

  final ServerProfile _server;
  final ProfileCoordinator _coordinator;

  ProfileStatus _status = ProfileStatus.loading;
  String? _errorMessage;
  User? _user;
  bool _isDark;
  bool _isLargeText;
  bool _isHighContrast;
  bool _isLoggingOut = false;
  bool _isSavingPassword = false;
  String? _passwordFormError;

  ProfileStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isDark => _isDark;
  bool get isLargeText => _isLargeText;
  bool get isHighContrast => _isHighContrast;
  bool get isLoggingOut => _isLoggingOut;
  bool get isSavingPassword => _isSavingPassword;
  String? get passwordFormError => _passwordFormError;

  String get name => _user?.name.isNotEmpty == true ? _user!.name : 'Usuário';
  String get email => _user?.email ?? '';
  String get maskedCpf => CpfUtils.mask(_user?.cpf ?? '');
  String get registration =>
      _user?.registration.isNotEmpty == true ? _user!.registration : '---';
  String _cardType = CardTypes.estudantil;
  String get cardType => _cardType;
  String get benefitLabel => CardTypes.benefitLabel(_cardType);
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.first.isEmpty ? '' : parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  Future<void> load() async {
    _status = ProfileStatus.loading;
    notifyListeners();
    final result = await _server.loadUser();
    if (result is Failure<User>) {
      if (result.error.isUnauthorized) {
        await _server.logout();
        _coordinator.goToLogin();
        return;
      }
      _status = ProfileStatus.error;
      _errorMessage = result.error.message;
    } else {
      _user = result.dataOrNull;
      final summary = await _server.loadSummary();
      final s = summary.dataOrNull;
      if (s != null) _cardType = CardTypes.normalize(s.cardType);
      _status = ProfileStatus.ready;
    }
    notifyListeners();
  }

  Future<void> toggleTheme(bool dark) async {
    _isDark = dark;
    notifyListeners();
    await _server.setDarkTheme(dark);
  }

  Future<void> toggleLargeText(bool value) async {
    _isLargeText = value;
    notifyListeners();
    await _server.setLargeText(value);
  }

  Future<void> toggleHighContrast(bool value) async {
    _isHighContrast = value;
    notifyListeners();
    await _server.setHighContrast(value);
  }

  Future<void> logout() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;
    notifyListeners();
    await _server.logout();
    _isLoggingOut = false;
    notifyListeners();
    _coordinator.goToLogin();
  }

  void onTabSelected(int index) {
    if (index == 1) return;
    _coordinator.goToTab(index);
  }

  void openSupport() => _coordinator.goToSupport();

  String? validateNewPassword(String value) {
    if (value.isEmpty) return 'Informe a nova senha.';
    if (value.length < 6) return 'A senha deve ter ao menos 6 caracteres.';
    return null;
  }

  String? validateConfirmation(String value, String password) {
    if (value.isEmpty) return 'Confirme a nova senha.';
    if (value != password) return 'As senhas não conferem.';
    return null;
  }

  void clearPasswordFormError() {
    if (_passwordFormError == null) return;
    _passwordFormError = null;
    notifyListeners();
  }

  Future<bool> saveNewPassword({required String password}) async {
    if (_isSavingPassword) return false;
    _isSavingPassword = true;
    _passwordFormError = null;
    notifyListeners();

    final result = await _server.setPassword(password: password);
    _isSavingPassword = false;

    if (result is Failure<void>) {
      if (result.error.isUnauthorized) {
        await _server.logout();
        _coordinator.goToLogin();
        return false;
      }
      _passwordFormError = result.error.message;
      notifyListeners();
      return false;
    }

    notifyListeners();
    return true;
  }
}
