import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import 'app/app.dart';
import 'app/app_modules.dart';
import 'app/di/injector.dart';

/// One entry point for every environment and data mode:
///
/// ```sh
/// flutter run --dart-define-from-file=env/dev.json
/// ```
Future<void> main() async {
  final config = AppConfig.fromEnvironment();

  await bootstrap(
    logger: ConsoleLogger(
      minLevel: config.isProduction ? LogLevel.warning : LogLevel.debug,
    ),
    setUp: () => configureDependencies(config, appModules),
    builder: () => const App(),
  );
}
