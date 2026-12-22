import 'package:core/core.dart';

import '../../app/local_mode/local_store.dart';
import 'server_login.dart';

class LocalLoginImpl implements ServerLogin {
  const LocalLoginImpl(this._store);

  final LocalStore _store;

  @override
  Future<Result<void>> login({
    required String cpf,
    required String password,
  }) =>
      _store.login(cpf: cpf, password: password);

  @override
  Future<Result<void>> register({
    required String name,
    required String cpf,
    required String password,
    required String cardType,
  }) =>
      _store.register(
          name: name, cpf: cpf, password: password, cardType: cardType);
}
