/// Pure Dart foundation shared by every Flutter Kit package and app.
///
/// Nothing in here imports Flutter, HTTP or a database, so the domain layer
/// of any feature can depend on it freely.
library;

export 'src/config/app_config.dart';
export 'src/config/data_mode.dart';
export 'src/errors/failure.dart';
export 'src/logging/app_logger.dart';
export 'src/result/result.dart';
export 'src/security/token_store.dart';
export 'src/time/clock.dart';
export 'src/utils/id_generator.dart';
