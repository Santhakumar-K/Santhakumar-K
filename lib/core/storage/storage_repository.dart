import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_environment.dart';
import '../supabase/supabase_client_provider.dart';

/// Handles uploads and downloads from Supabase Storage buckets defined in the schema migration.
class StorageRepository {
  StorageRepository(this._client, this._env);

  factory StorageRepository.primary() => StorageRepository(
        SupabaseClientProvider.client,
        AppEnvironment.instance,
      );

  final SupabaseClient _client;
  final AppEnvironment _env;

  Future<String> uploadItemImage({
    required String itemId,
    required String fileName,
    required Uint8List data,
    String contentType = 'image/jpeg',
  }) async {
    final bucket = _env.itemImageBucket;
    final objectPath = 'items/$itemId/$fileName';
    await _client.storage.from(bucket).uploadBinary(
          objectPath,
          data,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return _client.storage.from(bucket).getPublicUrl(objectPath);
  }

  Future<String> uploadDocument({
    required String itemId,
    required String fileName,
    required Uint8List data,
    String contentType = 'application/pdf',
  }) async {
    final bucket = _env.documentBucket;
    final objectPath = 'items/$itemId/$fileName';
    await _client.storage.from(bucket).uploadBinary(
          objectPath,
          data,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return _client.storage.from(bucket).getPublicUrl(objectPath);
  }

  Future<void> deleteFile({required String bucket, required String path}) async {
    await _client.storage.from(bucket).remove([path]);
  }
}
