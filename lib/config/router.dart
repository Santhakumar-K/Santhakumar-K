import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lablink/constants/route_constants.dart';
import 'package:lablink/screens/splash_screen.dart';
import 'package:lablink/screens/home_screen.dart';
import 'package:lablink/screens/qr_scanner_screen.dart';
import 'package:lablink/screens/profile_screen.dart';
import 'package:lablink/screens/settings_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RouteConstants.splash,
  routes: [
    GoRoute(
      path: RouteConstants.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: RouteConstants.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: RouteConstants.qrScanner,
      builder: (context, state) => const QrScannerScreen(),
    ),
    GoRoute(
      path: RouteConstants.userProfile,
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: RouteConstants.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Error')),
    body: Center(child: Text('Page not found: ${state.uri.path}')),
  ),
);
