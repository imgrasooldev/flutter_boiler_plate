import 'dart:math';

/// How long to wait before retrying a failed push: exponential backoff with
/// jitter, so a thousand phones coming back online do not hit the server
/// at the same second.
class RetryPolicy {
  new({
    this.baseDelay = const Duration(seconds: 5),
    this.maxDelay = const Duration(minutes: 30),
    Random? random,
  }) : _random = random ?? Random();

  final Duration baseDelay;
  final Duration maxDelay;
  final Random _random;

  /// Delay after the [attempt]-th failure (1-based): 5s, 10s, 20s, 40s … max.
  Duration delayFor(int attempt) {
    final exponent = (attempt - 1).clamp(0, 20);
    final raw = baseDelay.inMilliseconds * pow(2, exponent);
    final capped = min(raw, maxDelay.inMilliseconds).toInt();
    // ±20% jitter.
    final jitter = (capped * 0.2 * (_random.nextDouble() * 2 - 1)).round();
    return Duration(milliseconds: max(0, capped + jitter));
  }
}
