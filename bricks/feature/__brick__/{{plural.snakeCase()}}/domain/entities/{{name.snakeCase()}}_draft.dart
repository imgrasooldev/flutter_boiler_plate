import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

/// User input for creating (`id == null`) or updating a {{name.lowerCase()}}.
class {{name.pascalCase()}}Draft extends Equatable {
  const new({required this.title, this.id});

  static const titleRequired = 'title_required';

  final String? id;
  final String title;

  bool get isNew => id == null;

  ValidationFailure? validate() => title.trim().isEmpty
      ? const ValidationFailure(fieldErrors: {'title': titleRequired})
      : null;

  @override
  List<Object?> get props => [id, title];
}
