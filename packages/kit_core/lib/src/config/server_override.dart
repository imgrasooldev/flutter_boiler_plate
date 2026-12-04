import 'package:meta/meta.dart';

import '../storage/preferences_store.dart';
import 'app_config.dart';

/// A developer's choice of server, saved on the device by the debug menu:
/// another base URL (a teammate's laptop, a staging copy) or the mock server.
///
/// Read once at start-up, before the network is wired, so a change needs an
/// app restart. Ignored in production builds.
@immutable
class ServerOverride {
  const new({this.baseUrl, this.useMockServer});

  /// Nothing overridden: the env file decides.
  static const none = ServerOverride();

  static const _baseUrlKey = 'debug.server.base_url';
  static const _mockKey = 'debug.server.mock';

  /// `null` keeps the env file's `API_BASE_URL`.
  final String? baseUrl;

  /// `null` keeps the env file's `MOCK_SERVER`.
  final bool? useMockServer;

  bool get isEmpty => baseUrl == null && useMockServer == null;

  static Future<ServerOverride> load(PreferencesStore prefs) async {
    final url = await prefs.getString(_baseUrlKey);
    return ServerOverride(
      baseUrl: (url == null || url.trim().isEmpty) ? null : url.trim(),
      useMockServer: await prefs.getBool(_mockKey),
    );
  }

  Future<void> save(PreferencesStore prefs) async {
    if (baseUrl case final url?) {
      await prefs.setString(_baseUrlKey, url);
    } else {
      await prefs.remove(_baseUrlKey);
    }
    if (useMockServer case final mock?) {
      await prefs.setBool(_mockKey, value: mock);
    } else {
      await prefs.remove(_mockKey);
    }
  }

  /// [config] with this override applied. Production configs and offline
  /// apps come back unchanged.
  AppConfig applyTo(AppConfig config) {
    if (isEmpty || config.isProduction || !config.dataMode.needsServer) {
      return config;
    }
    final mock = useMockServer ?? config.useMockServer;
    return config.copyWith(
      useMockServer: mock,
      apiBaseUrl: baseUrl ?? config.apiBaseUrl ?? AppConfig.mockBaseUrl,
    );
  }
}
