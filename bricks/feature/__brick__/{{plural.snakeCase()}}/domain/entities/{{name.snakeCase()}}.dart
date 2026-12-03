import 'package:equatable/equatable.dart';

class {{name.pascalCase()}} extends Equatable {
  const new({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;

  {{name.pascalCase()}} copyWith({String? title, DateTime? updatedAt}) => {{name.pascalCase()}}(
    id: id,
    title: title ?? this.title,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [id, title, createdAt, updatedAt];
}
