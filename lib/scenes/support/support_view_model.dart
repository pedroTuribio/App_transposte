import 'package:flutter/foundation.dart';

import 'server_support.dart';
import 'support_coordinator.dart';

class SupportViewModel extends ChangeNotifier {
  SupportViewModel({
    required ServerSupport server,
    required SupportCoordinator coordinator,
  })  : _server = server,
        _coordinator = coordinator {
    _faq = _server.loadFaq();
  }

  final ServerSupport _server;
  final SupportCoordinator _coordinator;

  static const List<String> subjects = [
    'Dúvida sobre recarga',
    'Recarga não apareceu',
    'Outro assunto',
  ];

  List<FaqItem> _faq = const [];
  String _subject = subjects.first;
  String? _protocol;
  String? _error;
  bool _submitting = false;

  List<FaqItem> get faq => _faq;
  String get subject => _subject;
  String? get protocol => _protocol;
  String? get error => _error;
  bool get isSubmitting => _submitting;

  void selectSubject(String value) {
    _subject = value;
    _error = null;
    notifyListeners();
  }

  void onMessageChanged(String _) {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<void> submit({required String message}) async {
    final text = message.trim();
    if (text.length < 10) {
      _error = 'Descreva o problema com pelo menos 10 caracteres.';
      notifyListeners();
      return;
    }

    _submitting = true;
    _error = null;
    _protocol = null;
    notifyListeners();

    _protocol = await _server.openTicket(subject: _subject, message: text);

    _submitting = false;
    notifyListeners();
  }

  void openChat() {
    final protocol = _protocol;
    if (protocol == null) return;
    _coordinator.goToChat(protocol);
  }

  void goBack() => _coordinator.goBack();
}
