import '../storage/preferences_store.dart';
import '../time/clock.dart';

/// Shows the store's own rating dialog. The Flutter adapter
/// (`in_app_review`) lives in the app; tests and desktop use
/// [NoReviewPrompter].
abstract interface class ReviewPrompter {
  /// The native in-app dialog. The store decides whether it actually
  /// appears (Apple: at most 3 times a year), so never promise it in the UI.
  Future<void> requestReview();

  /// Opens the app's store page — for a "Rate this app" button.
  Future<void> openStoreListing();
}

class NoReviewPrompter implements ReviewPrompter {
  const new();

  @override
  Future<void> requestReview() async {}

  @override
  Future<void> openStoreListing() async {}
}

/// Asks for a store rating at a good moment — never on first launch, never
/// in the middle of a task, never often.
///
/// Call [significantEvent] after something the user is happy about (a note
/// saved, an order placed). The dialog is requested only when the app has
/// been installed for [minDaysInstalled] days, [minEvents] such moments have
/// happened since the last ask, and [cooldown] has passed.
class AppReview {
  new({
    required this._prefs,
    required this._clock,
    required this.prompter,
    this.minEvents = 5,
    this.minDaysInstalled = 3,
    this.cooldown = const Duration(days: 120),
  });

  static const _firstSeenKey = 'review.first_seen';
  static const _eventsKey = 'review.events';
  static const _lastAskedKey = 'review.last_asked';

  final PreferencesStore _prefs;
  final Clock _clock;
  final ReviewPrompter prompter;
  final int minEvents;
  final int minDaysInstalled;
  final Duration cooldown;

  /// Remembers the first launch. Call once at start-up.
  Future<void> load() async {
    if (await _prefs.getString(_firstSeenKey) == null) {
      await _write(_firstSeenKey, _clock.nowUtc());
    }
  }

  /// Returns whether the store dialog was requested.
  Future<bool> significantEvent() async {
    final events = int.parse(await _prefs.getString(_eventsKey) ?? '0') + 1;
    await _prefs.setString(_eventsKey, '$events');

    final now = _clock.nowUtc();
    final firstSeen = await _read(_firstSeenKey) ?? now;
    final lastAsked = await _read(_lastAskedKey);
    final ready =
        events >= minEvents &&
        now.difference(firstSeen).inDays >= minDaysInstalled &&
        (lastAsked == null || now.difference(lastAsked) >= cooldown);
    if (!ready) return false;

    await _write(_lastAskedKey, now);
    await _prefs.setString(_eventsKey, '0');
    await prompter.requestReview();
    return true;
  }

  Future<void> openStoreListing() => prompter.openStoreListing();

  Future<DateTime?> _read(String key) async {
    final value = await _prefs.getString(key);
    return value == null ? null : DateTime.parse(value);
  }

  Future<void> _write(String key, DateTime value) =>
      _prefs.setString(key, value.toIso8601String());
}
