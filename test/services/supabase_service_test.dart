import 'package:flutter_test/flutter_test.dart';

import 'package:inventory_manager/config/app_config.dart';
import 'package:inventory_manager/models/supabase_health_status.dart';
import 'package:inventory_manager/services/supabase_service.dart';

class _FakeSupabaseAdapter implements SupabaseAdapter {
  _FakeSupabaseAdapter({this.tablesThatFail = const {}});

  final Set<String> tablesThatFail;

  @override
  Future<void> ensureCanRead(String tableName) async {
    if (tablesThatFail.contains(tableName)) {
      throw Exception('Table $tableName missing');
    }
  }
}

void main() {
  group('SupabaseService', () {
    test('reports success when connection and schema are healthy', () async {
      final adapter = _FakeSupabaseAdapter();
      final service = SupabaseService(adapter: adapter);

      await service.initialize();
      final SupabaseHealthStatus status = await service.checkHealth();

      expect(status.isConnected, isTrue);
      expect(status.schemaResults.length, AppConfig.requiredTables.length);
      expect(status.schemaIsValid, isTrue);
    });

    test('flags missing tables during schema validation', () async {
      final adapter = _FakeSupabaseAdapter(tablesThatFail: {'items'});
      final service = SupabaseService(adapter: adapter);

      await service.initialize();
      final status = await service.checkHealth();

      final missingItems = status.schemaResults.firstWhere(
        (result) => result.tableName == 'items',
      );

      expect(status.isConnected, isTrue);
      expect(missingItems.isValid, isFalse);
    });

    test('halts schema validation when the connection probe fails', () async {
      final adapter = _FakeSupabaseAdapter(
        tablesThatFail: {AppConfig.healthProbeTable},
      );
      final service = SupabaseService(adapter: adapter);

      await service.initialize();
      final status = await service.checkHealth();

      expect(status.isConnected, isFalse);
      expect(status.schemaResults, isEmpty);
    });
  });
}
