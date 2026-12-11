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
  String? _refreshError;
  String? _transactionsError;
  Summary? _summary;
  List<Transaction> _all = const [];
  DateTime? _selectedMonth;
  bool _isRecharging = false;
  bool _isRefreshing = false;
  bool _isOffline = false;
  DateTime? _lastUpdatedAt;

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
  String? get refreshError => _refreshError;
  String? get transactionsError => _transactionsError;
  Summary? get summary => _summary;
  DateTime? get selectedMonth => _selectedMonth;
  bool get isRecharging => _isRecharging;
  bool get isRefreshing => _isRefreshing;
  bool get isOffline => _isOffline;
  DateTime? get lastUpdatedAt => _lastUpdatedAt;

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

  static const double _fallbackFare = 5.0;
  static const int _historyDays = 30;

  List<Transaction> get _trips =>
      _all.where((t) => !t.isRecharge && t.amount > 0).toList();

  double get averageFare {
    final trips = _trips;
    if (trips.isEmpty) return _fallbackFare;
    final total = trips.fold(0.0, (sum, t) => sum + t.amount);
    return total / trips.length;
  }

  double get _recentTripSpend {
    final cutoff = DateTime.now().subtract(const Duration(days: _historyDays));
    return _trips
        .where((t) => t.date.isAfter(cutoff))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get averageDailySpend =>
      _recentTripSpend > 0 ? _recentTripSpend / _historyDays : 0;

  int get estimatedTrips {
    final balance = _summary?.balance.amount ?? 0;
    if (averageFare <= 0) return 0;
    return (balance / averageFare).floor();
  }

  int? get estimatedDays {
    final daily = averageDailySpend;
    if (daily <= 0) return null;
    final balance = _summary?.balance.amount ?? 0;
    return (balance / daily).floor();
  }

  bool get isLowBalance => estimatedTrips <= 5;

  bool get shouldSuggestRecharge =>
      isLowBalance || (estimatedDays != null && estimatedDays! <= 7);

  double get suggestedRecharge {
    final balance = _summary?.balance.amount ?? 0;
    final target =
        averageDailySpend > 0 ? averageDailySpend * 7 : averageFare * 10;
    final needed = target - balance;
    for (final preset in rechargePresets) {
      if (preset >= needed) return preset;
    }
    return rechargePresets.last;
  }

  String get plannerHeadline => '≈ $estimatedTrips passagens';

  String get plannerSubtitle {
    if (estimatedTrips == 0) {
      return 'Saldo insuficiente para uma passagem.';
    }
    final days = estimatedDays;
    if (days == null) return 'Sem histórico recente de passagens.';
    if (days >= 30) return 'Saldo suficiente para mais de um mês.';
    if (days <= 0) return 'O saldo pode acabar hoje.';
    return 'Dá para cerca de $days ${days == 1 ? 'dia' : 'dias'}.';
  }

  String get lowBalanceMessage {
    final days = estimatedDays;
    if (days == null || days > 7) {
      return 'Restam apenas $estimatedTrips '
          '${estimatedTrips == 1 ? 'passagem' : 'passagens'} no seu saldo.';
    }
    if (days <= 1) {
      return 'Seu saldo cobre menos de um dia de uso.';
    }
    return 'Seu saldo pode acabar em cerca de $days dias.';
  }

  Future<void> load() => _load(showLoading: true);

  Future<void> refresh() => _load(showLoading: false);

  Future<void> _load({required bool showLoading}) async {
    if (showLoading) {
      _status = HomeStatus.loading;
      _errorMessage = null;
      _refreshError = null;
      _isOffline = false;
      notifyListeners();
    } else {
      if (_isRefreshing) return;
      _isRefreshing = true;
      notifyListeners();
    }

    final summaryFuture = _server.loadSummary();
    final transactionsFuture = _server.loadTransactions();
    final summaryResult = await summaryFuture;
    final transactionsResult = await transactionsFuture;

    final expired = summaryResult.errorOrNull?.isUnauthorized == true ||
        transactionsResult.errorOrNull?.isUnauthorized == true;
    if (expired) {
      _isRefreshing = false;
      await _server.clearSession();
      _coordinator.goToLogin();
      return;
    }

    _isRefreshing = false;

    if (summaryResult.isFailure) {
      final error = summaryResult.errorOrNull;
      final message = error?.message ?? 'Erro ao carregar saldo';
      _isOffline = error?.isNetwork ?? false;
      if (showLoading || _summary == null) {
        _status = HomeStatus.error;
        _errorMessage = message;
      } else {
        _refreshError = message;
      }
      notifyListeners();
      return;
    }

    _summary = summaryResult.dataOrNull;
    _all = transactionsResult.dataOrNull ?? const [];
    final transactionsError = transactionsResult.errorOrNull;
    _transactionsError = transactionsError?.message;
    _isOffline = transactionsError?.isNetwork ?? false;
    _errorMessage = null;
    _refreshError = null;
    _lastUpdatedAt = DateTime.now();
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
