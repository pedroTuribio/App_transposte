import '../../app/app_navigator.dart';

class TransactionsCoordinator {
  const TransactionsCoordinator();

  void goBack() => navigatorKey.currentState?.maybePop();

  void goToLogin() => navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
}
