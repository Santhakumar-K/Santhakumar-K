import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:inventory_manager/main.dart';
import 'package:inventory_manager/models/supabase_health_status.dart';
import 'package:inventory_manager/models/table_validation_result.dart';
import 'package:inventory_manager/providers/supabase_providers.dart';

void main() {
  testWidgets('renders Supabase status details when data is available', (
    tester,
  ) async {
    const health = SupabaseHealthStatus(
      isConnected: true,
      roundTripTime: Duration(milliseconds: 42),
      schemaResults: [
        const TableValidationResult(tableName: 'users', isValid: true),
        const TableValidationResult(tableName: 'items', isValid: true),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [supabaseHealthProvider.overrideWith((ref) async => health)],
        child: const InventoryApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Supabase connection'), findsOneWidget);
    expect(find.text('Schema validation'), findsOneWidget);
    expect(find.text('users'), findsOneWidget);
  });
}
