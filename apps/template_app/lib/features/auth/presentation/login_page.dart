import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/presentation/failure_message.dart';
import 'login_cubit.dart';

class LoginPage extends StatefulWidget {
  const new({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    unawaited(
      context.read<LoginCubit>().submit(
        email: _email.text,
        password: _password.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<LoginCubit>().state;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: Space.screen,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 48,
                      color: context.colors.primary,
                    ),
                    Space.gapMd,
                    Text(
                      l10n.loginTitle,
                      style: context.text.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    Space.gapXl,
                    AppTextField(
                      label: l10n.loginEmail,
                      controller: _email,
                      prefixIcon: Icons.alternate_email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) => (value ?? '').contains('@')
                          ? null
                          : l10n.loginEmailInvalid,
                    ),
                    Space.gapMd,
                    AppTextField(
                      label: l10n.loginPassword,
                      controller: _password,
                      prefixIcon: Icons.password,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: (value) => (value ?? '').isEmpty
                          ? l10n.loginPasswordRequired
                          : null,
                    ),
                    if (state.failure case final failure?) ...[
                      Space.gapMd,
                      Text(
                        _message(failure, l10n),
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.error,
                        ),
                      ),
                    ],
                    Space.gapLg,
                    AppButton(
                      label: l10n.loginSubmit,
                      isLoading: state.isSubmitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Wrong credentials come back as a 422 whose field message is already
  /// written for humans; everything else gets the app's own wording.
  static String _message(Failure failure, AppLocalizations l10n) =>
      switch (failure) {
        ValidationFailure(:final fieldErrors) when fieldErrors.isNotEmpty =>
          fieldErrors.values.first,
        AuthFailure() => l10n.loginWrongCredentials,
        _ => failure.localized(l10n),
      };
}
