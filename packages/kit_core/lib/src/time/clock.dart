/// The single source of "now". Inject it instead of calling `DateTime.now()`
/// so time-dependent code (sync, retries, reminders) is testable.
abstract interface class Clock {
  /// The current moment, always in UTC. Convert to local time only in the UI.
  DateTime nowUtc();
}

/// The real clock.
class SystemClock implements Clock {
  const new();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

/// A clock frozen at a given moment, for tests.
class FixedClock implements Clock {
  new(DateTime moment) : _now = moment.toUtc();

  DateTime _now;

  @override
  DateTime nowUtc() => _now;

  /// Moves time forward.
  void advance(Duration duration) => _now = _now.add(duration);
}
