@Tags(['golden'])
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template_app/features/auth/data/auth_repository.dart';
import 'package:template_app/features/auth/presentation/login_cubit.dart';
import 'package:template_app/features/auth/presentation/login_page.dart';

import '../helpers/pump_app.dart';

class _MockAuth extends Mock implements AuthRepository;

/// Pixel snapshots of a screen in light, dark and right-to-left Urdu.
///
/// After an intended design change, refresh the pictures:
/// `flutter test --update-goldens --tags golden`
/// and review the changed PNGs in the diff before committing.
void main() {
  final variants = <String, (Locale, ThemeMode)>{
    'light': (const Locale('en'), ThemeMode.light),
    'dark': (const Locale('en'), ThemeMode.dark),
    'urdu_rtl': (const Locale('ur'), ThemeMode.light),
  };

  for (final MapEntry(key: name, value: (locale, mode)) in variants.entries) {
    testWidgets('login page — $name', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        BlocProvider(
          create: (_) => LoginCubit(_MockAuth()),
          child: const LoginPage(),
        ),
        locale: locale,
        themeMode: mode,
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/login_$name.png'),
      );
    });
  }
}
