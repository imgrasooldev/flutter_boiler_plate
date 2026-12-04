import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_app/kit_app.dart';

void main() {
  testWidgets('blocks screenshots while shown and covers content in the '
      'app switcher', (tester) async {
    final calls = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('kit/screen_security'),
      (call) async {
        calls.add(call.arguments as bool);
        return null;
      },
    );
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SecureScreen(cover: Text('locked'), child: Text('PIN 1234')),
      ),
    );
    await tester.pump();
    expect(calls, [true]);
    expect(find.text('locked'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('locked'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('locked'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(calls, [true, false]);
  });
}
