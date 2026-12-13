import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_transporte_app/app/app_dependencies.dart';
import 'package:meu_transporte_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_api.dart';
import 'support/in_memory_session_storage.dart';

void main() {
  testWidgets('Fluxo local: login, saldo e recarga sem servidor',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = InMemorySessionStorage();
    final api = FakeApiServer();
    final client = ApiClient(
      baseUrl: 'http://fake.local',
      storage: storage,
      httpClient: api.client,
    );
    final dependencies = await AppDependencies.create(
      sessionStorage: storage,
      apiClient: client,
      localMode: true,
    );

    await tester.pumpWidget(MeuTransporteApp(dependencies: dependencies));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '390.533.447-05');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Pedro'), findsOneWidget);
    expect(find.text('R\$ 65,00'), findsOneWidget);
    expect(api.loginAttempts, 0);

    await tester.ensureVisible(find.text('Recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('R\$ 50,00'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();

    expect(find.text('Recarga concluída'), findsOneWidget);
    await tester.ensureVisible(find.text('Fechar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(find.text('R\$ 115,00'), findsOneWidget);
    expect(await storage.readToken(), 'local:39053344705');
  });
}
