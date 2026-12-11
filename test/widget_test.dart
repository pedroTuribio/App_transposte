import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_transporte_app/app/app_navigator.dart';
import 'package:meu_transporte_app/app/receipt_share.dart';
import 'package:meu_transporte_app/scenes/design_system_showcase/design_system_showcase_coordinator.dart';
import 'package:meu_transporte_app/scenes/design_system_showcase/design_system_showcase_view.dart';
import 'package:meu_transporte_app/scenes/design_system_showcase/design_system_showcase_view_model.dart';
import 'package:meu_transporte_app/scenes/design_system_showcase/server_design_system_showcase.dart';
import 'package:meu_transporte_app/scenes/home/home_coordinator.dart';
import 'package:meu_transporte_app/scenes/home/home_view.dart';
import 'package:meu_transporte_app/scenes/home/home_view_model.dart';
import 'package:meu_transporte_app/scenes/home/server_home.dart';
import 'package:meu_transporte_app/scenes/login/server_login.dart';
import 'package:meu_transporte_app/scenes/profile/profile_coordinator.dart';
import 'package:meu_transporte_app/scenes/profile/profile_view.dart';
import 'package:meu_transporte_app/scenes/profile/profile_view_model.dart';
import 'package:meu_transporte_app/scenes/profile/server_profile.dart';
import 'package:meu_transporte_app/scenes/support/server_support.dart';
import 'package:meu_transporte_app/scenes/support/support_coordinator.dart';
import 'package:meu_transporte_app/scenes/support/support_view.dart';
import 'package:meu_transporte_app/scenes/support/support_view_model.dart';
import 'package:meu_transporte_app/scenes/support/ticket.dart';
import 'package:meu_transporte_app/scenes/support/ticket_store.dart';
import 'package:meu_transporte_app/scenes/support_chat/server_support_chat.dart';
import 'package:meu_transporte_app/scenes/support_chat/support_chat_coordinator.dart';
import 'package:meu_transporte_app/scenes/support_chat/support_chat_view.dart';
import 'package:meu_transporte_app/scenes/support_chat/support_chat_view_model.dart';
import 'package:meu_transporte_app/scenes/transactions/server_transactions.dart';
import 'package:meu_transporte_app/scenes/transactions/transactions_coordinator.dart';
import 'package:meu_transporte_app/scenes/transactions/transactions_view.dart';
import 'package:meu_transporte_app/scenes/transactions/transactions_view_model.dart';
import 'package:qr_flutter/qr_flutter.dart';

class _FakeServerHome implements ServerHome {
  double balance = 65.0;
  final List<Transaction> items = [
    Transaction(
      id: '1',
      description: 'Passagem - Linha 101',
      amount: 5.0,
      type: TransactionType.trip,
      date: DateTime(2026, 11, 20, 7, 25),
    ),
  ];
  bool shouldFailRecharge = false;

  @override
  Future<void> clearSession() async {}

  @override
  Future<Result<Summary>> loadSummary() async => Success(
        Summary(
          balance: Balance(amount: balance),
          holderName: 'Pedro',
          cardNumber: '2026 0010 1001 4821',
        ),
      );

  @override
  Future<Result<List<Transaction>>> loadTransactions() async =>
      Success(List<Transaction>.from(items));

  @override
  Future<Result<RechargeResult>> recharge({
    required double amount,
    required String method,
  }) async {
    if (shouldFailRecharge) {
      return const Failure(AppException('Falha na recarga'));
    }
    balance += amount;
    final tx = Transaction(
      id: '100',
      description: 'Recarga $method',
      amount: amount,
      type: TransactionType.recharge,
      date: DateTime.now(),
    );
    items.insert(0, tx);
    return Success(
      RechargeResult(balance: Balance(amount: balance), transaction: tx),
    );
  }
}

class _FakeServerTransactions implements ServerTransactions {
  const _FakeServerTransactions();

  @override
  Future<Result<List<Transaction>>> loadTransactions() async {
    final now = DateTime.now();
    return Success([
      Transaction(
        id: '1',
        description: 'Recarga Pix',
        amount: 50,
        type: TransactionType.recharge,
        date: DateTime(now.year, now.month, 20, 10, 30),
      ),
      Transaction(
        id: '2',
        description: 'Passagem - Linha 101',
        amount: 5,
        type: TransactionType.trip,
        date: DateTime(now.year, now.month, 18, 8, 10),
      ),
      Transaction(
        id: '3',
        description: 'Recarga Cartão',
        amount: 20,
        type: TransactionType.recharge,
        date: DateTime(now.year, now.month - 1, 5, 9, 0),
      ),
    ]);
  }

  @override
  Future<void> clearSession() async {}
}

class _FakeServerProfile implements ServerProfile {
  String? savedPassword;
  bool shouldFail = false;
  bool largeText = false;
  bool highContrast = false;

  @override
  Future<Result<User>> loadUser() async => const Success(
        User(
          id: '1',
          name: 'Pedro',
          email: 'pedro@gmail.com',
          cpf: '39053344705',
          registration: '202600101',
        ),
      );

  @override
  Future<Result<void>> logout() async => const Success<void>(null);

  @override
  Future<Result<void>> setPassword({required String password}) async {
    if (shouldFail) {
      return const Failure<void>(AppException('Falha ao salvar senha'));
    }
    savedPassword = password;
    return const Success<void>(null);
  }

  @override
  bool get isDarkTheme => false;

  @override
  Future<void> setDarkTheme(bool value) async {}

  @override
  bool get isLargeText => largeText;

  @override
  Future<void> setLargeText(bool value) async => largeText = value;

  @override
  bool get isHighContrast => highContrast;

  @override
  Future<void> setHighContrast(bool value) async => highContrast = value;
}

class _FakeServerSupport implements ServerSupport {
  const _FakeServerSupport();

  @override
  List<FaqItem> loadFaq() => const [
        FaqItem(question: 'Como funciona?', answer: 'É uma demonstração.'),
      ];

  @override
  Future<String> openTicket({
    required String subject,
    required String message,
  }) async {
    return 'SUP-123456';
  }
}

class _FakeServerSupportChat implements ServerSupportChat {
  const _FakeServerSupportChat();

  @override
  List<ChatMessage> initialMessages({required String protocol}) => [
        ChatMessage(
          text: 'Olá! Protocolo $protocol.',
          sender: ChatSender.attendant,
          time: DateTime(2026, 11, 27, 10, 0),
        ),
      ];

  @override
  Future<String> reply({required String message}) async {
    return 'Resposta: $message';
  }
}

void main() {
  test('Navegação possui as abas Cartão, Perfil e Design System', () {
    expect(AppRoutes.tabs,
        [AppRoutes.home, AppRoutes.profile, AppRoutes.showcase]);
    expect(appNavItems.map((item) => item.label).toList(),
        ['Cartão', 'Perfil', 'Design System']);
    expect(AppRoutes.support, '/support');
    expect(AppRoutes.supportChat, '/support/chat');
    expect(AppRoutes.transactions, '/transactions');
  });

  test('CPFs de Pedro e Brunna são válidos e mapeados corretamente', () {
    expect(CpfUtils.isValid('390.533.447-05'), isTrue);
    expect(CpfUtils.isValid('482.915.730-50'), isTrue);
    expect(emailFromCpf('390.533.447-05'), 'pedro@gmail.com');
    expect(emailFromCpf('482.915.730-50'), 'brunna@gmail.com');
  });

  test('HomeViewModel.recharge atualiza saldo e histórico ao concluir',
      () async {
    final server = _FakeServerHome();
    final vm = HomeViewModel(
      server: server,
      coordinator: const HomeCoordinator(),
    );
    await vm.load();
    expect(vm.balanceText, 'R\$ 65,00');

    final res = await vm.recharge(amount: 50, method: 'Pix');
    expect(res.isSuccess, isTrue);
    expect(vm.balanceText, 'R\$ 115,00');
    expect(vm.transactions.first.description, 'Recarga Pix');
    expect(vm.transactions.first.isRecharge, isTrue);
  });

  test('Planejador de saldo estima passagens e sugere recarga', () async {
    final server = _FakeServerHome()
      ..balance = 12
      ..items.addAll([
        Transaction(
          id: '90',
          description: 'Passagem - Linha 101',
          amount: 5,
          type: TransactionType.trip,
          date: DateTime.now(),
        ),
        Transaction(
          id: '91',
          description: 'Passagem - Linha 204',
          amount: 5,
          type: TransactionType.trip,
          date: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ]);
    final vm = HomeViewModel(
      server: server,
      coordinator: const HomeCoordinator(),
    );
    await vm.load();

    expect(vm.averageFare, closeTo(5, 0.001));
    expect(vm.estimatedTrips, 2);
    expect(vm.isLowBalance, isTrue);
    expect(vm.shouldSuggestRecharge, isTrue);
    expect(vm.suggestedRecharge, greaterThan(0));
    expect(vm.plannerHeadline, '≈ 2 passagens');
    expect(vm.lowBalanceMessage, contains('passagens'));
  });

  testWidgets('Home mostra alerta de saldo baixo e abre recarga sugerida',
      (tester) async {
    final server = _FakeServerHome()
      ..balance = 12
      ..items.addAll([
        Transaction(
          id: '90',
          description: 'Passagem - Linha 101',
          amount: 5,
          type: TransactionType.trip,
          date: DateTime.now(),
        ),
      ]);
    final vm = HomeViewModel(
      server: server,
      coordinator: const HomeCoordinator(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: HomeView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Planejador de saldo'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Planejador de saldo'), findsOneWidget);
    expect(find.text('Saldo baixo', skipOffstage: false), findsWidgets);
    final rechargeNow = find.text('Recarregar agora', skipOffstage: false);
    expect(rechargeNow, findsOneWidget);

    await tester.ensureVisible(rechargeNow);
    await tester.pumpAndSettle();
    await tester.tap(rechargeNow);
    await tester.pumpAndSettle();

    expect(find.text('Recarregar cartão'), findsOneWidget);
    expect(find.text('50,00'), findsNothing);
    expect(find.text('10,00'), findsWidgets);
  });

  test('Comprovante e CSV são gerados para compartilhamento', () {
    final transaction = Transaction(
      id: '100',
      description: 'Recarga Pix',
      amount: 50,
      type: TransactionType.recharge,
      date: DateTime(2026, 12, 4, 10, 30),
    );
    final receipt = receiptShareText(
      transaction: transaction,
      balanceAfter: 115,
    );
    expect(receipt, contains('Comprovante de recarga'));
    expect(receipt, contains('R\$ 50,00'));
    expect(receipt, contains('#100'));
    expect(receipt, contains('Saldo após: R\$ 115,00'));

    final csv = transactionsCsv([
      transaction,
      Transaction(
        id: '101',
        description: 'Passagem - Linha 101',
        amount: 5,
        type: TransactionType.trip,
        date: DateTime(2026, 12, 3, 7, 20),
      ),
    ]);
    expect(csv.split('\n').first, 'Data;Tipo;Descricao;Valor (R\$);ID');
    expect(csv, contains('"Recarga Pix"'));
    expect(csv, contains('50,00;"100"'));
    expect(csv, contains('-5,00;"101"'));
  });

  testWidgets('Fluxo de recarga na HomeView atualiza saldo e histórico',
      (tester) async {
    final server = _FakeServerHome();
    final vm = HomeViewModel(
      server: server,
      coordinator: const HomeCoordinator(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: HomeView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('R\$ 65,00'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ver extrato completo'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Ver extrato completo'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recarga'));
    await tester.pumpAndSettle();

    expect(find.text('Recarregar cartão'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    await tester.tap(find.text('R\$ 50,00'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();

    expect(find.text('Recarga concluída'), findsOneWidget);
    expect(find.text('Método'), findsOneWidget);
    expect(find.text('#100'), findsOneWidget);
    await tester.ensureVisible(find.text('Fechar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    expect(find.text('R\$ 115,00'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Recarga Pix'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Recarga Pix'), findsOneWidget);

    await tester.tap(find.text('Recarga Pix'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes da recarga'), findsOneWidget);
    expect(find.text('#100'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
  });

  testWidgets('Recarga com cartão exige dados antes de concluir',
      (tester) async {
    final server = _FakeServerHome();
    final vm = HomeViewModel(
      server: server,
      coordinator: const HomeCoordinator(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: HomeView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cartão de Crédito'));
    await tester.pumpAndSettle();

    expect(find.text('Dados do cartão (simulados)'), findsOneWidget);
    expect(find.byType(QrImageView), findsNothing);

    await tester.tap(find.text('R\$ 50,00'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar recarga'));
    await tester.pumpAndSettle();

    expect(find.text('Informe os 16 dígitos do cartão.'), findsOneWidget);
    expect(find.text('R\$ 65,00'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '4111111111111111');
    await tester.pumpAndSettle();
    expect(find.text('4111 1111 1111 1111'), findsOneWidget);
    expect(find.text('Visa'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(2), '1229');
    await tester.enterText(find.byType(TextField).at(3), '123');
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

    expect(find.text('R\$ 115,00'), findsOneWidget);
  });

  testWidgets('Showcase do Design System exibe tokens e componentes',
      (tester) async {
    final vm = DesignSystemShowcaseViewModel(
      server: const ServerDesignSystemShowcaseImpl(),
      coordinator: const DesignSystemShowcaseCoordinator(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: DesignSystemShowcaseView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Design System Yellow'), findsOneWidget);
    expect(find.text('Cores'), findsOneWidget);
    final data = vm.data;
    expect(data, isNotNull);
    expect(data!.colorGroups, isNotEmpty);
    expect(data.typography, isNotEmpty);
    expect(data.shadows, isNotEmpty);
  });

  testWidgets('Suporte abre chamado e mostra protocolo', (tester) async {
    final store = InMemoryTicketStore();
    final vm = SupportViewModel(
      server: const _FakeServerSupport(),
      coordinator: const SupportCoordinator(),
      store: store,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: SupportView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ajuda e suporte'), findsOneWidget);
    expect(vm.faq.first.question, 'Como funciona?');

    await tester.tap(find.text('Outro assunto'));
    await tester.pumpAndSettle();
    expect(vm.subject, 'Outro assunto');

    await tester.enterText(
      find.byType(TextField),
      'Saldo não atualizou após recarga',
    );
    await tester.ensureVisible(find.text('Abrir chamado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir chamado'));
    await tester.pumpAndSettle();

    expect(find.text('Protocolo: SUP-123456'), findsOneWidget);
    expect(find.text('Conversar com atendente'), findsOneWidget);
    expect(find.text('Meus chamados'), findsOneWidget);
    expect(vm.tickets.length, 1);
    expect(vm.tickets.first.status, TicketStatus.open);
    final saved = await store.load();
    expect(saved.length, 1);
    expect(saved.first.protocol, 'SUP-123456');
  });

  testWidgets('Chamado contextual pré-preenche assunto e recarga',
      (tester) async {
    final store = InMemoryTicketStore();
    final vm = SupportViewModel(
      server: const _FakeServerSupport(),
      coordinator: const SupportCoordinator(),
      store: store,
      draft: const SupportDraft(
        subject: 'Dúvida sobre recarga',
        message: 'Tenho uma dúvida sobre a recarga #100.',
        transactionId: '100',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: SupportView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chamado sobre a recarga #100'), findsOneWidget);
    expect(find.text('Tenho uma dúvida sobre a recarga #100.'), findsOneWidget);
    expect(vm.subject, 'Dúvida sobre recarga');

    await tester.ensureVisible(find.text('Abrir chamado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir chamado'));
    await tester.pumpAndSettle();

    expect(vm.tickets.single.transactionId, '100');
    expect(vm.tickets.single.status, TicketStatus.open);

    await tester.ensureVisible(find.text('Resolver'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resolver'));
    await tester.pumpAndSettle();

    expect(vm.tickets.single.status, TicketStatus.resolved);
    final saved = await store.load();
    expect(saved.single.status, TicketStatus.resolved);
  });

  testWidgets('Chat de suporte responde usando o protocolo', (tester) async {
    final vm = SupportChatViewModel(
      server: const _FakeServerSupportChat(),
      coordinator: const SupportChatCoordinator(),
      protocol: 'SUP-155117',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: SupportChatView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Protocolo SUP-155117 · Online'), findsOneWidget);
    expect(find.text('Olá! Protocolo SUP-155117.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Saldo não atualizou');
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();

    expect(find.text('Resposta: Saldo não atualizou'), findsOneWidget);
    expect(vm.messages.length, 3);
  });

  test('Extrato filtra por tipo e mês e calcula totais', () async {
    final vm = TransactionsViewModel(
      server: const _FakeServerTransactions(),
      coordinator: const TransactionsCoordinator(),
    );
    await vm.load();

    expect(vm.resultCount, 3);
    expect(vm.totalInText, 'R\$ 70,00');
    expect(vm.totalOutText, 'R\$ 5,00');

    vm.selectType('Passagens');
    expect(vm.resultCount, 1);
    expect(vm.totalInText, 'R\$ 0,00');

    final now = DateTime.now();
    vm.selectType('Todos');
    vm.selectMonth(DateTime(now.year, now.month - 1));
    expect(vm.resultCount, 1);
    expect(vm.grouped.keys.toList(), [
      BrFormat.monthLabel(DateTime(now.year, now.month - 1)),
    ]);

    vm.clearFilters();
    expect(vm.hasFilters, isFalse);
    expect(vm.resultCount, 3);
  });

  testWidgets('Extrato completo filtra, mostra vazio e abre detalhe',
      (tester) async {
    final vm = TransactionsViewModel(
      server: const _FakeServerTransactions(),
      coordinator: const TransactionsCoordinator(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: TransactionsView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Extrato completo'), findsOneWidget);
    expect(find.text('Movimentações (3)'), findsOneWidget);
    expect(find.text('Recarga Pix'), findsOneWidget);
    expect(find.text('Passagem - Linha 101'), findsOneWidget);

    await tester.tap(find.text('Passagens'));
    await tester.pumpAndSettle();
    expect(find.text('Movimentações (1)'), findsOneWidget);
    expect(find.text('1 movimentação no filtro'), findsOneWidget);
    expect(find.text('Recarga Pix'), findsNothing);
    expect(find.text('Passagem - Linha 101'), findsOneWidget);

    await tester.tap(find.text('Limpar filtros').first);
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final emptyMonth = DateTime(now.year, now.month - 3);
    await tester.ensureVisible(find.text(BrFormat.monthLabel(emptyMonth)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(BrFormat.monthLabel(emptyMonth)));
    await tester.pumpAndSettle();
    expect(
        find.text('Nenhuma movimentação com esses filtros.'), findsOneWidget);

    await tester.tap(find.text('Limpar filtros').first);
    await tester.pumpAndSettle();
    expect(find.text('Movimentações (3)'), findsOneWidget);

    await tester.tap(find.text('Recarga Pix'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes da recarga'), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes da recarga'), findsNothing);
  });

  test('Perfil valida e salva nova senha', () async {
    final server = _FakeServerProfile();
    final vm = ProfileViewModel(
      server: server,
      coordinator: const ProfileCoordinator(),
    );
    await vm.load();

    expect(vm.validateNewPassword(''), 'Informe a nova senha.');
    expect(vm.validateNewPassword('12345'),
        'A senha deve ter ao menos 6 caracteres.');
    expect(
        vm.validateConfirmation('123456', '654321'), 'As senhas não conferem.');

    expect(await vm.saveNewPassword(password: '123456'), isTrue);
    expect(server.savedPassword, '123456');
    expect(vm.passwordFormError, isNull);

    server.shouldFail = true;
    expect(await vm.saveNewPassword(password: 'abcdef'), isFalse);
    expect(vm.passwordFormError, 'Falha ao salvar senha');

    await vm.toggleLargeText(true);
    await vm.toggleHighContrast(true);
    expect(vm.isLargeText, isTrue);
    expect(vm.isHighContrast, isTrue);
    expect(server.largeText, isTrue);
    expect(server.highContrast, isTrue);
  });

  testWidgets('Perfil abre sheet e cria nova senha', (tester) async {
    final server = _FakeServerProfile();
    final vm = ProfileViewModel(
      server: server,
      coordinator: const ProfileCoordinator(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YellowTheme.light,
        home: ProfileView(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Criar nova senha'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Criar nova senha'), findsOneWidget);
    await tester.tap(find.text('Criar nova senha'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar nova senha'), findsOneWidget);

    await tester.tap(find.text('Salvar nova senha'));
    await tester.pumpAndSettle();
    expect(find.text('Informe a nova senha.'), findsOneWidget);
    expect(find.text('Confirme a nova senha.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '123456');
    await tester.enterText(find.byType(TextField).at(1), '654321');
    await tester.tap(find.text('Salvar nova senha'));
    await tester.pumpAndSettle();
    expect(find.text('As senhas não conferem.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.text('Salvar nova senha'));
    await tester.pumpAndSettle();

    expect(server.savedPassword, '123456');
    expect(find.text('Senha atualizada com sucesso.'), findsOneWidget);
    expect(find.text('Salvar nova senha'), findsNothing);
  });
}
