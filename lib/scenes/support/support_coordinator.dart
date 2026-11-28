import '../../app/app_navigator.dart';

class SupportCoordinator {
  const SupportCoordinator();

  void goBack() => navigatorKey.currentState?.maybePop();
}
