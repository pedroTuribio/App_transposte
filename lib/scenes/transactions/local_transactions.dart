import 'package:core/core.dart';

import '../../app/local_mode/local_store.dart';
import 'server_transactions.dart';

class LocalTransactionsImpl implements ServerTransactions {
  const LocalTransactionsImpl(this._store);

  final LocalStore _store;

  @override
  Future<Result<List<Transaction>>> loadTransactions() =>
      _store.loadTransactions();

  @override
  Future<void> clearSession() => _store.clearSession();
}
