/// Pure timing rules for the SOS screen.
///
/// The screen shows [totalSeconds] and counts down once per second.
/// The call starts only after the full wait, and never after cancel.
abstract final class SosCountdown {
  static const int totalSeconds = 5;

  /// Seconds still on screen. At the start this is [totalSeconds].
  /// It becomes 0 when [elapsed] has reached the full wait.
  static int remaining(
    Duration elapsed, {
    int totalSeconds = SosCountdown.totalSeconds,
  }) {
    final waited = elapsed.inSeconds;
    if (waited >= totalSeconds) return 0;
    if (waited < 0) return totalSeconds;
    return totalSeconds - waited;
  }

  static bool shouldPlaceCall({
    required Duration elapsed,
    required bool cancelled,
    int totalSeconds = SosCountdown.totalSeconds,
  }) {
    if (cancelled) return false;
    return elapsed.inSeconds >= totalSeconds;
  }
}
