import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/barcode_camera.dart';

/// Makes a camera for one scan screen. Overridden with a fake in tests.
final barcodeCameraFactoryProvider = Provider<BarcodeCamera Function()>(
  (ref) => MobileScannerCamera.new,
);
