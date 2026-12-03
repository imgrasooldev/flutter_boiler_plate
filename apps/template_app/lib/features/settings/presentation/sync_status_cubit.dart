import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_sync/kit_sync.dart';

/// Mirrors the [SyncEngine]'s status for the UI (hybrid mode only).
class SyncStatusCubit extends Cubit<SyncStatus> {
  new(this._engine) : super(_engine.status) {
    _subscription = _engine.watchStatus().listen(emit);
  }

  final SyncEngine _engine;
  late final StreamSubscription<SyncStatus> _subscription;

  Future<void> syncNow() => _engine.sync();

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
