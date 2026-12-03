import 'package:equatable/equatable.dart';

/// The signed-in person, as the server describes them.
class User extends Equatable {
  const new({required this.id, required this.name, required this.email});

  factory fromJson(Map<String, Object?> json) => User(
    id: '${json['id']}',
    name: json['name']! as String,
    email: json['email']! as String,
  );

  final String id;
  final String name;
  final String email;

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'email': email};

  @override
  List<Object?> get props => [id, name, email];
}
