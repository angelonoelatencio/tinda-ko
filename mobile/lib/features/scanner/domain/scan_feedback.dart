/// What a scan result sounds and feels like. Day 3 (stock entry) and Day 4
/// (POS) reuse the same tones.
enum ScanTone {
  /// One short high beep: the code belongs to an item.
  found,

  /// Two low beeps: unknown (or no longer sellable) code.
  unknown,
}

/// The owner's scanner feedback preferences.
class ScanFeedbackSettings {
  const ScanFeedbackSettings({
    this.sound = true,
    this.volume = 80,
    this.vibration = true,
  });

  final bool sound;

  /// 0–100.
  final int volume;
  final bool vibration;

  bool get silent => !vibration && (!sound || volume == 0);
}

/// Plays scan feedback. Implementations must never throw: feedback is a
/// convenience and must not break scanning.
abstract class ScanFeedback {
  /// Feedback for an accepted scan. Requests that come too soon after the
  /// previous one are dropped (see [ScanFeedbackGate]).
  Future<void> play(ScanTone tone, ScanFeedbackSettings settings);

  /// The same feedback without the duplicate gate: Settings test buttons.
  Future<void> preview(ScanTone tone, ScanFeedbackSettings settings);

  /// Prepares the sounds before the first scan (scanner opened).
  Future<void> warmUp();
}

/// Drops feedback requests that arrive too soon after the previous one, so
/// duplicate callbacks or quick re-renders never produce repeated sounds.
class ScanFeedbackGate {
  ScanFeedbackGate({
    this.minInterval = const Duration(milliseconds: 300),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration minInterval;
  final DateTime Function() _clock;
  DateTime? _last;

  /// True when feedback may play now (and records it).
  bool allow() {
    final now = _clock();
    final last = _last;
    if (last != null && now.difference(last) < minInterval) return false;
    _last = now;
    return true;
  }
}
