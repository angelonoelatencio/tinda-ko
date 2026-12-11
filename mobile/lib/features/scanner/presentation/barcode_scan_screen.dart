import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/barcode_camera.dart';
import '../domain/scan_coordinator.dart';
import 'manual_barcode_dialog.dart';
import 'scanner_providers.dart';

/// Opens the full-screen scanner. Returns the confirmed code (scanned or
/// typed), or null when cancelled. Fully offline.
Future<String?> scanBarcode(BuildContext context) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const BarcodeScanScreen(),
      ),
    );

class BarcodeScanScreen extends ConsumerStatefulWidget {
  const BarcodeScanScreen({super.key});

  @override
  ConsumerState<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends ConsumerState<BarcodeScanScreen>
    with WidgetsBindingObserver {
  late final BarcodeCamera _camera = ref.read(barcodeCameraFactoryProvider)();
  final _coordinator = ScanCoordinator();
  StreamSubscription<List<DetectedCode>>? _sub;
  CameraFailure? _failure;
  bool _running = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sub = _camera.detections.listen(_onCodes);
    _coordinator.start();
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

  void _onCodes(List<DetectedCode> codes) {
    final code = _coordinator.onDetections(codes);
    if (code == null || !mounted) return; // Locked or unsupported.
    unawaited(HapticFeedback.mediumImpact());
    setState(() {});
  }

  void _rearm() => setState(_coordinator.rearm);

  Future<void> _typeManually() async {
    final code = await showManualBarcodeDialog(context);
    if (code != null && mounted) Navigator.of(context).pop(code);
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
    child: Padding(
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locked = _coordinator.lockedCode;
    final failure = _failure;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanTitle),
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
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: Colors.black,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (failure != null)
                      _failureView(l10n, failure)
                    else
                      _camera.preview((f) => _failureView(l10n, f)),
                    if (failure == null)
                      Center(
                        child: Container(
                          width: 280,
                          height: 160,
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
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (locked != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.scanFound(locked),
                        key: const Key('scan-found'),
                        style: theme.textTheme.headlineSmall,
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
                  ] else if (failure == null)
                    Text(
                      l10n.scanHint,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    key: const Key('scan-type-manually'),
                    onPressed: _typeManually,
                    icon: const Icon(Icons.keyboard_outlined),
                    label: Text(l10n.scanTypeManually),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
