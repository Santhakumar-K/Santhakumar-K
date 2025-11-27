import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/supabase_health_status.dart';
import '../services/supabase_service.dart';

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  final service = SupabaseService();
  return service;
});

final supabaseInitializationProvider = FutureProvider<SupabaseService>((
  ref,
) async {
  final service = ref.watch(supabaseServiceProvider);
  await service.initialize();
  return service;
});

final supabaseHealthProvider = FutureProvider<SupabaseHealthStatus>((
  ref,
) async {
  final service = await ref.watch(supabaseInitializationProvider.future);
  return service.checkHealth();
});
