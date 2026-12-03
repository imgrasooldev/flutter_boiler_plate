import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import 'app/app.dart';
import 'app/app_modules.dart';
import 'app/background/background_sync.dart';
import 'app/di/injector.dart';

/// One entry point for every environment and data mode:
///
/// ```sh
/// flutter run --dart-define-from-file=env/dev.json
/// ```
Future<void> main() async {
  final config = AppConfig.fromEnvironment();

  // Swap for your Sentry / Crashlytics adapter (docs/operations.md).
  const CrashReporter crashes = NoopCrashReporter();

  await bootstrap(
    logger: ConsoleLogger(
      minLevel: config.isProduction ? LogLevel.warning : LogLevel.debug,
    ),
    reportError: (error, stack) => crashes.record(error, stack, fatal: true),
    setUp: () async {
      await configureDependencies(config, appModules, crashReporter: crashes);
      await BackgroundSync.schedule(config); // hybrid on Android/iOS only
    },
    builder: () => const App(),
  );
}
