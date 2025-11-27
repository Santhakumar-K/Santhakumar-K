import 'table_validation_result.dart';

class SupabaseHealthStatus {
  const SupabaseHealthStatus({
    required this.isConnected,
    required this.schemaResults,
    this.roundTripTime,
  });

  final bool isConnected;
  final Duration? roundTripTime;
  final List<TableValidationResult> schemaResults;

  bool get schemaIsValid =>
      schemaResults.isNotEmpty &&
      schemaResults.every((result) => result.isValid);

  SupabaseHealthStatus copyWith({
    bool? isConnected,
    Duration? roundTripTime,
    List<TableValidationResult>? schemaResults,
  }) {
    return SupabaseHealthStatus(
      isConnected: isConnected ?? this.isConnected,
      roundTripTime: roundTripTime ?? this.roundTripTime,
      schemaResults: schemaResults ?? this.schemaResults,
    );
  }
}
