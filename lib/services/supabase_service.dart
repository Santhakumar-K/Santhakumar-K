import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../models/supabase_health_status.dart';
import '../models/table_validation_result.dart';

class SupabaseConfigurationException implements Exception {
  const SupabaseConfigurationException(this.message);

  final String message;

  @override
  String toString() => 'SupabaseConfigurationException: $message';
}

abstract class SupabaseAdapter {
  Future<void> ensureCanRead(String tableName);
}

class SupabaseClientAdapter implements SupabaseAdapter {
  SupabaseClientAdapter(this.client);

  final SupabaseClient client;

  @override
  Future<void> ensureCanRead(String tableName) async {
    await client.from(tableName).select('id').limit(1);
  }
}

class SupabaseService {
  SupabaseService({SupabaseClient? client, SupabaseAdapter? adapter})
    : _client = client,
      _adapter =
          adapter ?? (client != null ? SupabaseClientAdapter(client) : null);

  SupabaseClient? _client;
  SupabaseAdapter? _adapter;
  bool _initialized = false;

  SupabaseClient get client {
    final activeClient = _client;
    if (activeClient == null) {
      throw StateError('Supabase has not been initialized yet.');
    }
    return activeClient;
  }

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    if (_adapter != null) {
      _initialized = true;
      return;
    }

    if (!AppConfig.hasSupabaseCredentials) {
      throw const SupabaseConfigurationException(
        'Supabase credentials were not found. Supply SUPABASE_URL and SUPABASE_ANON_KEY via '
        '--dart-define or --dart-define-from-file before launching the app.',
      );
    }

    _client ??= SupabaseClient(
      AppConfig.supabaseUrl,
      AppConfig.supabaseAnonKey,
    );

    _adapter = SupabaseClientAdapter(_client!);
    _initialized = true;
  }

  Future<bool> testConnection() async {
    final adapter = _adapter;
    if (adapter == null) {
      throw StateError(
        'Supabase has not been initialized. Call initialize() first.',
      );
    }

    try {
      await adapter.ensureCanRead(AppConfig.healthProbeTable);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<TableValidationResult>> validateSchema({
    List<String>? tables,
  }) async {
    final adapter = _adapter;
    if (adapter == null) {
      throw StateError(
        'Supabase has not been initialized. Call initialize() first.',
      );
    }

    final tableNames = tables ?? AppConfig.requiredTables;
    final results = <TableValidationResult>[];

    for (final tableName in tableNames) {
      try {
        await adapter.ensureCanRead(tableName);
        results.add(TableValidationResult(tableName: tableName, isValid: true));
      } catch (error) {
        results.add(
          TableValidationResult(
            tableName: tableName,
            isValid: false,
            message: error.toString(),
          ),
        );
      }
    }

    return results;
  }

  Future<SupabaseHealthStatus> checkHealth() async {
    final stopwatch = Stopwatch()..start();
    final isConnected = await testConnection();
    stopwatch.stop();

    final schemaResults = isConnected
        ? await validateSchema()
        : const <TableValidationResult>[];

    return SupabaseHealthStatus(
      isConnected: isConnected,
      roundTripTime: isConnected ? stopwatch.elapsed : null,
      schemaResults: schemaResults,
    );
  }

  String? get serviceRoleKey => AppConfig.supabaseServiceRoleKey.isEmpty
      ? null
      : AppConfig.supabaseServiceRoleKey;
}
