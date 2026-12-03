/// Where crashes and unexpected errors go (Sentry, Crashlytics, Bugsnag…).
///
/// The kit ships no vendor SDK: pick one, implement these three methods in
/// your app (see `docs/operations.md`), and pass it to `bootstrap`.
abstract interface class CrashReporter {
  Future<void> record(Object error, StackTrace stackTrace, {bool fatal});

  /// Attach a user id (never an e-mail or name) to later reports.
  Future<void> setUser(String? id);

  /// Short trail of what happened before a crash ("opened note editor").
  void breadcrumb(String message);
}

/// Reports nowhere. The default — offline apps may never need more.
class NoopCrashReporter implements CrashReporter {
  const new();

  @override
  Future<void> record(
    Object error,
    StackTrace stackTrace, {
    bool fatal = false,
  }) async {}

  @override
  Future<void> setUser(String? id) async {}

  @override
  void breadcrumb(String message) {}
}
