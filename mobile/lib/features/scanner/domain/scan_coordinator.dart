/// Barcode formats the scanner accepts.
enum ScanFormat { ean13, ean8, upcA, upcE, code128, other }

/// One code reported by the camera adapter.
class DetectedCode {
  const DetectedCode(this.value, this.format);
  final String value;
  final ScanFormat format;
}

enum ScanPhase { idle, scanning, locked, stopped }

/// Pure scan state machine, independent of the camera and the UI.
///
/// - Accepts the first supported, non-empty code while [ScanPhase.scanning]
///   and then locks: repeated frames and duplicate callbacks are ignored.
/// - Scanning resumes only on an explicit [rearm].
/// - [guard] drops results of lookups that were superseded by a rearm or a
///   stop, so a stale answer never shows for a newer scan.
class ScanCoordinator {
  ScanCoordinator({
    DateTime Function()? clock,
    this.absenceGap = defaultAbsenceGap,
    this.accepted = const {
      ScanFormat.ean13,
      ScanFormat.ean8,
      ScanFormat.upcA,
      ScanFormat.upcE,
      ScanFormat.code128,
    },
  }) : _clock = clock ?? DateTime.now;

  /// How long a held code must go unseen before it counts as having left
  /// the view (POS continuous mode). mobile_scanner 7.5 on Android never
  /// reports a frame without a code, but re-reports a code that stays in
  /// view about every 250 ms (`DetectionSpeed.normal`), so a gap this long
  /// means the item was moved away and brought back.
  static const defaultAbsenceGap = Duration(milliseconds: 1500);

  final DateTime Function() _clock;
  final Duration absenceGap;
  final Set<ScanFormat> accepted;
  ScanPhase _phase = ScanPhase.idle;
  String? _lockedCode;
  int _generation = 0;

  /// Codes accepted in continuous mode that are still in view (POS), with
  /// when each was last seen.
  final _inView = <String, DateTime>{};

  ScanPhase get phase => _phase;
  String? get lockedCode => _lockedCode;

  /// Codes ignored until they leave the camera's view.
  Set<String> get suppressed => Set.unmodifiable(_inView.keys);

  void start() {
    if (_phase == ScanPhase.idle || _phase == ScanPhase.stopped) {
      _phase = ScanPhase.scanning;
    }
  }

  /// Returns the accepted code, or null when the frame is ignored.
  String? onDetections(Iterable<DetectedCode> codes) {
    if (_phase != ScanPhase.scanning) return null;
    if (_inView.isNotEmpty) {
      // A suppressed code has left the view when this frame shows other
      // codes without it, when the frame is empty (platforms that report
      // empty frames), or when it went unseen for [absenceGap]. The next
      // time it is seen is a deliberate new scan.
      final now = _clock();
      final seen = {for (final c in codes) c.value.trim()};
      _inView.removeWhere(
        (v, last) => !seen.contains(v) || now.difference(last) >= absenceGap,
      );
      for (final v in seen) {
        if (_inView.containsKey(v)) _inView[v] = now;
      }
    }
    for (final c in codes) {
      final value = c.value.trim();
      if (value.isEmpty || !accepted.contains(c.format)) continue;
      if (_inView.containsKey(value)) continue; // Same item still in view.

      _phase = ScanPhase.locked;
      _lockedCode = value;
      _generation++;
      return value;
    }
    return null;
  }

  /// A code typed by hand (camera denied, damaged label). Locks like a
  /// scan; returns null when stopped or the text is blank.
  String? submitManual(String code) {
    final value = code.trim();
    if (_phase == ScanPhase.stopped || value.isEmpty) return null;
    _phase = ScanPhase.locked;
    _lockedCode = value;
    _generation++;
    return value;
  }

  /// Explicitly scan again (the same code may be accepted at once).
  void rearm() {
    if (_phase == ScanPhase.stopped) return;
    _inView.clear();
    _lockedCode = null;
    _generation++;
    _phase = ScanPhase.scanning;
  }

  /// Continuous scanning (POS): scan the next item at once, but ignore the
  /// code just accepted while it stays in view, so a product held under
  /// the camera is added once. It counts again once it has left the view
  /// (see [onDetections]) or after an explicit [rearm]; a different code is
  /// accepted at once. A held code keeps refreshing its last sighting, so
  /// no timer ever adds it again by itself.
  void rearmContinuous() {
    if (_phase == ScanPhase.stopped) return;
    if (_lockedCode != null) _inView[_lockedCode!] = _clock();
    _lockedCode = null;
    _generation++;
    _phase = ScanPhase.scanning;
  }

  /// Camera released (navigation, background, dispose).
  void stop() {
    _generation++;
    _phase = ScanPhase.stopped;
  }

  /// Runs [lookup]; returns null if a rearm/stop happened meanwhile.
  Future<T?> guard<T>(Future<T> Function() lookup) async {
    final g = _generation;
    final result = await lookup();
    return g == _generation ? result : null;
  }
}
