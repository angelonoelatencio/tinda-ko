import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/presentation/settings_providers.dart';
import '../data/barcode_camera.dart';
import '../data/device_scan_feedback.dart';
import '../domain/scan_feedback.dart';

/// Makes a camera for one scan screen. Overridden with a fake in tests.
final barcodeCameraFactoryProvider = Provider<BarcodeCamera Function()>(
  (ref) => MobileScannerCamera.new,
);

/// Beep and vibration player, shared by every scan screen. Overridden with a
/// recording fake in tests.
final scanFeedbackProvider = Provider<ScanFeedback>((ref) {
  final feedback = DeviceScanFeedback();
  ref.onDispose(feedback.dispose);
  return feedback;
});

/// The owner's current scanner feedback preferences.
final scanFeedbackSettingsProvider = Provider<ScanFeedbackSettings>((ref) {
  final p = ref.watch(currentPreferencesProvider);
  return ScanFeedbackSettings(
    sound: p.scanSound,
    volume: p.scanVolume,
    vibration: p.scanVibration,
  );
});
