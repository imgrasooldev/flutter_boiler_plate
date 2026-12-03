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
    this.syncInterval = const Duration(minutes: 15),
  }) : assert(
         !(dataMode != DataMode.offline && apiBaseUrl == null),
         'online and hybrid modes need an apiBaseUrl',
       );

  /// Reads the compile-time defines. Call this once, in `main`.
  factory fromEnvironment() {
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    return AppConfig(
      appName: const String.fromEnvironment(
        'APP_NAME',
        defaultValue: 'Flutter Kit',
      ),
      environment: AppEnvironment.parse(
        const String.fromEnvironment('APP_ENV'),
      ),
      dataMode: DataMode.parse(const String.fromEnvironment('DATA_MODE')),
      apiBaseUrl: apiBaseUrl.isEmpty ? null : apiBaseUrl,
    );
  }

  final String appName;
  final AppEnvironment environment;
  final DataMode dataMode;
  final String? apiBaseUrl;
  final Duration syncInterval;

  bool get isProduction => environment == AppEnvironment.production;

  AppConfig copyWith({DataMode? dataMode, String? apiBaseUrl}) => AppConfig(
    appName: appName,
    environment: environment,
    dataMode: dataMode ?? this.dataMode,
    apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    syncInterval: syncInterval,
  );

  @override
  String toString() =>
      'AppConfig($appName, ${environment.name}, ${dataMode.name})';
}
