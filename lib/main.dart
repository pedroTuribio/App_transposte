import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'app/app_dependencies.dart';
import 'app/app_navigator.dart';
import 'app/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.create();
  runApp(MeuTransporteApp(dependencies: dependencies));
}

class MeuTransporteApp extends StatelessWidget {
  MeuTransporteApp({super.key, required this.dependencies})
      : _navigator = AppNavigator(dependencies);

  final AppDependencies dependencies;
  final AppNavigator _navigator;

  ThemeData _theme(ThemeMode mode, bool highContrast) {
    final base = mode == ThemeMode.dark ? AppTheme.dark : AppTheme.light;
    if (!highContrast) return base;

    final isDark = base.brightness == Brightness.dark;
    final onSurface = isDark ? Colors.white : Colors.black;
    final scheme = base.colorScheme.copyWith(
      onSurface: onSurface,
      surface: isDark ? const Color(0xFF0A0A0A) : Colors.white,
      outline: onSurface,
      primary: YellowColors.yellow500,
      onPrimary: YellowColors.blue900,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? Colors.black : Colors.white,
      textTheme: base.textTheme.apply(
        bodyColor: onSurface,
        displayColor: onSurface,
      ),
      dividerTheme: DividerThemeData(color: onSurface, thickness: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: dependencies.themeController,
      builder: (context, mode, _) => ValueListenableBuilder<bool>(
        valueListenable: dependencies.largeTextController,
        builder: (context, largeText, _) => ValueListenableBuilder<bool>(
          valueListenable: dependencies.highContrastController,
          builder: (context, highContrast, _) => MaterialApp(
            title: 'Meu Transporte',
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            theme: _theme(ThemeMode.light, highContrast),
            darkTheme: _theme(ThemeMode.dark, highContrast),
            themeMode: mode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: _navigator.onGenerateRoute,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: largeText
                    ? const TextScaler.linear(1.2)
                    : TextScaler.noScaling,
              ),
              child: child!,
            ),
          ),
        ),
      ),
    );
  }
}
