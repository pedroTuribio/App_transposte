import 'package:flutter_test/flutter_test.dart';
import 'package:meu_transporte_app/app/local_mode/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/in_memory_session_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Modo local autentica conta demo e persiste recarga', () async {
    final storage = InMemorySessionStorage();
    final store = LocalStore(storage);

    final invalid =
        await store.login(cpf: '390.533.447-05', password: 'errada');
    expect(invalid.isFailure, isTrue);
    expect(invalid.errorOrNull?.isUnauthorized, isTrue);

    final login = await store.login(cpf: '390.533.447-05', password: '123456');
    expect(login.isSuccess, isTrue);
    expect(await storage.readToken(), 'local:39053344705');

    final summary = await store.loadSummary();
    expect(summary.dataOrNull?.holderName, 'Pedro');
    expect(summary.dataOrNull?.balance.amount, 65);

    final recharge = await store.recharge(amount: 50, method: 'Pix');
    expect(recharge.isSuccess, isTrue);
    expect(recharge.dataOrNull?.balance.amount, 115);

    final reloaded = LocalStore(storage);
    final nextSummary = await reloaded.loadSummary();
    expect(nextSummary.dataOrNull?.balance.amount, 115);
    final transactions = await reloaded.loadTransactions();
    expect(transactions.dataOrNull?.first.description, 'Recarga Pix');
  });

  test('Modo local cadastra conta e permite trocar a senha', () async {
    final storage = InMemorySessionStorage();
    final store = LocalStore(storage);

    final registered = await store.register(
      name: 'Maria Teste',
      cpf: '529.982.247-25',
      password: '123456',
    );
    expect(registered.isSuccess, isTrue);

    final user = await store.loadUser();
    expect(user.dataOrNull?.name, 'Maria Teste');
    expect(user.dataOrNull?.cpf, '52998224725');

    final changed = await store.setPassword(password: '654321');
    expect(changed.isSuccess, isTrue);

    await store.clearSession();
    final oldPassword =
        await store.login(cpf: '529.982.247-25', password: '123456');
    expect(oldPassword.isFailure, isTrue);

    final newPassword =
        await store.login(cpf: '529.982.247-25', password: '654321');
    expect(newPassword.isSuccess, isTrue);
  });

  test('Modo local rejeita CPF duplicado', () async {
    final store = LocalStore(InMemorySessionStorage());
    final result = await store.register(
      name: 'Pedro Outro',
      cpf: '390.533.447-05',
      password: '123456',
    );
    expect(result.isFailure, isTrue);
    expect(result.errorOrNull?.statusCode, 409);
  });
}
