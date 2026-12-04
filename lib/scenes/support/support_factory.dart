import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import 'server_support.dart';
import 'support_coordinator.dart';
import 'support_view.dart';
import 'support_view_model.dart';
import 'ticket.dart';
import 'ticket_store.dart';

class SupportFactory {
  const SupportFactory._();

  static Widget make(
    AppDependencies dependencies, {
    SupportDraft? draft,
  }) {
    const ServerSupport server = ServerSupportImpl();
    const coordinator = SupportCoordinator();
    final viewModel = SupportViewModel(
      server: server,
      coordinator: coordinator,
      store: SharedPrefsTicketStore(),
      draft: draft,
    );
    return SupportView(viewModel: viewModel);
  }
}
