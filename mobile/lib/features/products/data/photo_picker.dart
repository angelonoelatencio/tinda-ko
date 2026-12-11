import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'photo_storage.dart';

enum PhotoSource { camera, gallery }

enum PickerFailure { permissionDenied, unavailable }

class PhotoPickerException implements Exception {
  const PhotoPickerException(this.code);
  final PickerFailure code;

  @override
  String toString() => 'PhotoPickerException(${code.name})';
}

/// Device photo selection. Returns null when the user cancels.
/// Abstracted so widget tests never open a real picker.
abstract interface class PhotoPicker {
  Future<Uint8List?> pick(PhotoSource source);

  /// Android may destroy the activity while the camera is open; the picked
  /// image is then delivered on the next launch. Null when nothing is lost.
  Future<Uint8List?> recoverLost();
}

/// [ImagePicker] with on-device resize to [PhotoStorage.maxEdgePx] and
/// JPEG compression, so stored photos stay small (typically well < 1 MB).
/// Uses the system photo picker and camera intent: no storage or camera
/// permission is declared by the app.
class ImagePickerAdapter implements PhotoPicker {
  ImagePickerAdapter([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: PhotoStorage.maxEdgePx,
        maxHeight: PhotoStorage.maxEdgePx,
        imageQuality: PhotoStorage.pickerQuality,
        requestFullMetadata: false,
      );
      return file == null ? null : await file.readAsBytes();
    } on PlatformException catch (e) {
      throw PhotoPickerException(
        e.code.contains('access_denied') || e.code.contains('permission')
            ? PickerFailure.permissionDenied
            : PickerFailure.unavailable,
      );
    }
  }

  @override
  Future<Uint8List?> recoverLost() async {
    try {
      final response = await _picker.retrieveLostData();
      if (response.isEmpty) return null;
      final file = response.file;
      return file == null ? null : await file.readAsBytes();
    } on Object {
      return null; // Recovery is best-effort.
    }
  }
}
