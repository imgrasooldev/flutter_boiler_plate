/// How an app is put together from feature modules, plus the platform
/// services every app needs (connectivity, screen analytics).
library;

export 'src/app_bloc_observer.dart';
export 'src/bootstrap.dart';
export 'src/feature_module.dart';
export 'src/navigation/analytics_route_observer.dart';
export 'src/navigation/router_refresh.dart';
export 'src/paging/paged_cubit.dart';
export 'src/platform/connectivity_plus_monitor.dart';
export 'src/platform/local_notifier.dart';
export 'src/platform/local_user_verifier.dart';
export 'src/security/secure_screen.dart';
