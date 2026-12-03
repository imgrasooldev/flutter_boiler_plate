import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template_app/features/auth/data/auth_repository.dart';
import 'package:template_app/features/auth/domain/user.dart';
import 'package:template_app/features/auth/presentation/login_cubit.dart';
import 'package:template_app/features/auth/presentation/login_page.dart';

import '../../helpers/pump_app.dart';

class _MockAuth extends Mock implements AuthRepository;

void main() {
  late _MockAuth auth;

  setUp(() => auth = _MockAuth());

  Future<void> pumpLogin(WidgetTester tester) => tester.pumpApp(
    BlocProvider(create: (_) => LoginCubit(auth), child: const LoginPage()),
  );

  testWidgets('checks the form before calling the server', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    verifyNever(
      () => auth.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('shows the server message for wrong credentials', (tester) async {
    when(() => auth.signIn(email: 'a@b.co', password: 'bad')).thenAnswer(
      (_) async => const Result<User>.err(
        ValidationFailure(
          fieldErrors: {'email': 'These credentials are wrong.'},
        ),
      ),
    );
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.co');
    await tester.enterText(find.byType(TextFormField).at(1), 'bad');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('These credentials are wrong.'), findsOneWidget);
  });
}
