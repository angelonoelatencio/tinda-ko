import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../financial/data/financial_repository.dart';
import '../data/addon_repository.dart';
import '../data/deposit_repository.dart';
import '../data/favorites_repository.dart';
import '../data/unit_repository.dart';
import '../domain/deposits.dart';
import '../domain/units.dart';

final unitRepositoryProvider = Provider<UnitRepository>(
  (ref) => UnitRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

final addonRepositoryProvider = Provider<AddonRepository>(
  (ref) => AddonRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

final depositRepositoryProvider = Provider<DepositRepository>(
  (ref) => DepositRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

final financialRepositoryProvider = Provider<FinancialRepository>(
  (ref) => FinancialRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

final unitsProvider = StreamProvider.autoDispose<List<UnitDef>>(
  (ref) => ref.watch(unitRepositoryProvider).watchUnits(),
);

final favoritesProvider = StreamProvider.autoDispose<List<FavoriteView>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavorites(),
);

final favoriteVariantIdsProvider = StreamProvider.autoDispose<Set<String>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavoriteVariantIds(),
);

final financialServicesProvider =
    StreamProvider.autoDispose<List<FinancialServiceView>>(
      (ref) => ref.watch(financialRepositoryProvider).watchServices(),
    );

final addonLinksProvider = StreamProvider.autoDispose
    .family<List<AddonLinkView>, String>(
      (ref, productId) =>
          ref.watch(addonRepositoryProvider).watchForProduct(productId),
    );

/// Active bottle-deposit rules of a product's sizes, keyed by variant ID.
/// The family key is the variant IDs joined with ','.
final depositRulesProvider = StreamProvider.autoDispose
    .family<Map<String, DepositRule>, String>(
      (ref, variantIds) => ref
          .watch(depositRepositoryProvider)
          .watchForVariants(
            variantIds.isEmpty ? const [] : variantIds.split(','),
          ),
    );
