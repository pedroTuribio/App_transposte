import '../../app/app_navigator.dart';

class SupportChatCoordinator {
  const SupportChatCoordinator();

  void goBack() => navigatorKey.currentState?.maybePop();
}
