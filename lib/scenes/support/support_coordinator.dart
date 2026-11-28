import '../../app/app_navigator.dart';

class SupportCoordinator {
  const SupportCoordinator();

  void goBack() => navigatorKey.currentState?.maybePop();

  void goToChat(String protocol) => navigatorKey.currentState?.pushNamed(
        AppRoutes.supportChat,
        arguments: protocol,
      );
}
