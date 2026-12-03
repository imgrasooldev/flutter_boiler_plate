import 'package:flutter/widgets.dart';
import 'package:kit_core/kit_core.dart';

/// Reports every screen the user opens to [Analytics]. Add it to the router's
/// `observers` once; features never log screen views themselves.
class AnalyticsRouteObserver extends NavigatorObserver {
  new(this._analytics);

  final Analytics _analytics;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _report(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _report(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _report(previousRoute);

  void _report(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null && name.isNotEmpty) _analytics.logScreen(name);
  }
}
