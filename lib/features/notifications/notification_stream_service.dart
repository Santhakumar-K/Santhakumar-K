import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_client_provider.dart';
import 'models/notification_message.dart';

/// Provides a broadcast stream of notification updates per user leveraging Supabase Realtime.
class NotificationStreamService {
  NotificationStreamService(this._client);

  factory NotificationStreamService.primary() => NotificationStreamService(SupabaseClientProvider.client);

  final SupabaseClient _client;

  /// Listens to insert/update events on `public.notifications` filtered by `user_id`.
  Stream<NotificationMessage> listen(String userId) {
    final controller = StreamController<NotificationMessage>.broadcast();
    final channel = _client.channel('public:notifications:$userId');

    void emit(Map<String, dynamic>? record) {
      if (record == null) return;
      controller.add(NotificationMessage.fromJson(record));
    }

    channel
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter('user_id', 'eq', userId),
        callback: (payload) => emit(payload.newRecord),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter('user_id', 'eq', userId),
        callback: (payload) => emit(payload.newRecord),
      )
      ..subscribe();

    controller.onCancel = () async {
      await channel.unsubscribe();
    };

    return controller.stream;
  }

  /// Fetches the latest notifications ordered by recency.
  Future<List<NotificationMessage>> fetchLatest(String userId, {int limit = 25}) async {
    final rows = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    final data = rows as List<dynamic>;
    return data
        .map((row) => NotificationMessage.fromJson(Map<String, dynamic>.from(row as Map<String, dynamic>)))
        .toList();
  }
}
