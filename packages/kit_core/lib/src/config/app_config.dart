import 'package:meta/meta.dart';

import 'data_mode.dart';

/// Build environment. Each one has its own `env/<name>.json` file.
enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment parse(String? value) => AppEnvironment.values
      .firstWhere((env) => env.name == value, orElse: () => development);
}

/// Everything that differs between builds, read once at startup.
///
/// Values come from `--dart-define-from-file=env/<name>.json`, so no secret or
/// environment-specific value is ever hard-coded in Dart files.
@immutable
class AppConfig {
  const new({
    required this.appName,
    required this.environment,
    required this.dataMode,
    this.apiBaseUrl,
    this.privacyPolicyUrl,
    this.termsUrl,
    this.encryptDatabase = false,
    this.useMockServer = false,
    this.syncInterval = const Duration(minutes: 15),
  }) : assert(
         !(useMockServer && environment == AppEnvironment.production),
         'the mock server is for development and staging builds only',
       ),
       assert(
         !(dataMode != DataMode.offline && apiBaseUrl == null),
         'online and hybrid modes need an apiBaseUrl',
       );

  /// Reads the compile-time defines. Call this once, in `main`.
  factory fromEnvironment() {
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    const privacyUrl = String.fromEnvironment('PRIVACY_POLICY_URL');
    const termsUrl = String.fromEnvironment('TERMS_URL');
    final environment = AppEnvironment.parse(
      const String.fromEnvironment('APP_ENV'),
    );
    // Never in production, whatever the env file says.
    final useMockServer =
        const bool.fromEnvironment('MOCK_SERVER') &&
        environment != AppEnvironment.production;
    return AppConfig(
      appName: const String.fromEnvironment(
        'APP_NAME',
        defaultValue: 'Flutter Kit',
      ),
      environment: environment,
      dataMode: DataMode.parse(const String.fromEnvironment('DATA_MODE')),
      apiBaseUrl: apiBaseUrl.isNotEmpty
          ? apiBaseUrl
          : (useMockServer ? mockBaseUrl : null),
      privacyPolicyUrl: privacyUrl.isEmpty ? null : privacyUrl,
      termsUrl: termsUrl.isEmpty ? null : termsUrl,
      // Opt-in only: absent or "false" → plain database. Compile-time value,
      // so the analyzer only ever sees the default here.
      // ignore: avoid_redundant_argument_values
      encryptDatabase: const bool.fromEnvironment('ENCRYPT_DATABASE'),
      useMockServer: useMockServer,
    );
  }

  /// Base URL used when the mock server is on and no real URL is set. The
  /// `.invalid` domain can never resolve, so nothing leaves the device.
  static const mockBaseUrl = 'https://mock.invalid';

  final String appName;
  final AppEnvironment environment;
  final DataMode dataMode;
  final String? apiBaseUrl;

  /// Shown in Settings → About. Both stores require a privacy policy.
  final String? privacyPolicyUrl;
  final String? termsUrl;

  /// Encrypt the local database (mobile/desktop). Off by default; see
  /// `openAppDatabase` in kit_data for the one-time setup.
  final bool encryptDatabase;

  /// Answer every API call from the in-memory `MockBackend` (kit_network)
  /// instead of the network — `MOCK_SERVER: true` in `env/*.json`. Lets the
  /// online and hybrid modes run before a backend exists. Never in production.
  final bool useMockServer;
  final Duration syncInterval;

  bool get isProduction => environment == AppEnvironment.production;

  AppConfig copyWith({
    DataMode? dataMode,
    String? apiBaseUrl,
    bool? useMockServer,
  }) => AppConfig(
    appName: appName,
    environment: environment,
    dataMode: dataMode ?? this.dataMode,
    apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    privacyPolicyUrl: privacyPolicyUrl,
    termsUrl: termsUrl,
    encryptDatabase: encryptDatabase,
    useMockServer: useMockServer ?? this.useMockServer,
    syncInterval: syncInterval,
  );

  @override
  String toString() =>
      'AppConfig($appName, ${environment.name}, ${dataMode.name})';
}
