import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

void main() {
  const online = AppConfig(
    appName: 'Test',
    environment: AppEnvironment.development,
    dataMode: DataMode.online,
    apiBaseUrl: 'https://api.example.com',
  );

  test('saves, loads and clears through preferences', () async {
    final prefs = InMemoryPreferencesStore();
    await const ServerOverride(
      baseUrl: 'http://192.168.1.5:8000',
      useMockServer: false,
    ).save(prefs);

    final loaded = await ServerOverride.load(prefs);
    expect(loaded.baseUrl, 'http://192.168.1.5:8000');
    expect(loaded.useMockServer, isFalse);

    await ServerOverride.none.save(prefs);
    expect((await ServerOverride.load(prefs)).isEmpty, isTrue);
  });

  test('replaces the base URL or turns the mock server on', () {
    final local = const ServerOverride(baseUrl: 'http://10.0.2.2:8000')
        .applyTo(online);
    expect(local.apiBaseUrl, 'http://10.0.2.2:8000');
    expect(local.useMockServer, isFalse);

    final mocked = const ServerOverride(useMockServer: true).applyTo(online);
    expect(mocked.useMockServer, isTrue);
    expect(mocked.apiBaseUrl, 'https://api.example.com');
  });

  test('never touches production or offline builds', () {
    const override = ServerOverride(baseUrl: 'http://evil.test');
    const production = AppConfig(
      appName: 'Test',
      environment: AppEnvironment.production,
      dataMode: DataMode.online,
      apiBaseUrl: 'https://api.example.com',
    );
    const offline = AppConfig(
      appName: 'Test',
      environment: AppEnvironment.development,
      dataMode: DataMode.offline,
    );
    expect(override.applyTo(production), same(production));
    expect(override.applyTo(offline), same(offline));
  });
}
