class BackupMetadata {
  const BackupMetadata({
    required this.formatVersion,
    required this.appVersion,
    required this.schemaVersion,
    required this.createdAt,
    required this.encrypted,
    required this.recordCounts,
  });

  final int formatVersion;
  final String appVersion;
  final int schemaVersion;
  final DateTime createdAt;
  final bool encrypted;
  final Map<String, int> recordCounts;

  Map<String, dynamic> toJson() {
    return {
      'format_version': formatVersion,
      'app_version': appVersion,
      'schema_version': schemaVersion,
      'created_at': createdAt.toIso8601String(),
      'encrypted': encrypted,
      'record_counts': recordCounts,
    };
  }

  factory BackupMetadata.fromJson(Map<String, dynamic> json) {
    final rawCounts = (json['record_counts'] as Map<String, dynamic>?) ?? {};
    return BackupMetadata(
      formatVersion: json['format_version'] as int? ?? 1,
      appVersion: json['app_version'] as String? ?? 'unknown',
      schemaVersion: json['schema_version'] as int? ?? 1,
      createdAt: DateTime.parse(json['created_at'] as String),
      encrypted: json['encrypted'] as bool? ?? true,
      recordCounts: rawCounts.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}
