import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/barcode_camera.dart';
import '../domain/scan_coordinator.dart';
import '../domain/scan_feedback.dart';
import 'manual_barcode_dialog.dart';
import 'scanner_providers.dart';

/// Opens the full-screen scanner as a picker. Returns the confirmed code
/// (scanned or typed), or null when cancelled. Fully offline.
Future<String?> scanBarcode(BuildContext context) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const BarcodeScanScreen<void>(),
      ),
    );

/// Actions a result panel can take on the scan screen.
class ScanControls<T> {
  const ScanControls({
    required this.scanAgain,
    required this.close,
    required this.replace,
    this.scanNext,
    this.feedback,
  });

  /// Clears the result and re-arms the camera for the next code.
  final VoidCallback scanAgain;

  /// Leaves the scanner (back to where it was opened).
  final VoidCallback close;

  /// Shows a new result for the same code (e.g. after registering it).
  final void Function(T result) replace;

  /// Continuous mode (POS): keep the result on screen and scan the next
  /// item; the code just handled is ignored while it stays in view.
  final VoidCallback? scanNext;

  /// Plays the scan tone (respecting the owner's sound settings), e.g.
  /// after an item is added from the result panel.
  final void Function(ScanTone tone)? feedback;
}

/// Turns a scanned code into a result shown on the scan screen itself.
///
/// Day 2 uses it for the dashboard price check; Day 3 (stock entry) and
/// Day 4 (POS) can plug in their own lookup and panel.
class ScanResolver<T> {
  const ScanResolver({
    required this.resolve,
    required this.toneOf,
    required this.panel,
    this.accept,
    this.autoContinue,
    this.idle,
    this.title,
  });

  /// Looks the code up. Read-only: a stale answer is dropped.
  final Future<T> Function(String code) resolve;

  /// Acts on a current (not stale) result before its feedback plays, e.g.
  /// the POS adds the item to the cart; returns the result to show.
  final Future<T> Function(String code, T result)? accept;

  /// True when scanning should continue at once after [result] (POS item
  /// added): the result stays visible and the next code is accepted.
  final bool Function(T result)? autoContinue;

  /// Shown in the sheet while waiting for a code (e.g. the cart total).
  final WidgetBuilder? idle;

  /// App bar title; defaults to the scanner title.
  final String? title;

  /// Feedback for a result; null plays nothing yet (e.g. the POS waits
  /// until an item is actually added, then calls [ScanControls.feedback]).
  final ScanTone? Function(T result) toneOf;
  final Widget Function(
    BuildContext context,
    String code,
    T result,
    ScanControls<T> controls,
  )
  panel;
}

/// The camera screen. Without a [resolver] it is a picker: the locked code
/// is returned with "Gamitin ito". With a [resolver] each locked code is
/// looked up and its result panel is shown below the camera.
class BarcodeScanScreen<T> extends ConsumerStatefulWidget {
  const BarcodeScanScreen({this.resolver, super.key});

  final ScanResolver<T>? resolver;

  @override
  ConsumerState<BarcodeScanScreen<T>> createState() =>
      _BarcodeScanScreenState<T>();
}

class _BarcodeScanScreenState<T> extends ConsumerState<BarcodeScanScreen<T>>
    with WidgetsBindingObserver {
  late final BarcodeCamera _camera = ref.read(barcodeCameraFactoryProvider)();
  final _coordinator = ScanCoordinator();
  StreamSubscription<List<DetectedCode>>? _sub;
  CameraFailure? _failure;
  bool _running = false;
  bool _disposed = false;

  // Lookup mode state.
  bool _resolving = false;
  bool _lookupFailed = false;
  T? _result;
  bool _hasResult = false;

  /// The code whose result (or lookup) is on screen. In continuous mode
  /// it stays shown while the camera is already scanning again.
  String? _shownCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sub = _camera.detections.listen(_onCodes);
    _coordinator.start();
    // Ready the beeps before the first code (TK-SCAN-001).
    unawaited(ref.read(scanFeedbackProvider).warmUp());
    unawaited(_startCamera());
  }

  Future<void> _startCamera() async {
    if (_running || _disposed) return;
    try {
      await _camera.start();
      _running = true;
      if (mounted) setState(() => _failure = null);
    } on CameraException catch (e) {
      if (mounted) setState(() => _failure = e.failure);
    }
  }

  Future<void> _stopCamera() async {
    if (!_running) return;
    _running = false;
    await _camera.stop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Release the camera whenever the app is not visible. ("inactive" is
    // skipped: Android reports it while the permission prompt is shown.)
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        unawaited(_stopCamera());
      case AppLifecycleState.resumed:
        unawaited(_startCamera());
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _feedback(ScanTone tone) => unawaited(
    ref
        .read(scanFeedbackProvider)
        .play(tone, ref.read(scanFeedbackSettingsProvider)),
  );

  void _onCodes(List<DetectedCode> codes) {
    final code = _coordinator.onDetections(codes);
    if (code == null || !mounted) return; // Locked or unsupported.
    unawaited(_accepted(code));
  }

  /// Runs once per locked code (the coordinator ignores repeats).
  Future<void> _accepted(String code) async {
    final resolver = widget.resolver;
    if (resolver == null) {
      _feedback(ScanTone.found);
      setState(() {});
      return;
    }
    setState(() {
      _resolving = true;
      _lookupFailed = false;
      _hasResult = false;
      _result = null;
      _shownCode = code;
    });
    T? result;
    try {
      result = await _coordinator.guard(() => resolver.resolve(code));
      if (result != null && mounted && _coordinator.lockedCode == code) {
        result = await resolver.accept?.call(code, result) ?? result;
      }
    } on Object {
      if (mounted && _coordinator.lockedCode == code) {
        setState(() {
          _resolving = false;
          _lookupFailed = true;
        });
      }
      return;
    }
    // A rearm or close happened meanwhile: drop the stale answer.
    if (!mounted || _coordinator.lockedCode != code || result == null) return;
    final tone = resolver.toneOf(result);
    if (tone != null) _feedback(tone);
    final next = resolver.autoContinue?.call(result) ?? false;
    setState(() {
      _resolving = false;
      _result = result;
      _hasResult = true;
      if (next) _coordinator.rearmContinuous();
    });
  }

  void _scanNext() => setState(_coordinator.rearmContinuous);

  void _rearm() => setState(() {
    _coordinator.rearm();
    _resolving = false;
    _lookupFailed = false;
    _hasResult = false;
    _result = null;
    _shownCode = null;
  });

  Future<void> _typeManually() async {
    final code = await showManualBarcodeDialog(context);
    if (code == null || !mounted) return;
    if (widget.resolver == null) {
      Navigator.of(context).pop(code);
      return;
    }
    final locked = _coordinator.submitManual(code);
    if (locked != null) await _accepted(locked);
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _coordinator.stop();
    unawaited(_sub?.cancel());
    unawaited(_stopCamera().then((_) => _camera.dispose()));
    super.dispose();
  }

  String _failureText(AppLocalizations l10n, CameraFailure f) => switch (f) {
    CameraFailure.permissionDenied => l10n.scanPermissionDenied,
    CameraFailure.unsupported ||
    CameraFailure.unavailable => l10n.scanUnavailable,
  };

  Widget _failureView(AppLocalizations l10n, CameraFailure f) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Semantics(
        liveRegion: true,
        child: Text(
          _failureText(l10n, f),
          key: const Key('scan-failure'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: Colors.white),
        ),
      ),
    ),
  );

  List<Widget> _pickerPanel(AppLocalizations l10n, String locked) => [
    Semantics(
      liveRegion: true,
      child: Text(
        l10n.scanFound(locked),
        key: const Key('scan-found'),
        style: Theme.of(context).textTheme.headlineSmall,
        textAlign: TextAlign.center,
      ),
    ),
    const SizedBox(height: 12),
    Row(
      children: [
        Expanded(
          child: OutlinedButton(
            key: const Key('scan-again'),
            onPressed: _rearm,
            child: Text(l10n.scanAgain),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            key: const Key('scan-use'),
            onPressed: () => Navigator.of(context).pop(locked),
            child: Text(l10n.scanUse),
          ),
        ),
      ],
    ),
  ];

  List<Widget> _lookupPanel(AppLocalizations l10n, String locked) {
    final theme = Theme.of(context);
    if (_resolving) {
      return [
        Row(
          key: const Key('scan-resolving'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                l10n.scanLookingUp,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ];
    }
    if (_lookupFailed) {
      return [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.scanLookupError,
            key: const Key('scan-lookup-error'),
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('scan-again'),
          onPressed: _rearm,
          child: Text(l10n.scanAgain),
        ),
      ];
    }
    if (_hasResult) {
      return [
        widget.resolver!.panel(
          context,
          locked,
          _result as T,
          ScanControls<T>(
            scanAgain: _rearm,
            scanNext: _scanNext,
            feedback: _feedback,
            close: () => Navigator.of(context).maybePop(),
            replace: (r) {
              if (mounted) setState(() => _result = r);
            },
          ),
        ),
      ];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locked = _coordinator.lockedCode;
    final failure = _failure;
    final lookup = widget.resolver != null;
    // In continuous mode a result stays on screen while scanning goes on.
    final shown = lookup ? _shownCode : locked;
    final idle = widget.resolver?.idle;

    final panel = <Widget>[
      if (shown != null)
        ...(lookup ? _lookupPanel(l10n, shown) : _pickerPanel(l10n, shown))
      else if (failure == null)
        Text(
          l10n.scanHint,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      const SizedBox(height: 8),
      if (locked == null || !lookup)
        if (failure != null)
          FilledButton.icon(
            key: const Key('scan-type-manually'),
            onPressed: _typeManually,
            icon: const Icon(Icons.keyboard_outlined),
            label: Text(l10n.scanTypeManually),
          )
        else
          OutlinedButton.icon(
            key: const Key('scan-type-manually'),
            onPressed: _typeManually,
            icon: const Icon(Icons.keyboard_outlined),
            label: Text(l10n.scanTypeManually),
          ),
      if (lookup && locked == null && idle != null) ...[
        const SizedBox(height: 12),
        idle(context),
      ],
    ];

    // Full-screen camera (Day 3.1): the preview fills the screen behind a
    // see-through top bar; hints, controls and results sit in a bottom
    // sheet over it. The sheet fits its content and scrolls when it is
    // taller than allowed (large text, inventory entry, keyboard open).
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white,
        title: Text(widget.resolver?.title ?? l10n.scanTitle),
        actions: [
          if (failure == null)
            IconButton(
              key: const Key('scan-torch'),
              tooltip: l10n.scanTorch,
              icon: const Icon(Icons.flashlight_on_outlined),
              onPressed: _camera.toggleTorch,
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          final frameWidth = (constraints.maxWidth - 48).clamp(160.0, 320.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                key: const Key('scan-camera-area'),
                color: Colors.black,
                child: failure != null
                    ? SafeArea(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: kToolbarHeight,
                            bottom: h * 0.35,
                          ),
                          child: _failureView(l10n, failure),
                        ),
                      )
                    : _camera.preview((f) => _failureView(l10n, f)),
              ),
              if (failure == null)
                Align(
                  alignment: const Alignment(0, -0.35),
                  child: IgnorePointer(
                    child: Container(
                      key: const Key('scan-frame'),
                      width: frameWidth,
                      height: frameWidth * 0.57,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: locked == null
                              ? Colors.white
                              : Colors.greenAccent,
                          width: 4,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  // Results may need most of the screen with large text;
                  // the camera stays visible above the sheet.
                  constraints: BoxConstraints(
                    maxHeight: h * (locked != null && lookup ? 0.85 : 0.6),
                  ),
                  child: Material(
                    key: const Key('scan-sheet'),
                    color: theme.colorScheme.surface,
                    elevation: 8,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SafeArea(
                      top: false,
                      child: SingleChildScrollView(
                        key: const Key('scan-panel'),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            ...panel,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
