import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import 'server_support_chat.dart';
import 'support_chat_coordinator.dart';
import 'support_chat_view.dart';
import 'support_chat_view_model.dart';

class SupportChatFactory {
  const SupportChatFactory._();

  static Widget make(
    AppDependencies dependencies, {
    required String protocol,
  }) {
    const ServerSupportChat server = ServerSupportChatImpl();
    const coordinator = SupportChatCoordinator();
    final viewModel = SupportChatViewModel(
      server: server,
      coordinator: coordinator,
      protocol: protocol,
    );
    return SupportChatView(viewModel: viewModel);
  }
}
