import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/store_repository.dart';

final storeRepositoryProvider = Provider<StoreRepository>(
  (ref) => StoreRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
  ),
);

/// Store record read before the first frame (decides first-run setup).
/// Overridden at startup.
final initialStoreInfoProvider = Provider<StoreInfo>(
  (ref) => throw UnimplementedError('initialStoreInfoProvider'),
);

final storeInfoProvider = StreamProvider<StoreInfo>(
  (ref) => ref.watch(storeRepositoryProvider).watchStore(),
);

final currentStoreInfoProvider = Provider<StoreInfo>(
  (ref) =>
      ref.watch(storeInfoProvider).value ?? ref.watch(initialStoreInfoProvider),
);
