import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'ticket.dart';

abstract class TicketStore {
  Future<List<SupportTicket>> load();

  Future<void> save(List<SupportTicket> tickets);
}

class SharedPrefsTicketStore implements TicketStore {
  static const _key = 'support.tickets';

  @override
  Future<List<SupportTicket>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SupportTicket.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(List<SupportTicket> tickets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(tickets.map((ticket) => ticket.toJson()).toList()),
    );
  }
}

class InMemoryTicketStore implements TicketStore {
  InMemoryTicketStore([List<SupportTicket> initial = const []])
      : _tickets = List.of(initial);

  List<SupportTicket> _tickets;

  @override
  Future<List<SupportTicket>> load() async => List.of(_tickets);

  @override
  Future<void> save(List<SupportTicket> tickets) async {
    _tickets = List.of(tickets);
  }
}
