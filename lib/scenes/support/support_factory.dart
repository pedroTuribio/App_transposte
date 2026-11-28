import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import 'server_support.dart';
import 'support_coordinator.dart';
import 'support_view.dart';
import 'support_view_model.dart';

class SupportFactory {
  const SupportFactory._();

  static Widget make(AppDependencies dependencies) {
    const ServerSupport server = ServerSupportImpl();
    const coordinator = SupportCoordinator();
    final viewModel = SupportViewModel(server: server, coordinator: coordinator);
    return SupportView(viewModel: viewModel);
  }
}
