import 'package:core/core.dart';
import 'package:flutter/foundation.dart';

import 'server_transactions.dart';
import 'transactions_coordinator.dart';

enum TransactionsStatus { loading, ready, error }

class TransactionsViewModel extends ChangeNotifier {
  TransactionsViewModel({
    required ServerTransactions server,
    required TransactionsCoordinator coordinator,
  })  : _server = server,
        _coordinator = coordinator;

  final ServerTransactions _server;
  final TransactionsCoordinator _coordinator;

  static const List<String> typeFilters = ['Todos', 'Recargas', 'Passagens'];

  late final List<DateTime> months = _buildMonths();

  TransactionsStatus _status = TransactionsStatus.loading;
  String? _errorMessage;
  List<Transaction> _all = const [];
  String _typeFilter = typeFilters.first;
  DateTime? _selectedMonth;

  TransactionsStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get typeFilter => _typeFilter;
  DateTime? get selectedMonth => _selectedMonth;
  bool get hasFilters =>
      _typeFilter != typeFilters.first || _selectedMonth != null;

  List<Transaction> get _visible {
    final list = _all.where((transaction) {
      final matchesType = switch (_typeFilter) {
        'Recargas' => transaction.isRecharge,
        'Passagens' => !transaction.isRecharge,
        _ => true,
      };
      final month = _selectedMonth;
      final matchesMonth = month == null ||
          (transaction.date.year == month.year &&
              transaction.date.month == month.month);
      return matchesType && matchesMonth;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Map<String, List<Transaction>> get grouped {
    final groups = <String, List<Transaction>>{};
    for (final transaction in _visible) {
      groups
          .putIfAbsent(monthLabel(transaction.date), () => <Transaction>[])
          .add(transaction);
    }
    return groups;
  }

  int get resultCount => _visible.length;

  List<Transaction> get visibleTransactions => List.unmodifiable(_visible);

  double get totalIn =>
      _visible.where((t) => t.isRecharge).fold(0.0, (sum, t) => sum + t.amount);

  double get totalOut => _visible
      .where((t) => !t.isRecharge)
      .fold(0.0, (sum, t) => sum + t.amount);

  String get totalInText => BrFormat.currency(totalIn);
  String get totalOutText => BrFormat.currency(totalOut);

  static List<DateTime> _buildMonths() {
    final now = DateTime.now();
    return List.generate(6, (i) => DateTime(now.year, now.month - i));
  }

  String monthLabel(DateTime date) => BrFormat.monthLabel(date);

  String formatAmount(Transaction transaction) =>
      '${transaction.isRecharge ? '+' : '-'} '
      '${BrFormat.currency(transaction.amount)}';

  String formatDate(Transaction transaction) =>
      BrFormat.dateTime(transaction.date);

  Future<void> load() => _load(showLoading: true);

  Future<void> refresh() => _load(showLoading: false);

  Future<void> _load({required bool showLoading}) async {
    if (showLoading) {
      _status = TransactionsStatus.loading;
      notifyListeners();
    }

    final result = await _server.loadTransactions();
    if (result.errorOrNull?.isUnauthorized == true) {
      await _server.clearSession();
      _coordinator.goToLogin();
      return;
    }

    if (result.isFailure) {
      _status = TransactionsStatus.error;
      _errorMessage =
          result.errorOrNull?.message ?? 'Erro ao carregar o extrato.';
      notifyListeners();
      return;
    }

    _all = result.dataOrNull ?? const [];
    _errorMessage = null;
    _status = TransactionsStatus.ready;
    notifyListeners();
  }

  void selectType(String value) {
    if (!typeFilters.contains(value)) return;
    _typeFilter = value;
    notifyListeners();
  }

  void selectMonth(DateTime? month) {
    _selectedMonth = month;
    notifyListeners();
  }

  void clearFilters() {
    _typeFilter = typeFilters.first;
    _selectedMonth = null;
    notifyListeners();
  }

  void goBack() => _coordinator.goBack();
}
