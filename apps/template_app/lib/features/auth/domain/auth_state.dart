import 'package:equatable/equatable.dart';

import 'user.dart';

/// Is anyone signed in? Exhaustive `switch` keeps every screen honest.
sealed class AuthState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class SignedOut extends AuthState {
  const new();
}

final class SignedIn extends AuthState {
  const new(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}
