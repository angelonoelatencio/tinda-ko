import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'database/app_database.dart';
import 'database/database_profile.dart';
import 'identity/local_identity.dart';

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
