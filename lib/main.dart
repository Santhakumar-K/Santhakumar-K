import 'package:flutter/material.dart';
import 'package:lablink/config/environment.dart';
import 'package:lablink/config/theme.dart';
import 'package:lablink/config/router.dart';
import 'package:lablink/constants/app_constants.dart';

void main() {
  EnvironmentConfig.setEnvironment(Environment.dev);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
