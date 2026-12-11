import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// A photo file already written to app-private storage but not yet
/// referenced by the database. Discard it if the database write fails.
class StagedPhoto {
  const StagedPhoto({
    required this.id,
    required this.relativePath,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256,
  });

  final String id;
  final String relativePath;
  final String mimeType;
  final int sizeBytes;
  final String sha256;
}

/// What a product save does with the photo.
sealed class PhotoChange {
  const PhotoChange();
}

class KeepPhoto extends PhotoChange {
  const KeepPhoto();
}

class RemovePhoto extends PhotoChange {
  const RemovePhoto();
}

class ReplacePhoto extends PhotoChange {
  const ReplacePhoto(this.staged);
  final StagedPhoto staged;
}

enum PhotoError { unsupportedFormat, tooLarge, empty, undecodable }

class PhotoException implements Exception {
  const PhotoException(this.code);
  final PhotoError code;

  @override
  String toString() => 'PhotoException(${code.name})';
}

/// Checks that bytes decode as an image. Injected so unit tests need no
/// image codec; the app uses [decodeWithFlutter].
typedef ImageDecodeCheck = Future<bool> Function(Uint8List bytes);

Future<bool> decodeWithFlutter(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 8);
    final frame = await codec.getNextFrame();
    frame.image.dispose();
    codec.dispose();
    return true;
  } on Object {
    return false;
  }
}

/// Product photos in app-private storage, one folder per database profile.
///
/// Files are named `<uuid>.<ext>` and referenced by relative path only.
/// Filesystem and SQLite are not one transaction, so callers stage first,
/// commit the database, and only then retire old files.
class PhotoStorage {
  PhotoStorage(this.root, {ImageDecodeCheck? decodeCheck})
    : _decodeCheck = decodeCheck ?? decodeWithFlutter;

  /// e.g. `<app documents>/photos/tindako`.
  final Directory root;
  final ImageDecodeCheck _decodeCheck;

  /// Hard limit after the picker's own resize/compression (target < 1 MB).
  static const maxBytes = 3 * 1024 * 1024;

  /// Long-edge limit requested from the picker.
  static const maxEdgePx = 1200.0;

  /// JPEG quality requested from the picker.
  static const pickerQuality = 80;

  static final _safeName = RegExp(r'^[0-9a-f-]{36}\.(jpg|png|webp)$');

  /// Resolves a stored relative path; refuses anything that could escape
  /// [root] (absolute paths, separators, `..`).
  File fileFor(String relativePath) {
    if (!_safeName.hasMatch(relativePath)) {
      throw ArgumentError.value(relativePath, 'relativePath', 'unsafe');
    }
    return File(p.join(root.path, relativePath));
  }

  static String? sniffMime(Uint8List b) {
    if (b.length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (b.length >= 8 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return 'image/png';
    }
    if (b.length >= 12 &&
        String.fromCharCodes(b.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(b.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }
    return null;
  }

  static String _ext(String mime) => switch (mime) {
    'image/png' => 'png',
    'image/webp' => 'webp',
    _ => 'jpg',
  };

  /// Validates [bytes] and writes them as `<id>.<ext>` (via a temp file and
  /// rename, so a crash never leaves a half-written photo under its name).
  Future<StagedPhoto> stage(Uint8List bytes, {required String id}) async {
    if (bytes.isEmpty) throw const PhotoException(PhotoError.empty);
    if (bytes.length > maxBytes) {
      throw const PhotoException(PhotoError.tooLarge);
    }
    final mime = sniffMime(bytes);
    if (mime == null) {
      throw const PhotoException(PhotoError.unsupportedFormat);
    }
    if (!await _decodeCheck(bytes)) {
      throw const PhotoException(PhotoError.undecodable);
    }
    final relative = '$id.${_ext(mime)}';
    final target = fileFor(relative);
    await root.create(recursive: true);
    final temp = File('${target.path}.part');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(target.path);
    return StagedPhoto(
      id: id,
      relativePath: relative,
      mimeType: mime,
      sizeBytes: bytes.length,
      sha256: sha256.convert(bytes).toString(),
    );
  }

  /// Deletes a file if present. Never throws for a missing file.
  Future<void> delete(String relativePath) async {
    final f = fileFor(relativePath);
    if (await f.exists()) await f.delete();
  }

  /// Removes leftover `.part` files from interrupted writes.
  Future<void> cleanTemporaryFiles() async {
    if (!await root.exists()) return;
    await for (final e in root.list()) {
      if (e is File && e.path.endsWith('.part')) await e.delete();
    }
  }
}
