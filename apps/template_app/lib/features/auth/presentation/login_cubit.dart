import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../data/auth_repository.dart';

class LoginState extends Equatable {
  const new({this.isSubmitting = false, this.failure});

  final bool isSubmitting;
  final Failure? failure;

  @override
  List<Object?> get props => [isSubmitting, failure];
}

/// Submits the sign-in form. Navigation after success is not its job: the
/// router's auth guard sees the new session and leaves the login page.
class LoginCubit extends Cubit<LoginState> {
  new(this._auth) : super(const LoginState());

  final AuthRepository _auth;

  Future<void> submit({required String email, required String password}) async {
    if (state.isSubmitting) return;
    emit(const LoginState(isSubmitting: true));
    final result = await _auth.signIn(email: email.trim(), password: password);
    if (isClosed) return;
    emit(LoginState(failure: result.failureOrNull));
  }
}
