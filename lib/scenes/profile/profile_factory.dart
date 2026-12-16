import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import 'local_profile.dart';
import 'profile_coordinator.dart';
import 'profile_view.dart';
import 'profile_view_model.dart';
import 'server_profile.dart';

class ProfileFactory {
  const ProfileFactory._();

  static Widget make(AppDependencies dependencies) {
    final ServerProfile server = dependencies.isLocalMode
        ? LocalProfileImpl(
            store: dependencies.localStore,
            sessionStorage: dependencies.sessionStorage,
            themeController: dependencies.themeController,
            largeTextController: dependencies.largeTextController,
            highContrastController: dependencies.highContrastController,
          )
        : ServerProfileImpl(
            userRepository: dependencies.userRepository,
            balanceRepository: dependencies.balanceRepository,
            authRepository: dependencies.authRepository,
            sessionStorage: dependencies.sessionStorage,
            themeController: dependencies.themeController,
            largeTextController: dependencies.largeTextController,
            highContrastController: dependencies.highContrastController,
          );
    const coordinator = ProfileCoordinator();
    final viewModel =
        ProfileViewModel(server: server, coordinator: coordinator);
    return ProfileView(viewModel: viewModel);
  }
}
