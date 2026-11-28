import 'package:flutter/foundation.dart';

import 'server_support_chat.dart';
import 'support_chat_coordinator.dart';

class SupportChatViewModel extends ChangeNotifier {
  SupportChatViewModel({
    required ServerSupportChat server,
    required SupportChatCoordinator coordinator,
    required String protocol,
  })  : _server = server,
        _coordinator = coordinator,
        _protocol = protocol {
    _messages = _server.initialMessages(protocol: protocol);
  }

  final ServerSupportChat _server;
  final SupportChatCoordinator _coordinator;
  final String _protocol;

  List<ChatMessage> _messages = const [];
  bool _isTyping = false;

  String get protocol => _protocol;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isTyping) return;

    _messages = [
      ..._messages,
      ChatMessage(
        text: trimmed,
        sender: ChatSender.user,
        time: DateTime.now(),
      ),
    ];
    _isTyping = true;
    notifyListeners();

    final reply = await _server.reply(message: trimmed);
    _messages = [
      ..._messages,
      ChatMessage(
        text: reply,
        sender: ChatSender.attendant,
        time: DateTime.now(),
      ),
    ];
    _isTyping = false;
    notifyListeners();
  }

  void goBack() => _coordinator.goBack();
}
