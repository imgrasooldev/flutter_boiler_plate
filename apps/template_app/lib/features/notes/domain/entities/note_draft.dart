import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

/// What the user typed, before it becomes a `Note`. `id` is null for a new
/// note.
///
/// Validation lives here — in the domain — so every repository (offline,
/// online, hybrid) enforces exactly the same rules.
class NoteDraft extends Equatable {
  const new({required this.title, required this.body, this.id});

  static const titleMaxLength = 120;

  /// Field-error codes. The UI turns them into translated messages.
  static const titleRequired = 'title_required';
  static const titleTooLong = 'title_too_long';

  final String? id;
  final String title;
  final String body;

  bool get isNew => id == null;

  /// `null` when valid, otherwise a failure listing each invalid field.
  ValidationFailure? validate() {
    final title = this.title.trim();
    final errors = <String, String>{
      if (title.isEmpty) 'title': titleRequired,
      if (title.length > titleMaxLength) 'title': titleTooLong,
    };
    return errors.isEmpty ? null : ValidationFailure(fieldErrors: errors);
  }

  @override
  List<Object?> get props => [id, title, body];
}
