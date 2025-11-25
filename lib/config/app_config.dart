import 'environment.dart';

class AppConfig {
  static const String appName = 'LabLink';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  static late AppEnvironmentConfig _environmentConfig;

  static Future<void> initialize(Environment environment) async {
    _environmentConfig = _getConfigForEnvironment(environment);
    EnvironmentConfig.setEnvironment(environment);
  }

  static AppEnvironmentConfig get config => _environmentConfig;

  static AppEnvironmentConfig _getConfigForEnvironment(
    Environment environment,
  ) {
    switch (environment) {
      case Environment.dev:
        return AppEnvironmentConfig.dev();
      case Environment.prod:
        return AppEnvironmentConfig.prod();
    }
  }
}

class AppEnvironmentConfig {
  final String supabaseUrl;
  final String supabaseKey;
  final String apiBaseUrl;
  final bool enableLogging;
  final Duration requestTimeout;

  AppEnvironmentConfig({
    required this.supabaseUrl,
    required this.supabaseKey,
    required this.apiBaseUrl,
    required this.enableLogging,
    required this.requestTimeout,
  });

  factory AppEnvironmentConfig.dev() {
    return AppEnvironmentConfig(
      supabaseUrl: 'https://dev.supabase.co',
      supabaseKey: 'dev-key',
      apiBaseUrl: 'https://api-dev.lablink.local',
      enableLogging: true,
      requestTimeout: const Duration(seconds: 30),
    );
  }

  factory AppEnvironmentConfig.prod() {
    return AppEnvironmentConfig(
      supabaseUrl: 'https://prod.supabase.co',
      supabaseKey: 'prod-key',
      apiBaseUrl: 'https://api.lablink.com',
      enableLogging: false,
      requestTimeout: const Duration(seconds: 60),
    );
  }
}
