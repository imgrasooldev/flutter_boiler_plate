import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template_app/features/auth/data/auth_repository.dart';
import 'package:template_app/features/auth/presentation/login_cubit.dart';
import 'package:template_app/features/auth/presentation/login_page.dart';
import 'package:template_app/features/onboarding/presentation/onboarding_page.dart';

import '../helpers/pump_app.dart';

class _MockAuth extends Mock implements AuthRepository;

/// Platform accessibility rules every screen should pass: tap targets big
/// enough for a thumb (48 dp Android, 44 pt iOS), every button labelled for
/// screen readers, and readable text contrast (WCAG AA).
///
/// Add each new page to `screens`.
void main() {
  final screens = <String, Widget Function()>{
    'login': () => BlocProvider(
      create: (_) => LoginCubit(_MockAuth()),
      child: const LoginPage(),
    ),
    'onboarding': () => OnboardingPage(onDone: () {}),
  };

  for (final MapEntry(key: name, value: build) in screens.entries) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$name (${mode.name}) meets accessibility guidelines', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpApp(build(), themeMode: mode);
        await tester.pump();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  }
}
