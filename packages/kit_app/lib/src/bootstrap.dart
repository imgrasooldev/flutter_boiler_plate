import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:kit_core/kit_core.dart';

import 'app_bloc_observer.dart';

/// Reports an error somewhere (Sentry, Crashlytics). Defaults to logging only,
/// so offline apps work with no crash service at all.
typedef ErrorReporter = void Function(Object error, StackTrace stackTrace);

/// Starts the app with every safety net in place:
///
/// 1. Flutter framework errors  → [AppLogger] + [reportError]
/// 2. Uncaught async errors     → same
/// 3. Bloc errors               → [AppBlocObserver]
/// 4. [setUp] (DI, database…)   runs before the first frame is built
///
/// ```dart
/// void main() => bootstrap(
///   logger: const ConsoleLogger(),
///   setUp: () => configureDependencies(config),
///   builder: () => const App(),
/// );
/// ```
Future<void> bootstrap({
  required Future<void> Function() setUp,
  required Widget Function() builder,
  AppLogger logger = const ConsoleLogger(),
  ErrorReporter? reportError,
}) async {
  void handle(Object error, StackTrace stackTrace) {
    logger.error('Uncaught error', error: error, stackTrace: stackTrace);
    reportError?.call(error, stackTrace);
  }

  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    handle(details.exception, details.stack ?? StackTrace.current);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    handle(error, stackTrace);
    return true;
  };
  Bloc.observer = AppBlocObserver(logger, verbose: kDebugMode);

  await setUp();
  runApp(builder());
}
