import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/table_validation_result.dart';
import '../providers/supabase_providers.dart';
import '../services/supabase_service.dart';
import '../widgets/status_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(supabaseHealthProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Manager')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: healthAsync.when(
          data: (health) {
            final schemaResults = health.schemaResults;
            return ListView(
              children: [
                StatusCard(
                  title: 'Supabase connection',
                  message: health.isConnected
                      ? 'Successfully connected to the Supabase project.'
                      : 'Unable to reach Supabase. Confirm that credentials are valid.',
                  state: health.isConnected
                      ? StatusState.success
                      : StatusState.error,
                  meta: health.roundTripTime != null
                      ? 'RTT: ${health.roundTripTime!.inMilliseconds} ms'
                      : null,
                ),
                const SizedBox(height: 24),
                Text(
                  'Schema validation',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (schemaResults.isEmpty)
                  const Text(
                    'Schema validation skipped because the connection test did not succeed.',
                  )
                else
                  ...schemaResults.map(
                    (TableValidationResult result) => StatusCard(
                      title: result.tableName,
                      message: result.isValid
                          ? 'Table is present and accessible.'
                          : 'Missing permissions or table definition.',
                      state: result.isValid
                          ? StatusState.success
                          : StatusState.error,
                      meta: result.message,
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            final message = error is SupabaseConfigurationException
                ? error.message
                : 'Unexpected error while reaching Supabase. ${error.toString()}';

            return _HealthErrorView(
              message: message,
              onRetry: () => ref.invalidate(supabaseHealthProvider),
            );
          },
        ),
      ),
    );
  }
}

class _HealthErrorView extends StatelessWidget {
  const _HealthErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shield_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Supabase configuration required',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry health check'),
          ),
        ],
      ),
    );
  }
}
