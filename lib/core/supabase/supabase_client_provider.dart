import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_environment.dart';

/// Singleton wrapper around the Supabase client used across the Flutter app.
class SupabaseClientProvider {
  static SupabaseClient? _client;

  /// Ensures the Supabase client is initialized before use.
  static Future<void> initialize() async {
    if (_client != null) {
      return;
    }

    final env = await AppEnvironment.ensureInitialized();

    final supabase = await Supabase.initialize(
      url: env.supabaseUrl,
      anonKey: env.supabaseAnonKey,
      debug: env.enableDebugLogs,
      authCallbackUrlHostname: (env.redirectHostname != null && env.redirectHostname!.isNotEmpty)
          ? env.redirectHostname
          : null,
      realtimeClientOptions: const RealtimeClientOptions(
        eventsPerSecond: 10,
        logLevel: RealtimeLogLevel.warning,
      ),
    );

    _client = supabase.client;
  }

  static SupabaseClient get client {
    final client = _client;
    if (client == null) {
      throw StateError('SupabaseClient is not ready. Call SupabaseClientProvider.initialize() first.');
    }
    return client;
  }

  /// Helper that exposes a typed channel for notification updates.
  static RealtimeChannel notificationChannel(String userId) {
    return client.channel('public:notifications:user:$userId');
  }
}
