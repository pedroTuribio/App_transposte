import 'package:core/core.dart';

abstract class ServerTransactions {
  Future<Result<List<Transaction>>> loadTransactions();
  Future<void> clearSession();
}

class ServerTransactionsImpl implements ServerTransactions {
  const ServerTransactionsImpl({
    required BalanceRepository balanceRepository,
    required SessionStorage sessionStorage,
  })  : _balance = balanceRepository,
        _storage = sessionStorage;

  final BalanceRepository _balance;
  final SessionStorage _storage;

  @override
  Future<Result<List<Transaction>>> loadTransactions() =>
      _balance.getTransactions();

  @override
  Future<void> clearSession() => _storage.clearSession();
}
