import 'dart:async';

import 'package:flutter/foundation.dart';

/// Turns any number of streams into the `Listenable` that
/// `GoRouter.refreshListenable` expects: every event from any stream makes
/// the router re-run its redirects.
class RouterRefresh extends ChangeNotifier {
  new(Iterable<Stream<Object?>> streams) {
    _subscriptions = [
      for (final stream in streams) stream.listen((_) => notifyListeners()),
    ];
  }

  late final List<StreamSubscription<Object?>> _subscriptions;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
