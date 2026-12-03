import 'package:meta/meta.dart';

/// The sync bookkeeping every synced record carries, independent of what
/// the record actually is. Conflict policies only ever look at this.
@immutable
class RecordMeta {
  const new({required this.updatedAt, this.version = 0, this.deletedAt});

  factory fromJson(Map<String, Object?> json) => RecordMeta(
    updatedAt: DateTime.parse(json['updated_at']! as String).toUtc(),
    version: (json['version'] as num?)?.toInt() ?? 0,
    deletedAt: json['deleted_at'] == null
        ? null
        : DateTime.parse(json['deleted_at']! as String).toUtc(),
  );

  /// Last change, in UTC.
  final DateTime updatedAt;

  /// Server-assigned, increases on every accepted write.
  final int version;

  /// Set when the record is deleted (a tombstone), so deletes sync too.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;
}
