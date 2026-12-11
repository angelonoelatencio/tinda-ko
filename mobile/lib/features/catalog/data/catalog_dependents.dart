import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import 'catalog_payloads.dart';

/// Retires configuration that points at a product or variant being deleted
/// (add-on links, deposit rules, favorites, service pricing), inside the
/// caller's transaction, with an outbox tombstone for each. Children go
/// before their parent, so a future server never sees orphans.
class CatalogDependents {
  CatalogDependents(this._db, this._storeId, this._sync);

  final AppDatabase _db;
  final String _storeId;
  final SyncRecorder _sync;

  /// Counts what deleting [productId] would deactivate.
  Future<({int addonLinks, int deposits, int favorites})> countForProduct(
    String productId,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT '
          '(SELECT COUNT(*) FROM addon_links a WHERE a.store_id = ?1 '
          'AND a.deleted_at_utc IS NULL AND (a.parent_product_id = ?2 OR '
          'a.addon_variant_id IN (SELECT id FROM product_variants WHERE '
          'product_id = ?2))) AS addons, '
          '(SELECT COUNT(*) FROM deposit_rules d WHERE d.store_id = ?1 '
          'AND d.deleted_at_utc IS NULL AND d.variant_id IN (SELECT id FROM '
          'product_variants WHERE product_id = ?2)) AS deposits, '
          '(SELECT COUNT(*) FROM favorites f WHERE f.store_id = ?1 '
          'AND f.deleted_at_utc IS NULL AND f.variant_id IN (SELECT id FROM '
          'product_variants WHERE product_id = ?2)) AS favorites',
          variables: [
            Variable.withString(_storeId),
            Variable.withString(productId),
          ],
          readsFrom: {
            _db.addonLinks,
            _db.depositRules,
            _db.favorites,
            _db.productVariants,
          },
        )
        .getSingle();
    return (
      addonLinks: row.read<int>('addons'),
      deposits: row.read<int>('deposits'),
      favorites: row.read<int>('favorites'),
    );
  }

  /// Add-on links whose parent is [productId].
  Future<void> retireForProduct(String productId, int now) async {
    final links =
        await (_db.select(_db.addonLinks)..where(
              (a) =>
                  a.storeId.equals(_storeId) &
                  a.parentProductId.equals(productId) &
                  a.deletedAtUtc.isNull(),
            ))
            .get();
    for (final a in links) {
      await retireAddon(a, now);
    }
  }

  /// Everything that references [variantId].
  Future<void> retireForVariant(String variantId, int now) async {
    final links =
        await (_db.select(_db.addonLinks)..where(
              (a) =>
                  a.storeId.equals(_storeId) &
                  a.deletedAtUtc.isNull() &
                  (a.parentVariantId.equals(variantId) |
                      a.addonVariantId.equals(variantId)),
            ))
            .get();
    for (final a in links) {
      await retireAddon(a, now);
    }
    final deposits =
        await (_db.select(_db.depositRules)..where(
              (d) =>
                  d.storeId.equals(_storeId) &
                  d.variantId.equals(variantId) &
                  d.deletedAtUtc.isNull(),
            ))
            .get();
    for (final d in deposits) {
      await (_db.update(_db.depositRules)..where((t) => t.id.equals(d.id)))
          .write(_tombstone(DepositRulesCompanion.new, d.version, now));
      await _record(
        SyncEntityType.depositRule,
        d.id,
        depositPayload(
          await (_db.select(
            _db.depositRules,
          )..where((t) => t.id.equals(d.id))).getSingle(),
        ),
      );
    }
    final favorites =
        await (_db.select(_db.favorites)..where(
              (f) =>
                  f.storeId.equals(_storeId) &
                  f.variantId.equals(variantId) &
                  f.deletedAtUtc.isNull(),
            ))
            .get();
    for (final f in favorites) {
      await (_db.update(_db.favorites)..where((t) => t.id.equals(f.id))).write(
        _tombstone(FavoritesCompanion.new, f.version, now),
      );
      await _record(
        SyncEntityType.favorite,
        f.id,
        favoritePayload(
          await (_db.select(
            _db.favorites,
          )..where((t) => t.id.equals(f.id))).getSingle(),
        ),
      );
    }
    final pricing =
        await (_db.select(_db.servicePricing)..where(
              (s) => s.variantId.equals(variantId) & s.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (pricing != null) {
      await (_db.update(
        _db.servicePricing,
      )..where((t) => t.variantId.equals(variantId))).write(
        ServicePricingCompanion(
          deletedAtUtc: Value(now),
          updatedAtUtc: Value(now),
          version: Value(pricing.version + 1),
        ),
      );
      final row = await (_db.select(
        _db.servicePricing,
      )..where((t) => t.variantId.equals(variantId))).getSingle();
      await _record(
        SyncEntityType.servicePricing,
        variantId,
        servicePricingPayload(row),
      );
    }
  }

  Future<void> retireAddon(AddonLink a, int now) async {
    await (_db.update(_db.addonLinks)..where((t) => t.id.equals(a.id))).write(
      AddonLinksCompanion(
        deletedAtUtc: Value(now),
        updatedAtUtc: Value(now),
        version: Value(a.version + 1),
        active: const Value(false),
      ),
    );
    final row = await (_db.select(
      _db.addonLinks,
    )..where((t) => t.id.equals(a.id))).getSingle();
    await _record(SyncEntityType.addonLink, a.id, addonPayload(row));
  }

  static C _tombstone<C>(
    C Function({
      Value<int?> deletedAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
    })
    make,
    int version,
    int now,
  ) => make(
    deletedAtUtc: Value(now),
    updatedAtUtc: Value(now),
    version: Value(version + 1),
  );

  Future<void> _record(String type, String id, Map<String, Object?> payload) =>
      _sync.record(
        entityType: type,
        entityId: id,
        operationType: SyncOperationType.delete,
        payload: payload,
      );
}
