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
    this.accepted = const {
      ScanFormat.ean13,
      ScanFormat.ean8,
      ScanFormat.upcA,
      ScanFormat.upcE,
      ScanFormat.code128,
    },
  });

  final Set<ScanFormat> accepted;
  ScanPhase _phase = ScanPhase.idle;
  String? _lockedCode;
  int _generation = 0;

  /// Codes accepted in continuous mode that are still in view (POS).
  final _inView = <String>{};

  ScanPhase get phase => _phase;
  String? get lockedCode => _lockedCode;

  /// Codes ignored until they leave the camera's view.
  Set<String> get suppressed => Set.unmodifiable(_inView);

  void start() {
    if (_phase == ScanPhase.idle || _phase == ScanPhase.stopped) {
      _phase = ScanPhase.scanning;
    }
  }

  /// Returns the accepted code, or null when the frame is ignored.
  String? onDetections(Iterable<DetectedCode> codes) {
    if (_phase != ScanPhase.scanning) return null;
    if (_inView.isNotEmpty) {
      // A suppressed code missing from this frame has left the view: the
      // next time it is seen is a deliberate new scan.
      final seen = {for (final c in codes) c.value.trim()};
      _inView.removeWhere((v) => !seen.contains(v));
    }
    for (final c in codes) {
      final value = c.value.trim();
      if (value.isEmpty || !accepted.contains(c.format)) continue;
      if (_inView.contains(value)) continue; // Same item still in view.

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
  /// the camera is added once. It counts again after a frame without it,
  /// or after an explicit [rearm]; a different code is accepted at once.
  /// Not a timer: if the camera never reports an empty frame, the same
  /// code simply waits for [rearm] (or the cart's + button).
  void rearmContinuous() {
    if (_phase == ScanPhase.stopped) return;
    if (_lockedCode != null) _inView.add(_lockedCode!);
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
