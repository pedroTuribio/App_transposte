import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_transporte_app/scenes/home/home_coordinator.dart';
import 'package:meu_transporte_app/scenes/home/home_view.dart';
import 'package:meu_transporte_app/scenes/home/home_view_model.dart';
import 'package:meu_transporte_app/scenes/home/server_home.dart';

class _ControlledServer implements ServerHome {
  final summary = Completer<Result<Summary>>();
  final transactions = Completer<Result<List<Transaction>>>();

  @override
  Future<Result<Summary>> loadSummary() => summary.future;

  @override
  Future<Result<List<Transaction>>> loadTransactions() => transactions.future;

  @override
  Future<Result<RechargeResult>> recharge({
    required double amount,
    required String method,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> clearSession() async {}
}

class _ToggleServer implements ServerHome {
  bool fail = false;
  bool network = false;

  @override
  Future<Result<Summary>> loadSummary() async {
    if (fail) {
      return Failure(
        AppException(
          network ? 'Não foi possível conectar ao servidor.' : 'Erro interno.',
          isNetwork: network,
        ),
      );
    }
    return const Success(
      Summary(
        balance: Balance(amount: 65),
        holderName: 'Pedro',
        cardNumber: '2026 0010 1001 4821',
      ),
    );
  }

  @override
  Future<Result<List<Transaction>>> loadTransactions() async {
    if (fail) {
      return Failure(
        AppException(
          network ? 'Tempo esgotado. Verifique sua conexão.' : 'Erro interno.',
          isNetwork: network,
        ),
      );
    }
    return const Success<List<Transaction>>([]);
  }

  @override
  Future<Result<RechargeResult>> recharge({
    required double amount,
    required String method,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> clearSession() async {}
}

HomeViewModel _viewModel(ServerHome server) => HomeViewModel(
      server: server,
      coordinator: const HomeCoordinator(),
    );

void main() {
  testWidgets('Home exibe skeleton enquanto os dados carregam', (tester) async {
    final server = _ControlledServer();
    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: HomeView(viewModel: _viewModel(server)),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('home-skeleton')), findsOneWidget);
    expect(find.text('R\$ 65,00'), findsNothing);

    server.summary.complete(
      const Success(
        Summary(
          balance: Balance(amount: 65),
          holderName: 'Pedro',
          cardNumber: '2026 0010 1001 4821',
        ),
      ),
    );
    server.transactions.complete(const Success<List<Transaction>>([]));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-skeleton')), findsNothing);
    expect(find.text('R\$ 65,00'), findsOneWidget);
    expect(find.textContaining('Atualizado às'), findsOneWidget);
  });

  testWidgets('Home offline mostra estado claro e permite tentar novamente',
      (tester) async {
    final server = _ToggleServer()
      ..fail = true
      ..network = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: HomeView(viewModel: _viewModel(server)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Você está sem conexão'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.text('R\$ 65,00'), findsNothing);

    server
      ..fail = false
      ..network = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Você está sem conexão'), findsNothing);
    expect(find.text('R\$ 65,00'), findsOneWidget);
  });

  testWidgets('Atualização mostra sucesso e erro sem perder os dados',
      (tester) async {
    final server = _ToggleServer();
    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: HomeView(viewModel: _viewModel(server)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('R\$ 65,00'), findsOneWidget);

    await tester.tap(find.text('Atualizar'));
    await tester.pumpAndSettle();
    expect(find.text('Saldos atualizados.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    server
      ..fail = true
      ..network = true;
    await tester.tap(find.text('Atualizar'));
    await tester.pumpAndSettle();

    expect(find.text('R\$ 65,00'), findsOneWidget);
    expect(
      find.text('Sem conexão. Exibindo dados anteriores.'),
      findsOneWidget,
    );
    expect(
      find.text('Sem conexão. Exibindo os últimos dados salvos.'),
      findsOneWidget,
    );
  });
}
