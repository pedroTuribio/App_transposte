import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import 'local_transactions.dart';
import 'server_transactions.dart';
import 'transactions_coordinator.dart';
import 'transactions_view.dart';
import 'transactions_view_model.dart';

class TransactionsFactory {
  const TransactionsFactory._();

  static Widget make(AppDependencies dependencies) {
    final server = dependencies.isLocalMode
        ? LocalTransactionsImpl(dependencies.localStore)
        : ServerTransactionsImpl(
            balanceRepository: dependencies.balanceRepository,
            sessionStorage: dependencies.sessionStorage,
          );
    const coordinator = TransactionsCoordinator();
    final viewModel = TransactionsViewModel(
      server: server,
      coordinator: coordinator,
    );
    return TransactionsView(viewModel: viewModel);
  }
}
