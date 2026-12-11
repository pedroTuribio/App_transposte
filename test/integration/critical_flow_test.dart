import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_transporte_app/app/app_dependencies.dart';
import 'package:meu_transporte_app/main.dart';

import '../support/fake_api.dart';
import '../support/in_memory_session_storage.dart';

Future<AppDependencies> _dependencies(
  FakeApiServer api, [
  InMemorySessionStorage? storage,
]) {
  final store = storage ?? InMemorySessionStorage();
  final client = ApiClient(
    baseUrl: 'http://fake.local',
    storage: store,
    httpClient: api.client,
  );
  return AppDependencies.create(sessionStorage: store, apiClient: client);
}

/// Inicia o app e avança o delay do splash até a tela de login/home.
Future<void> _boot(WidgetTester tester, AppDependencies dependencies) async {
  await tester.pumpWidget(MeuTransporteApp(dependencies: dependencies));
  await tester.pump(const Duration(milliseconds: 1000));
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester, String password) async {
  await tester.enterText(find.byType(TextField).at(0), '390.533.447-05');
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Fluxo crítico: login, saldo, recarga e comprovante',
      (tester) async {
    final api = FakeApiServer();
    final storage = InMemorySessionStorage();
    final dependencies = await _dependencies(api, storage);

    await _boot(tester, dependencies);
    expect(find.text('Bem-vindo de volta'), findsOneWidget);

    await _login(tester, FakeApiServer.userPassword);

    expect(find.text('Olá, Pedro'), findsOneWidget);
    expect(find.text('R\$ 65,00'), findsOneWidget);
    expect(await storage.readToken(), FakeApiServer.token);

    await tester.ensureVisible(find.text('Recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recarga'));
    await tester.pumpAndSettle();

    expect(find.text('Recarregar cartão'), findsOneWidget);
    await tester.tap(find.text('R\$ 50,00'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();

    expect(find.text('Recarga concluída'), findsOneWidget);
    expect(find.text('Método'), findsOneWidget);
    await tester.ensureVisible(find.text('Fechar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
    await tester.pumpAndSettle();

    expect(find.text('R\$ 115,00'), findsOneWidget);
    expect(api.balance, 115);

    await tester.scrollUntilVisible(
      find.text('Recarga Pix'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Recarga Pix'), findsWidgets);
  });

  testWidgets('Access token expirado é renovado automaticamente',
      (tester) async {
    final api = FakeApiServer();
    final storage = InMemorySessionStorage();
    final dependencies = await _dependencies(api, storage);

    await _boot(tester, dependencies);
    await _login(tester, FakeApiServer.userPassword);

    expect(find.text('Olá, Pedro'), findsOneWidget);
    final savedSession = await storage.readSession();
    expect(savedSession?.refreshToken, FakeApiServer.refreshToken);

    api.expireAccessToken();
    await tester.tap(find.text('Atualizar'));
    await tester.pumpAndSettle();

    expect(api.refreshCount, 1);
    expect(await storage.readToken(), api.accessToken);
    expect(
        (await storage.readSession())?.refreshToken, api.currentRefreshToken);
    expect(find.text('R\$ 65,00'), findsOneWidget);
    expect(find.text('Saldos atualizados.'), findsOneWidget);
    expect(find.text('Olá, Pedro'), findsOneWidget);
  });

  testWidgets('Login inválido mantém o usuário na tela de login',
      (tester) async {
    final api = FakeApiServer();
    final dependencies = await _dependencies(api);

    await _boot(tester, dependencies);
    await _login(tester, 'senha-errada');

    expect(find.text('CPF ou senha inválidos.'), findsOneWidget);
    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(api.loginAttempts, 1);
  });

  testWidgets('Sessão expirada limpa o token e volta para o login',
      (tester) async {
    final api = FakeApiServer();
    final storage = InMemorySessionStorage()
      ..seedSession(
        token: 'token-expirado',
        email: FakeApiServer.userEmail,
        cpf: '39053344705',
      );
    final dependencies = await _dependencies(api, storage);

    await _boot(tester, dependencies);

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(await storage.readToken(), isNull);
  });
}
