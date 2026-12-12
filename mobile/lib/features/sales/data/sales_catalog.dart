import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../catalog/data/unit_repository.dart';
import '../../catalog/domain/addons.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/domain/deposits.dart';
import '../../catalog/domain/service_pricing.dart';
import '../../inventory/domain/inventory_models.dart';
import '../../inventory/domain/stock_math.dart';
import '../domain/sale_models.dart';

/// What the attendant sees about a size's stock before adding it.
class StockHint {
  const StockHint({required this.status, this.availableUnits});

  /// NULL when the item keeps no stock count (services, untracked).
  final StockStatus? status;

  /// Whole selling units available (tracked, initialized pools).
  final int? availableUnits;

  /// A tracked size without a stock pool yet.
  bool get needsSetup => status == StockStatus.uninitialized;
}

/// Reads the catalog and stock a quote needs ([CatalogSnapshot]). Read-only:
/// run inside the checkout transaction so the sale is priced and checked
/// against exactly what it posts.
class SalesCatalog {
  SalesCatalog(this._db, this._store);

  final AppDatabase _db;
  final String _store;

  /// Sellables for [variantIds] (deleted ones are absent) with their
  /// add-on targets, plus every pool any of them uses.
  Future<CatalogSnapshot> load(Iterable<String> variantIds) async {
    final ids = variantIds.toSet();
    final sellables = await _sellables(ids, withAddons: true);
    final itemIds = <String>{};
    void collect(SellableInfo s) {
      if (s.pool != null) itemIds.add(s.pool!.itemId);
      if (s.container != null) itemIds.add(s.container!.itemId);
      itemIds.addAll(s.supplies.map((u) => u.itemId));
      for (final a in s.addons) {
        if (a.target != null) collect(a.target!);
      }
    }

    sellables.values.forEach(collect);
    return CatalogSnapshot(sellables: sellables, pools: await pools(itemIds));
  }

  /// Stock hints for the search list and favorites.
  Future<Map<String, StockHint>> stockHints(Iterable<String> variantIds) async {
    final snap = await load(variantIds);
    return {
      for (final s in snap.sellables.values) s.variantId: _hint(s, snap.pools),
    };
  }

  static StockHint _hint(SellableInfo s, Map<String, PoolInfo> pools) {
    if (!s.stockTracked) return const StockHint(status: null);
    final use = s.pool;
    final pool = use == null ? null : pools[use.itemId];
    if (pool == null || !pool.usable) {
      return const StockHint(status: StockStatus.uninitialized);
    }
    final units = availableUnits(pool.onHand, use!.perUnit);
    return StockHint(
      status: units == 0 ? StockStatus.out : StockStatus.inStock,
      availableUnits: units,
    );
  }

  Future<Map<String, PoolInfo>> pools(Set<String> itemIds) async {
    if (itemIds.isEmpty) return const {};
    final rows = await _db
        .customSelect(
          'SELECT i.id, i.item_kind, i.label, i.active, i.initialized_at_utc, '
          'b.quantity, p.name AS pname FROM inventory_items i '
          'JOIN inventory_balances b ON b.item_id = i.id '
          'LEFT JOIN products p ON p.id = i.product_id '
          'WHERE i.store_id = ? AND i.deleted_at_utc IS NULL '
          'AND i.id IN (${_marks(itemIds.length)})',
          variables: [
            Variable.withString(_store),
            for (final id in itemIds) Variable.withString(id),
          ],
        )
        .get();
    return {
      for (final r in rows)
        r.read<String>('id'): PoolInfo(
          itemId: r.read<String>('id'),
          name: _poolName(
            r.readNullable<String>('pname'),
            r.readNullable<String>('label'),
          ),
          initialized: r.readNullable<int>('initialized_at_utc') != null,
          active: r.read<bool>('active'),
          onHand: r.read<int>('quantity'),
          isContainer:
              r.read<String>('item_kind') == InventoryItemKind.container.code,
        ),
    };
  }

  static String _poolName(String? product, String? label) =>
      switch ((product, label)) {
        (final p?, final l?) => '$p ($l)',
        (final p?, null) => p,
        (null, final l?) => l,
        _ => '?',
      };

  static String _marks(int n) => List.filled(n, '?').join(', ');

  Future<Map<String, SellableInfo>> _sellables(
    Set<String> ids, {
    required bool withAddons,
  }) async {
    if (ids.isEmpty) return const {};
    final vars = [for (final id in ids) Variable.withString(id)];
    final rows = await _db
        .customSelect(
          'SELECT v.id, v.product_id, v.label, v.selling_price_centavos, '
          'v.barcode, p.name, p.sku, p.kind, p.stock_policy, p.charge_class '
          'FROM product_variants v JOIN products p ON p.id = v.product_id '
          'WHERE v.store_id = ? AND v.deleted_at_utc IS NULL '
          'AND p.deleted_at_utc IS NULL AND v.id IN (${_marks(ids.length)})',
          variables: [Variable.withString(_store), ...vars],
        )
        .get();
    if (rows.isEmpty) return const {};
    final found = {for (final r in rows) r.read<String>('id')};
    final productIds = {for (final r in rows) r.read<String>('product_id')};

    final pricing = {
      for (final p
          in await (_db.select(_db.servicePricing)..where(
                (s) =>
                    s.storeId.equals(_store) &
                    s.deletedAtUtc.isNull() &
                    s.variantId.isIn(found),
              ))
              .get())
        p.variantId: p,
    };
    final unitIds = {
      for (final p in pricing.values)
        if (p.unitId != null) p.unitId!,
    };
    final units = {
      for (final u
          in unitIds.isEmpty
              ? const <UnitDefinition>[]
              : await (_db.select(
                  _db.unitDefinitions,
                )..where((u) => u.id.isIn(unitIds))).get())
        u.id: UnitRepository.toDef(u),
    };
    final deposits = {
      for (final d
          in await (_db.select(_db.depositRules)..where(
                (d) =>
                    d.storeId.equals(_store) &
                    d.deletedAtUtc.isNull() &
                    d.variantId.isIn(found),
              ))
              .get())
        d.variantId: d,
    };
    final containers = {
      for (final c
          in await (_db.select(_db.inventoryContainerLinks)..where(
                (c) =>
                    c.storeId.equals(_store) &
                    c.deletedAtUtc.isNull() &
                    c.variantId.isIn(found),
              ))
              .get())
        c.variantId: c,
    };
    final maps = {
      for (final m
          in await (_db.select(_db.inventoryVariantMaps)..where(
                (m) =>
                    m.storeId.equals(_store) &
                    m.deletedAtUtc.isNull() &
                    m.variantId.isIn(found),
              ))
              .get())
        m.variantId: m,
    };
    final supplies = <String, List<PoolUse>>{};
    for (final s
        in await (_db.select(_db.inventorySupplyLinks)
              ..where(
                (s) =>
                    s.storeId.equals(_store) &
                    s.deletedAtUtc.isNull() &
                    s.variantId.isIn(found),
              )
              ..orderBy([(s) => OrderingTerm.asc(s.createdAtUtc)]))
            .get()) {
      (supplies[s.variantId] ??= []).add(PoolUse(s.itemId, s.quantityPerUnit));
    }

    var addonRules = const <AddonRule>[];
    var targets = const <String, SellableInfo>{};
    if (withAddons) {
      addonRules = [
        for (final a
            in await (_db.select(_db.addonLinks)..where(
                  (a) =>
                      a.storeId.equals(_store) &
                      a.deletedAtUtc.isNull() &
                      a.parentProductId.isIn(productIds),
                ))
                .get())
          AddonRule(
            id: a.id,
            parentProductId: a.parentProductId,
            parentVariantId: a.parentVariantId,
            addonVariantId: a.addonVariantId,
            required: a.required,
            chargePer: ChargePer.fromCode(a.chargePer),
            defaultQuantity: a.defaultQuantity,
            minQuantity: a.minQuantity,
            maxQuantity: a.maxQuantity,
            sortOrder: a.sortOrder,
            active: a.active,
            version: a.version,
          ),
      ];
      final targetIds = {for (final r in addonRules) r.addonVariantId};
      // One level only: add-ons are never expanded recursively.
      targets = await _sellables(targetIds, withAddons: false);
    }

    final out = <String, SellableInfo>{};
    for (final r in rows) {
      final id = r.read<String>('id');
      final productId = r.read<String>('product_id');
      final sp = pricing[id];
      final dep = deposits[id];
      final con = containers[id];
      final map = maps[id];
      out[id] = SellableInfo(
        variantId: id,
        productId: productId,
        productName: r.read<String>('name'),
        variantLabel: r.read<String>('label'),
        sku: r.read<String>('sku'),
        barcode: r.readNullable<String>('barcode'),
        kind: SellableKind.fromCode(r.read<String>('kind')),
        stockPolicy: StockPolicy.fromCode(r.read<String>('stock_policy')),
        chargeClass: ChargeClass.fromCode(
          r.readNullable<String>('charge_class'),
        ),
        priceCentavos: r.read<int>('selling_price_centavos'),
        pricing: sp == null
            ? null
            : ServicePricingConfig(
                mode: ServicePricingMode.fromCode(sp.mode),
                unitId: sp.unitId,
                manualMinCentavos: sp.manualMinCentavos,
                manualMaxCentavos: sp.manualMaxCentavos,
              ),
        pricingUnit: sp?.unitId == null ? null : units[sp!.unitId],
        pool: map == null ? null : PoolUse(map.itemId, map.quantityPerUnit),
        supplies: supplies[id] ?? const [],
        deposit: dep == null
            ? null
            : DepositRule(
                id: dep.id,
                variantId: dep.variantId,
                containerLabel: dep.containerLabel,
                depositCentavos: dep.depositCentavos,
                containersPerUnit: dep.containersPerUnit,
                active: dep.active,
                version: dep.version,
              ),
        container: con == null
            ? null
            : PoolUse(con.containerItemId, con.containersPerUnit),
        addons: [
          for (final rule in AddonResolver.effective(
            addonRules,
            productId: productId,
            variantId: id,
          ))
            AddonOption(rule: rule, target: targets[rule.addonVariantId]),
        ],
      );
    }
    return out;
  }
}
