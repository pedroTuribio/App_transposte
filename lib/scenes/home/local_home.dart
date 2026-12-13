import 'package:core/core.dart';

import '../../app/local_mode/local_store.dart';
import 'server_home.dart';

class LocalHomeImpl implements ServerHome {
  const LocalHomeImpl(this._store);

  final LocalStore _store;

  @override
  Future<Result<Summary>> loadSummary() => _store.loadSummary();

  @override
  Future<Result<List<Transaction>>> loadTransactions() =>
      _store.loadTransactions();

  @override
  Future<Result<RechargeResult>> recharge({
    required double amount,
    required String method,
  }) =>
      _store.recharge(amount: amount, method: method);

  @override
  Future<void> clearSession() => _store.clearSession();
}
