import 'package:core/core.dart';
import 'package:flutter/foundation.dart';

import 'server_support.dart';
import 'support_coordinator.dart';
import 'ticket.dart';
import 'ticket_store.dart';

class SupportViewModel extends ChangeNotifier {
  SupportViewModel({
    required ServerSupport server,
    required SupportCoordinator coordinator,
    required TicketStore store,
    SupportDraft? draft,
  })  : _server = server,
        _coordinator = coordinator,
        _store = store,
        _transactionId = draft?.transactionId {
    _faq = _server.loadFaq();
    final draftedSubject = draft?.subject;
    if (draftedSubject != null && subjects.contains(draftedSubject)) {
      _subject = draftedSubject;
    }
    _initialMessage = draft?.message ?? '';
  }

  final ServerSupport _server;
  final SupportCoordinator _coordinator;
  final TicketStore _store;

  static const List<String> subjects = [
    'Dúvida sobre recarga',
    'Recarga não apareceu',
    'Outro assunto',
  ];

  List<FaqItem> _faq = const [];
  List<SupportTicket> _tickets = const [];
  String _subject = subjects.first;
  String _initialMessage = '';
  String? _transactionId;
  SupportTicket? _lastTicket;
  String? _error;
  bool _submitting = false;
  bool _loadingTickets = true;

  List<FaqItem> get faq => _faq;
  List<SupportTicket> get tickets => List.unmodifiable(_tickets);
  String get subject => _subject;
  String get initialMessage => _initialMessage;
  String? get transactionId => _transactionId;
  SupportTicket? get lastTicket => _lastTicket;
  String? get protocol => _lastTicket?.protocol;
  String? get error => _error;
  bool get isSubmitting => _submitting;
  bool get isLoadingTickets => _loadingTickets;

  Future<void> loadTickets() async {
    _tickets = await _store.load();
    _loadingTickets = false;
    notifyListeners();
  }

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
    _lastTicket = null;
    notifyListeners();

    final protocol = await _server.openTicket(subject: _subject, message: text);
    final ticket = SupportTicket(
      protocol: protocol,
      subject: _subject,
      message: text,
      createdAt: DateTime.now(),
      transactionId: _transactionId,
    );
    _tickets = [ticket, ..._tickets];
    _lastTicket = ticket;
    _initialMessage = '';
    _transactionId = null;
    await _store.save(_tickets);

    _submitting = false;
    notifyListeners();
  }

  Future<void> openChat(SupportTicket ticket) async {
    if (ticket.status == TicketStatus.open) {
      await _setStatus(ticket.protocol, TicketStatus.analyzing);
    }
    _coordinator.goToChat(ticket.protocol);
  }

  Future<void> resolve(SupportTicket ticket) =>
      _setStatus(ticket.protocol, TicketStatus.resolved);

  Future<void> _setStatus(String protocol, TicketStatus status) async {
    _tickets = [
      for (final ticket in _tickets)
        ticket.protocol == protocol ? ticket.copyWith(status: status) : ticket,
    ];
    if (_lastTicket?.protocol == protocol) {
      _lastTicket = _lastTicket!.copyWith(status: status);
    }
    await _store.save(_tickets);
    notifyListeners();
  }

  String formatTicketDate(SupportTicket ticket) =>
      BrFormat.dateTime(ticket.createdAt);

  void goBack() => _coordinator.goBack();
}
