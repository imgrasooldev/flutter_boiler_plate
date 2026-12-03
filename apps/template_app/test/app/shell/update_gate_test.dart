import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_app/app/shell/update_gate.dart';

import '../../helpers/pump_app.dart';

void main() {
  Future<void> pumpGate(WidgetTester tester, Map<String, Object?> json) async {
    final service = RemoteConfigService(
      source: StaticRemoteConfigSource(RemoteConfig.fromJson(json)),
      cache: InMemoryPreferencesStore(),
    );
    await tester.runAsync(service.refresh);
    await tester.pumpApp(
      UpdateGate(
        config: service,
        installed: const AppVersion(1, 0, 0),
        child: const Text('the app'),
      ),
    );
    await tester.pump();
  }

  testWidgets('below min_version blocks the app', (tester) async {
    await pumpGate(tester, {'min_version': '2.0.0'});

    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('the app'), findsNothing);
  });

  testWidgets('below latest_version offers an update that can wait', (
    tester,
  ) async {
    await pumpGate(tester, {'latest_version': '1.2.0'});
    expect(find.text('A new version is available'), findsOneWidget);

    await tester.tap(find.text('Later'));
    await tester.pump();

    expect(find.text('A new version is available'), findsNothing);
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('up to date: just the app', (tester) async {
    await pumpGate(tester, {'min_version': '1.0.0'});
    expect(find.text('the app'), findsOneWidget);
  });
}
