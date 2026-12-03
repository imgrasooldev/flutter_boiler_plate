import 'package:equatable/equatable.dart';

/// A note as the rest of the app sees it.
///
/// Pure Dart: no JSON, no database annotations. How a note is stored or sent
/// over the wire is the data layer's business.
class Note extends Equatable {
  const new({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;

  /// UTC. Convert with `toLocal()` only when displaying.
  final DateTime createdAt;
  final DateTime updatedAt;

  Note copyWith({String? title, String? body, DateTime? updatedAt}) => Note(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [id, title, body, createdAt, updatedAt];
}
