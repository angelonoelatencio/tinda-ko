import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// Prevents a configuration where one sale would deduct the same stock
/// pool twice (Day 3.1).
///
/// Selling a size can take stock in three ways: its own pool (variant map),
/// its supply links, and the pools of its add-ons (an add-on's size maps
/// to a pool). The same pool through two of these is a double deduction.
/// Every way of creating such a pair is checked, whichever comes second:
///
/// - a supply link — [supplyConflicts];
/// - an add-on link — [addonConflicts];
/// - a size mapped to a pool — [mapConflicts].
///
/// Inactive (not deleted) add-on links count: reactivating one must not
/// bring a double deduction back. Read-only; callers run it inside their
/// own transaction.
class ConsumptionGuard {
  ConsumptionGuard(this._db, this._store);

  final AppDatabase _db;
  final String _store;

  Future<bool> _any(String sql, List<Object> vars) async =>
      await _db
          .customSelect(
            sql,
            variables: [for (final v in vars) Variable.withString(v as String)],
          )
          .getSingleOrNull() !=
      null;

  /// A supply link [variantId] (of [productId]) → pool [itemId] would
  /// duplicate the size's own pool or one of its add-ons' pools.
  Future<bool> supplyConflicts({
    required String variantId,
    required String productId,
    required String itemId,
  }) async {
    final own = await _any(
      'SELECT 1 FROM inventory_variant_maps WHERE store_id = ?1 '
      'AND variant_id = ?2 AND item_id = ?3 AND deleted_at_utc IS NULL LIMIT 1',
      [_store, variantId, itemId],
    );
    if (own) return true;
    return _any(
      'SELECT 1 FROM addon_links a JOIN inventory_variant_maps m '
      'ON m.variant_id = a.addon_variant_id AND m.deleted_at_utc IS NULL '
      'WHERE a.store_id = ?1 AND a.deleted_at_utc IS NULL AND m.item_id = ?2 '
      'AND (a.parent_variant_id = ?3 OR (a.parent_variant_id IS NULL '
      'AND a.parent_product_id = ?4)) LIMIT 1',
      [_store, itemId, variantId, productId],
    );
  }

  /// An add-on [addonVariantId] on [parentProductId] (all its sizes) or on
  /// one size [parentVariantId] would take a pool that the parent already
  /// takes through a supply link.
  Future<bool> addonConflicts({
    required String parentProductId,
    String? parentVariantId,
    required String addonVariantId,
  }) => _any(
    'SELECT 1 FROM inventory_variant_maps m '
    'JOIN inventory_supply_links s ON s.item_id = m.item_id '
    'AND s.store_id = m.store_id AND s.deleted_at_utc IS NULL '
    'JOIN product_variants sv ON sv.id = s.variant_id '
    'WHERE m.store_id = ?1 AND m.variant_id = ?2 AND m.deleted_at_utc IS NULL '
    'AND ${parentVariantId == null ? 'sv.product_id = ?3' : 's.variant_id = ?3'} '
    'LIMIT 1',
    [_store, addonVariantId, parentVariantId ?? parentProductId],
  );

  /// Mapping [variantId] to pool [itemId] would duplicate a supply link of
  /// the size itself, or of a parent that sells this size as an add-on.
  Future<bool> mapConflicts({
    required String variantId,
    required String itemId,
  }) async {
    final ownSupply = await _any(
      'SELECT 1 FROM inventory_supply_links WHERE store_id = ?1 '
      'AND variant_id = ?2 AND item_id = ?3 AND deleted_at_utc IS NULL LIMIT 1',
      [_store, variantId, itemId],
    );
    if (ownSupply) return true;
    return _any(
      'SELECT 1 FROM addon_links a '
      'JOIN inventory_supply_links s ON s.store_id = a.store_id '
      'AND s.item_id = ?3 AND s.deleted_at_utc IS NULL '
      'JOIN product_variants sv ON sv.id = s.variant_id '
      'WHERE a.store_id = ?1 AND a.deleted_at_utc IS NULL '
      'AND a.addon_variant_id = ?2 '
      'AND (a.parent_variant_id = s.variant_id OR (a.parent_variant_id IS NULL '
      'AND a.parent_product_id = sv.product_id)) LIMIT 1',
      [_store, variantId, itemId],
    );
  }
}
