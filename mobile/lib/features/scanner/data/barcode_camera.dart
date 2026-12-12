import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as ms;

import '../domain/scan_coordinator.dart';

/// Why the camera cannot scan.
enum CameraFailure { permissionDenied, unsupported, unavailable }

class CameraException implements Exception {
  const CameraException(this.failure);
  final CameraFailure failure;

  @override
  String toString() => 'CameraException($failure)';
}

/// The camera, seen by the scan screen. The real one wraps mobile_scanner
/// with Google's bundled (on-device) barcode model: no network, no Play
/// Services model download. Widget tests use a fake.
abstract interface class BarcodeCamera {
  /// Codes seen in each analysed frame.
  Stream<List<DetectedCode>> get detections;

  /// Starts the preview. Throws [CameraException].
  Future<void> start();

  /// Releases the camera (screen hidden, app in background, done).
  Future<void> stop();

  Future<void> toggleTorch();

  /// The live preview. [onError] builds the message shown instead of the
  /// preview when the camera fails after starting.
  Widget preview(Widget Function(CameraFailure failure) onError);

  Future<void> dispose();
}

/// Supported product codes only (retail EAN/UPC plus Code 128 shelf labels).
const scannerFormats = [
  ms.BarcodeFormat.ean13,
  ms.BarcodeFormat.ean8,
  ms.BarcodeFormat.upcA,
  ms.BarcodeFormat.upcE,
  ms.BarcodeFormat.code128,
];

class MobileScannerCamera implements BarcodeCamera {
  MobileScannerCamera()
    : _controller = ms.MobileScannerController(
        autoStart: false,
        formats: scannerFormats,
        detectionSpeed: ms.DetectionSpeed.normal,
      );

  final ms.MobileScannerController _controller;

  static ScanFormat _format(ms.BarcodeFormat f) => switch (f) {
    ms.BarcodeFormat.ean13 => ScanFormat.ean13,
    ms.BarcodeFormat.ean8 => ScanFormat.ean8,
    ms.BarcodeFormat.upcA => ScanFormat.upcA,
    ms.BarcodeFormat.upcE => ScanFormat.upcE,
    ms.BarcodeFormat.code128 => ScanFormat.code128,
    _ => ScanFormat.other,
  };

  static CameraFailure _failure(ms.MobileScannerErrorCode code) =>
      switch (code) {
        ms.MobileScannerErrorCode.permissionDenied =>
          CameraFailure.permissionDenied,
        ms.MobileScannerErrorCode.unsupported => CameraFailure.unsupported,
        _ => CameraFailure.unavailable,
      };

  @override
  Stream<List<DetectedCode>> get detections => _controller.barcodes.map(
    (capture) => [
      for (final b in capture.barcodes)
        // rawValue keeps leading zeros exactly as printed.
        if (b.rawValue != null) DetectedCode(b.rawValue!, _format(b.format)),
    ],
  );

  @override
  Future<void> start() async {
    try {
      await _controller.start();
    } on ms.MobileScannerException catch (e) {
      throw CameraException(_failure(e.errorCode));
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _controller.stop();
    } on ms.MobileScannerException {
      // Already stopped or disposed: nothing to release.
    }
  }

  @override
  Future<void> toggleTorch() async {
    try {
      await _controller.toggleTorch();
    } on ms.MobileScannerException {
      // No torch on this device; the button simply does nothing.
    }
  }

  @override
  Widget preview(Widget Function(CameraFailure failure) onError) =>
      ms.MobileScanner(
        controller: _controller,
        fit: BoxFit.cover,
        // The screen manages start/stop with its own lifecycle observer.
        useAppLifecycleState: false,
        errorBuilder: (context, error) => onError(_failure(error.errorCode)),
      );

  @override
  Future<void> dispose() => _controller.dispose();
}
