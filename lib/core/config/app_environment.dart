import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Loads environment variables used to configure the Supabase client.
class AppEnvironment {
  AppEnvironment._({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.redirectHostname,
    required this.itemImageBucket,
    required this.documentBucket,
    required this.enableDebugLogs,
  });

  final String supabaseUrl;
  final String supabaseAnonKey;
  final String? redirectHostname;
  final String itemImageBucket;
  final String documentBucket;
  final bool enableDebugLogs;

  static AppEnvironment? _instance;

  /// Loads variables from `.env` (if present) or from `--dart-define` flags.
  static Future<AppEnvironment> ensureInitialized() async {
    if (_instance != null) {
      return _instance!;
    }

    await _loadEnvFile();

    final supabaseUrl = _readVar('SUPABASE_URL');
    final supabaseAnonKey = _readVar('SUPABASE_ANON_KEY');

    if (supabaseUrl == null || supabaseAnonKey == null) {
      throw MissingSupabaseConfigException();
    }

    final redirectHost = _readVar('SUPABASE_REDIRECT_HOSTNAME');

    _instance = AppEnvironment._(
      supabaseUrl: supabaseUrl,
      supabaseAnonKey: supabaseAnonKey,
      redirectHostname: (redirectHost == null || redirectHost.isEmpty) ? null : redirectHost,
      itemImageBucket: _readVar('ITEM_IMAGE_BUCKET') ?? 'lablink-item-images',
      documentBucket: _readVar('DOCUMENT_BUCKET') ?? 'lablink-documents',
      enableDebugLogs: !kReleaseMode,
    );

    return _instance!;
  }

  static AppEnvironment get instance {
    final env = _instance;
    if (env == null) {
      throw StateError(
        'AppEnvironment is not ready. Call AppEnvironment.ensureInitialized() first.',
      );
    }
    return env;
  }

  static Future<void> _loadEnvFile() async {
    try {
      if (!dotenv.isInitialized) {
        await dotenv.load(fileName: '.env');
      }
    } catch (_) {
      // Allow running without a local .env file as long as values are passed via --dart-define.
    }
  }

  static String? _readVar(String key) {
    final valueFromFile = dotenv.maybeGet(key);
    if (valueFromFile != null && valueFromFile.isNotEmpty) {
      return valueFromFile;
    }

    switch (key) {
      case 'SUPABASE_URL':
        const url = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
        return url.isEmpty ? null : url;
      case 'SUPABASE_ANON_KEY':
        const anon = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
        return anon.isEmpty ? null : anon;
      case 'SUPABASE_REDIRECT_HOSTNAME':
        const redirect = String.fromEnvironment('SUPABASE_REDIRECT_HOSTNAME', defaultValue: '');
        return redirect.isEmpty ? null : redirect;
      case 'ITEM_IMAGE_BUCKET':
        const images = String.fromEnvironment('ITEM_IMAGE_BUCKET', defaultValue: '');
        return images.isEmpty ? null : images;
      case 'DOCUMENT_BUCKET':
        const docs = String.fromEnvironment('DOCUMENT_BUCKET', defaultValue: '');
        return docs.isEmpty ? null : docs;
      default:
        return null;
    }
  }
}

class MissingSupabaseConfigException implements Exception {
  @override
  String toString() =>
      'Supabase configuration is missing. Provide SUPABASE_URL and SUPABASE_ANON_KEY in .env or --dart-define.';
}
