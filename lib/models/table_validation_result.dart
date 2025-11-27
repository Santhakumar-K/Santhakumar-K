class TableValidationResult {
  const TableValidationResult({
    required this.tableName,
    required this.isValid,
    this.message,
  });

  final String tableName;
  final bool isValid;
  final String? message;
}
