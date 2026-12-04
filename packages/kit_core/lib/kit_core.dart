/// Pure Dart foundation shared by every Flutter Kit package and app.
///
/// Nothing in here imports Flutter, HTTP or a database, so the domain layer
/// of any feature can depend on it freely.
library;

export 'src/analytics/analytics.dart';
export 'src/billing/billing.dart';
export 'src/config/app_config.dart';
export 'src/config/data_mode.dart';
export 'src/config/server_override.dart';
export 'src/connectivity/connectivity_monitor.dart';
export 'src/crash/crash_reporter.dart';
export 'src/errors/failure.dart';
export 'src/logging/app_logger.dart';
export 'src/notifications/notifier.dart';
export 'src/notifications/push_messaging.dart';
export 'src/paging/page_result.dart';
export 'src/permissions/permission_flow.dart';
export 'src/privacy/privacy_consent.dart';
export 'src/remote_config/app_version.dart';
export 'src/remote_config/remote_config.dart';
export 'src/remote_config/remote_config_service.dart';
export 'src/result/result.dart';
export 'src/review/app_review.dart';
export 'src/security/session_expiry.dart';
export 'src/security/token_store.dart';
export 'src/security/user_verifier.dart';
export 'src/storage/preferences_store.dart';
export 'src/time/clock.dart';
export 'src/utils/id_generator.dart';
