import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:tindako/features/scanner/data/barcode_camera.dart';
import 'package:tindako/features/scanner/domain/scan_coordinator.dart';

/// Stands in for the device camera: tests push detections by hand. No
/// optical decoding happens in automated tests.
class FakeCamera implements BarcodeCamera {
  FakeCamera({this.failure});

  final CameraFailure? failure;
  final _codes = StreamController<List<DetectedCode>>.broadcast();
  int starts = 0;
  int stops = 0;
  int torchToggles = 0;
  bool disposed = false;

  void emit(String value, [ScanFormat format = ScanFormat.code128]) =>
      _codes.add([DetectedCode(value, format)]);

  /// A frame with no code in view (the item was moved away).
  void emitNone() => _codes.add(const []);

  @override
  Stream<List<DetectedCode>> get detections => _codes.stream;

  @override
  Future<void> start() async {
    starts++;
    if (failure != null) throw CameraException(failure!);
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> toggleTorch() async => torchToggles++;

  @override
  Widget preview(Widget Function(CameraFailure failure) onError) =>
      const ColoredBox(key: Key('fake-preview'), color: Colors.black);

  @override
  Future<void> dispose() async {
    disposed = true;
    await _codes.close();
  }
}
