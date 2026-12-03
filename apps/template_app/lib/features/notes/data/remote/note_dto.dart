import '../../domain/entities/note.dart';

/// A note as JSON on the wire (`snake_case`, ISO-8601 UTC dates).
///
/// Kept separate from [Note] so a server rename never ripples into the UI.
class NoteDto {
  const new({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.version = 0,
  });

  factory fromEntity(Note note, {DateTime? deletedAt}) => NoteDto(
    id: note.id,
    title: note.title,
    body: note.body,
    createdAt: note.createdAt,
    updatedAt: note.updatedAt,
    deletedAt: deletedAt,
  );

  factory fromJson(Map<String, Object?> json) => NoteDto(
    id: json['id']! as String,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    createdAt: _date(json['created_at'])!,
    updatedAt: _date(json['updated_at'])!,
    deletedAt: _date(json['deleted_at']),
    version: (json['version'] as num?)?.toInt() ?? 0,
  );

  /// Name of the server resource and of the sync entity.
  static const entityType = 'notes';

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int version;

  Note toEntity() => Note(
    id: id,
    title: title,
    body: body,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
    'version': version,
  };

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.parse(value).toUtc() : null;
}
