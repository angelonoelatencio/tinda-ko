import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'backup_service.dart';

/// A backup file the owner picked for restore.
class PickedBackup {
  const PickedBackup({required this.name, required this.open, this.length});
  final String name;
  final int? length;
  final Stream<List<int>> Function() open;
}

/// The system document picker (Storage Access Framework on Android): the
/// owner chooses where backups go and which file to restore. No storage
/// permission is needed. Abstracted so tests use a fake.
abstract interface class BackupFiles {
  /// Returns the saved file's display name, or null when cancelled.
  Future<String?> save(File archive, String suggestedName);

  /// Returns null when cancelled.
  Future<PickedBackup?> pick();
}

class SystemBackupFiles implements BackupFiles {
  const SystemBackupFiles();

  @override
  Future<String?> save(File archive, String suggestedName) async {
    final Uri? uri;
    if (FilePicker.supportsSaveFileFromStream) {
      uri = await FilePicker.saveFileFromStream(
        fileName: suggestedName,
        mimeType: BackupFormat.mimeType,
        data: archive.openRead().map(Uint8List.fromList),
      );
    } else {
      uri = await FilePicker.saveFile(
        fileName: suggestedName,
        mimeType: BackupFormat.mimeType,
        bytes: await archive.readAsBytes(),
      );
    }
    return uri == null ? null : suggestedName;
  }

  @override
  Future<PickedBackup?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return PickedBackup(
      name: file.name,
      length: file.lengthSync(),
      open: file.readAsByteStream,
    );
  }
}
