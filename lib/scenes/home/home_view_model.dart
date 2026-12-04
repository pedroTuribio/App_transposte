import 'package:core/core.dart';
import 'package:flutter/foundation.dart' hide Summary;

import '../support/ticket.dart';
import 'home_coordinator.dart';
import 'server_home.dart';

enum HomeStatus { loading, ready, error }

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required ServerHome server,
    required HomeCoordinator coordinator,
  })  : _server = server,
        _coordinator = coordinator;

  final ServerHome _server;
  final HomeCoordinator _coordinator;

  HomeStatus _status = HomeStatus.loading;
  String? _errorMessage;
  String? _transactionsError;
  Summary? _summary;
  List<Transaction> _all = const [];
  DateTime? _selectedMonth;
  bool _isRecharging = false;

  static const List<double> rechargePresets = [10, 20, 50, 100];
  static const List<String> rechargeMethods = [
    'Pix',
    'Cartão de Crédito',
    'Cartão de Débito',
  ];

  /// Últimos 6 meses (mais recente primeiro) para os chips de filtro.
  late final List<DateTime> months = _buildMonths();

  HomeStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get transactionsError => _transactionsError;
  Summary? get summary => _summary;
  DateTime? get selectedMonth => _selectedMonth;
  bool get isRecharging => _isRecharging;

  String get balanceText => BrFormat.currency(_summary?.balance.amount ?? 0);
  String get greetingName {
    final name = _summary?.holderName.trim() ?? '';
    return name.isEmpty ? 'Estudante' : name.split(' ').first;
  }

  List<Transaction> get transactions {
    final list = _all.where((t) {
      final m = _selectedMonth;
      return m == null || (t.date.year == m.year && t.date.month == m.month);
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  static List<DateTime> _buildMonths() {
    final now = DateTime.now();
    return List.generate(6, (i) => DateTime(now.year, now.month - i));
  }

  String monthLabel(DateTime month) => BrFormat.monthLabel(month);

  String formatAmount(Transaction t) =>
      '${t.isRecharge ? '+' : '-'} ${BrFormat.currency(t.amount)}';

  String formatDate(Transaction t) => BrFormat.dateTime(t.date);

  Future<void> load() => _load(showLoading: true);

  Future<void> refresh() => _load(showLoading: false);

  Future<void> _load({required bool showLoading}) async {
    if (showLoading) {
      _status = HomeStatus.loading;
      notifyListeners();
    }
    final summaryFuture = _server.loadSummary();
    final transactionsFuture = _server.loadTransactions();
    final summaryResult = await summaryFuture;
    final transactionsResult = await transactionsFuture;

    final expired = summaryResult.errorOrNull?.isUnauthorized == true ||
        transactionsResult.errorOrNull?.isUnauthorized == true;
    if (expired) {
      await _server.clearSession();
      _coordinator.goToLogin();
      return;
    }

    if (summaryResult.isFailure) {
      _status = HomeStatus.error;
      _errorMessage =
          summaryResult.errorOrNull?.message ?? 'Erro ao carregar saldo';
      notifyListeners();
      return;
    }

    _summary = summaryResult.dataOrNull;
    _all = transactionsResult.dataOrNull ?? const [];
    _transactionsError = transactionsResult.errorOrNull?.message;
    _errorMessage = null;
    _status = HomeStatus.ready;
    notifyListeners();
  }

  void selectMonth(DateTime? month) {
    _selectedMonth = month;
    notifyListeners();
  }

  Future<Result<RechargeResult>> recharge({
    required double amount,
    required String method,
  }) async {
    _isRecharging = true;
    notifyListeners();

    final result = await _server.recharge(amount: amount, method: method);
    if (result.errorOrNull?.isUnauthorized == true) {
      _isRecharging = false;
      notifyListeners();
      await _server.clearSession();
      _coordinator.goToLogin();
      return result;
    }

    final data = result.dataOrNull;
    if (data != null) {
      final current = _summary;
      if (current != null) {
        _summary = Summary(
          balance: data.balance,
          cardStatus: current.cardStatus,
          cardType: current.cardType,
          holderName: current.holderName,
          cardNumber: current.cardNumber,
        );
      }
      _all = [data.transaction, ..._all];
      _transactionsError = null;
    }

    _isRecharging = false;
    notifyListeners();
    return result;
  }

  void onTabSelected(int index) {
    if (index == 0) return;
    _coordinator.goToTab(index);
  }

  void onProfileTap() => _coordinator.goToProfile();

  void onStatementTap() => _coordinator.goToTransactions();

  void openSupportForTransaction(Transaction transaction) {
    final amount = BrFormat.currency(transaction.amount);
    final date = BrFormat.dateTime(transaction.date);
    _coordinator.goToSupport(
      draft: SupportDraft(
        subject: 'Dúvida sobre recarga',
        message:
            'Tenho uma dúvida sobre a recarga #${transaction.id} de $amount, realizada em $date. ',
        transactionId: transaction.id,
      ),
    );
  }
}
