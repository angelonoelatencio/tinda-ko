import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'database/app_database.dart';
import 'database/database_profile.dart';
import 'identity/local_identity.dart';
import 'session/data_paths.dart';
import 'session/session_controller.dart';
import 'session/write_lock.dart';

/// Opened in `main()` and injected with `overrideWithValue`/`overrideWith`.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final databaseProfileProvider = Provider<DatabaseProfile>(
  (ref) =>
      throw UnimplementedError('databaseProfileProvider must be overridden'),
);

final localIdentityProvider = Provider<LocalIdentity>(
  (ref) => throw UnimplementedError('localIdentityProvider must be overridden'),
);

final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version}+${info.buildNumber}';
});

/// Where this profile's database, photos and maintenance files live.
final dataPathsProvider = Provider<DataPaths>(
  (ref) => throw UnimplementedError('dataPathsProvider must be overridden'),
);

/// Shared by photo-changing writes and backup snapshots.
final writeLockProvider = Provider<WriteLock>((ref) => WriteLock());

final sessionControllerProvider = Provider<SessionController>(
  (ref) =>
      throw UnimplementedError('sessionControllerProvider must be overridden'),
);
