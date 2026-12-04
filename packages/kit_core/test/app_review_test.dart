import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

class _Prompter implements ReviewPrompter {
  int asks = 0;

  @override
  Future<void> requestReview() async => asks++;

  @override
  Future<void> openStoreListing() async {}
}

void main() {
  late FixedClock clock;
  late _Prompter prompter;
  late AppReview review;

  setUp(() async {
    clock = FixedClock(DateTime.utc(2026, 12));
    prompter = _Prompter();
    review = AppReview(
      prefs: InMemoryPreferencesStore(),
      clock: clock,
      prompter: prompter,
      minEvents: 2,
    );
    await review.load();
  });

  Future<void> events(int count) async {
    for (var i = 0; i < count; i++) {
      await review.significantEvent();
    }
  }

  test('never asks in the first days, however happy the user', () async {
    await events(10);
    expect(prompter.asks, 0);
  });

  test('asks once installed long enough and after enough moments', () async {
    clock.advance(const Duration(days: 3));
    await events(1);
    expect(prompter.asks, 0);
    await events(1);
    expect(prompter.asks, 1);
  });

  test('waits for the cool-down before asking again', () async {
    clock.advance(const Duration(days: 3));
    await events(2);
    clock.advance(const Duration(days: 30));
    await events(5);
    expect(prompter.asks, 1);

    clock.advance(const Duration(days: 120));
    await events(2);
    expect(prompter.asks, 2);
  });
}
