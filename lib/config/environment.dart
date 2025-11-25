enum Environment { dev, prod }

class EnvironmentConfig {
  static const String _devSupabaseUrl = 'https://dev-supabase.example.com';
  static const String _devSupabaseKey = 'dev-key-example';
  static const String _prodSupabaseUrl = 'https://prod-supabase.example.com';
  static const String _prodSupabaseKey = 'prod-key-example';

  static Environment _environment = Environment.dev;

  static void setEnvironment(Environment env) {
    _environment = env;
  }

  static Environment get environment => _environment;

  static String get supabaseUrl {
    return _environment == Environment.dev ? _devSupabaseUrl : _prodSupabaseUrl;
  }

  static String get supabaseKey {
    return _environment == Environment.dev ? _devSupabaseKey : _prodSupabaseKey;
  }

  static bool get isDev => _environment == Environment.dev;
  static bool get isProd => _environment == Environment.prod;
}
