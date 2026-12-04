import '../../app/app_navigator.dart';
import '../support/ticket.dart';

class HomeCoordinator {
  const HomeCoordinator();

  void goToTab(int index) => AppNavigator.goToTab(index);

  void goToProfile() => AppNavigator.goToTab(1);

  void goToTransactions() =>
      navigatorKey.currentState?.pushNamed(AppRoutes.transactions);

  void goToSupport({SupportDraft? draft}) =>
      navigatorKey.currentState?.pushNamed(AppRoutes.support, arguments: draft);

  void goToLogin() => navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
}
