import 'package:flutter/material.dart';

import '../screens/auth_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/list_screen.dart';
import '../screens/splash_screen.dart';

class AppRouter {
  const AppRouter._();

  static const String splash = '/';
  static const String auth = '/auth';
  static const String dashboard = '/dashboard';
  static const String experiments = '/experiments';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case splash:
        page = const SplashScreen();
        break;
      case auth:
        page = const AuthScreen();
        break;
      case dashboard:
        page = const DashboardScreen();
        break;
      case experiments:
        page = const ExperimentListScreen();
        break;
      default:
        page = const SplashScreen();
    }

    return _AnimatedPageRoute(child: page, settings: settings);
  }
}

class _AnimatedPageRoute extends PageRouteBuilder<void> {
  _AnimatedPageRoute({required Widget child, RouteSettings? settings})
      : super(
          settings: settings,
          pageBuilder: (_, __, ___) => child,
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 320),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final offsetTween = Tween<Offset>(
              begin: const Offset(0.06, 0.02),
              end: Offset.zero,
            );

            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: offsetTween.animate(curved),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
                  child: child,
                ),
              ),
            );
          },
        );
}
