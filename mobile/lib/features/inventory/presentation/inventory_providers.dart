import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers.dart';
import '../data/inventory_repository.dart';
import '../domain/inventory_models.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

/// Search text and chips of the inventory list.
class InventoryFilterNotifier extends Notifier<InventoryFilter> {
  @override
  InventoryFilter build() => const InventoryFilter();

  void set(InventoryFilter f) => state = f;
}

final inventoryFilterProvider =
    NotifierProvider<InventoryFilterNotifier, InventoryFilter>(
      InventoryFilterNotifier.new,
    );

final inventoryListProvider = StreamProvider<List<InventoryItem>>(
  (ref) => ref
      .watch(inventoryRepositoryProvider)
      .watchItems(ref.watch(inventoryFilterProvider)),
);

final inventoryCountsProvider = StreamProvider<InventoryCounts>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchCounts(),
);

final inventoryItemProvider = StreamProvider.family<InventoryItem?, String>(
  (ref, id) => ref.watch(inventoryRepositoryProvider).watchItem(id),
);

/// A fresh idempotency key. Each form takes one when it opens and reuses it
/// for every save attempt, so a double tap or retry posts once.
String newOperationId() => const Uuid().v4();
