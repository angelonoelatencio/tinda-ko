import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/text/search_text.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_ledger.dart';

/// Inventory for the UI: queries, plus [post] to run ledger commands under
/// the write lock in one transaction.
class InventoryRepository {
  InventoryRepository(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    WriteLock? lock,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _lock = lock ?? WriteLock(),
       ledger = InventoryLedger(
         _db,
         _identity,
         outbox: outbox,
         uuid: uuid,
         clock: clock,
       );

  final AppDatabase _db;
  final LocalIdentity _identity;
  final WriteLock _lock;

  /// Lock-free, transaction-aware commands (see [InventoryLedger]).
  final InventoryLedger ledger;

  String get _store => _identity.storeId;

  /// Runs [action] under the write lock in one transaction: everything it
  /// writes commits together or not at all.
  Future<T> post<T>(Future<T> Function(InventoryLedger l) action) =>
      _lock.run(() => _db.transaction(() => action(ledger)));

  // --------------------------------------------------------------------
  // Pools
  // --------------------------------------------------------------------

  static const _itemColumns =
      'SELECT i.id, i.item_kind, i.product_id, i.label, i.dimension, '
      'i.reorder_threshold, i.active, i.initialized_at_utc, i.version, '
      'b.quantity, b.unknown_cost_quantity, b.value_centavos, b.version AS bver, '
      'p.name AS pname, c.name AS cname '
      'FROM inventory_items i JOIN inventory_balances b ON b.item_id = i.id '
      'LEFT JOIN products p ON p.id = i.product_id '
      'LEFT JOIN categories c ON c.id = p.category_id ';

  Set<ResultSetImplementation> get _itemTables => {
    _db.inventoryItems,
    _db.inventoryBalances,
    _db.products,
    _db.categories,
    _db.inventoryVariantMaps,
    _db.productVariants,
  };

  Selectable<QueryRow> _itemsQuery(InventoryFilter f) {
    final q = SearchText.normalize(f.query);
    final like =
        '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    return _db.customSelect(
      '$_itemColumns'
      'WHERE i.store_id = ?1 AND i.deleted_at_utc IS NULL '
      'AND (?2 = 1 OR i.active = 1) '
      "AND (?3 = '' OR COALESCE(p.search_text, '') LIKE ?4 ESCAPE '\\' "
      "OR LOWER(COALESCE(i.label, '')) LIKE ?4 ESCAPE '\\' "
      'OR EXISTS (SELECT 1 FROM inventory_variant_maps m JOIN product_variants v '
      'ON v.id = m.variant_id WHERE m.item_id = i.id AND m.deleted_at_utc IS NULL '
      'AND v.barcode = ?5)) '
      'AND (?6 IS NULL OR p.category_id = ?6) '
      'ORDER BY COALESCE(p.name, i.label) COLLATE NOCASE, i.label COLLATE NOCASE',
      variables: [
        Variable.withString(_store),
        Variable.withBool(f.includeInactive),
        Variable.withString(q),
        Variable.withString(like),
        Variable.withString(f.query.trim()),
        Variable<String>(f.categoryId),
      ],
      readsFrom: _itemTables,
    );
  }

  Future<Map<String, List<PoolVariant>>> _variantsByItem() async {
    final rows = await _db
        .customSelect(
          'SELECT m.id, m.item_id, m.variant_id, m.quantity_per_unit, v.label, '
          'v.selling_price_centavos, v.barcode FROM inventory_variant_maps m '
          'JOIN product_variants v ON v.id = m.variant_id '
          'WHERE m.store_id = ? AND m.deleted_at_utc IS NULL '
          'AND v.deleted_at_utc IS NULL ORDER BY m.quantity_per_unit, v.label',
          variables: [Variable.withString(_store)],
          readsFrom: {_db.inventoryVariantMaps, _db.productVariants},
        )
        .get();
    final out = <String, List<PoolVariant>>{};
    for (final r in rows) {
      (out[r.read<String>('item_id')] ??= []).add(
        PoolVariant(
          mapId: r.read<String>('id'),
          variantId: r.read<String>('variant_id'),
          label: r.read<String>('label'),
          perUnit: r.read<int>('quantity_per_unit'),
          priceCentavos: r.read<int>('selling_price_centavos'),
          barcode: r.readNullable<String>('barcode'),
        ),
      );
    }
    return out;
  }

  static InventoryItem _toItem(
    QueryRow r,
    Map<String, List<PoolVariant>> variants,
  ) {
    final id = r.read<String>('id');
    return InventoryItem(
      id: id,
      kind: InventoryItemKind.fromCode(r.read<String>('item_kind')),
      productId: r.readNullable<String>('product_id'),
      productName: r.readNullable<String>('pname'),
      categoryName: r.readNullable<String>('cname'),
      label: r.readNullable<String>('label'),
      dimension: StockDimension.fromCode(r.read<String>('dimension')),
      threshold: r.read<int>('reorder_threshold'),
      active: r.read<bool>('active'),
      initialized: r.readNullable<int>('initialized_at_utc') != null,
      version: r.read<int>('version'),
      balance: StockState(
        quantity: r.read<int>('quantity'),
        unknown: r.read<int>('unknown_cost_quantity'),
        value: r.read<int>('value_centavos'),
      ),
      balanceVersion: r.read<int>('bver'),
      variants: variants[id] ?? const [],
    );
  }

  List<InventoryItem> _apply(List<InventoryItem> items, InventoryFilter f) => [
    for (final i in items)
      if ((f.kinds == null || f.kinds!.contains(i.kind)) &&
          (f.status == null || i.status == f.status))
        i,
  ];

  Stream<List<InventoryItem>> watchItems([
    InventoryFilter f = const InventoryFilter(),
  ]) => _itemsQuery(f).watch().asyncMap((rows) async {
    final v = await _variantsByItem();
    return _apply([for (final r in rows) _toItem(r, v)], f);
  });

  Future<List<InventoryItem>> items([
    InventoryFilter f = const InventoryFilter(),
  ]) async {
    final rows = await _itemsQuery(f).get();
    final v = await _variantsByItem();
    return _apply([for (final r in rows) _toItem(r, v)], f);
  }

  Future<InventoryItem?> getItem(String itemId) async {
    final rows = await _db
        .customSelect(
          '$_itemColumns WHERE i.id = ? AND i.store_id = ?',
          variables: [Variable.withString(itemId), Variable.withString(_store)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _toItem(rows.single, await _variantsByItem());
  }

  Stream<InventoryItem?> watchItem(String itemId) => _db
      .customSelect(
        '$_itemColumns WHERE i.id = ? AND i.store_id = ?',
        variables: [Variable.withString(itemId), Variable.withString(_store)],
        readsFrom: _itemTables,
      )
      .watch()
      .asyncMap(
        (rows) async =>
            rows.isEmpty ? null : _toItem(rows.single, await _variantsByItem()),
      );

  /// The pool a product size draws from, or null when it has none yet.
  Future<InventoryItem?> itemForVariant(String variantId) async {
    final row = await _db
        .customSelect(
          'SELECT item_id FROM inventory_variant_maps WHERE variant_id = ? '
          'AND store_id = ? AND deleted_at_utc IS NULL',
          variables: [
            Variable.withString(variantId),
            Variable.withString(_store),
          ],
        )
        .getSingleOrNull();
    return row == null ? null : getItem(row.read<String>('item_id'));
  }

  /// Pools of [productId] (to choose an existing pool for a new size).
  Future<List<InventoryItem>> itemsForProduct(String productId) async {
    final rows = await _db
        .customSelect(
          '$_itemColumns WHERE i.product_id = ? AND i.store_id = ? '
          'AND i.deleted_at_utc IS NULL ORDER BY i.created_at_utc',
          variables: [
            Variable.withString(productId),
            Variable.withString(_store),
          ],
        )
        .get();
    final v = await _variantsByItem();
    return [for (final r in rows) _toItem(r, v)];
  }

  /// Tracked merchandise (by name, alias or barcode) and its sizes.
  Future<List<PoolCandidate>> poolCandidates(
    String query, {
    String? productId,
    int limit = 50,
  }) async {
    final q = SearchText.normalize(query);
    final like =
        '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    final rows = await _db
        .customSelect(
          'SELECT p.id AS pid, p.name, p.base_unit, p.stock_policy, v.id AS vid, '
          'v.label, v.base_quantity, EXISTS (SELECT 1 FROM inventory_variant_maps m '
          'WHERE m.variant_id = v.id AND m.deleted_at_utc IS NULL) AS mapped '
          'FROM products p JOIN product_variants v ON v.product_id = p.id '
          'AND v.deleted_at_utc IS NULL WHERE p.store_id = ?1 '
          "AND p.deleted_at_utc IS NULL AND p.kind = 'merchandise' "
          "AND p.stock_policy IN ('tracked', 'bulk_shared', 'prepared') "
          "AND (?2 = '' OR p.search_text LIKE ?3 ESCAPE '\\' OR v.barcode = ?4) "
          'AND (?5 IS NULL OR p.id = ?5) '
          'ORDER BY p.name COLLATE NOCASE, v.base_quantity, v.label',
          variables: [
            Variable.withString(_store),
            Variable.withString(q),
            Variable.withString(like),
            Variable.withString(query.trim()),
            Variable<String>(productId),
          ],
        )
        .get();
    final byProduct = <String, PoolCandidate>{};
    for (final r in rows) {
      final pid = r.read<String>('pid');
      final c = byProduct[pid] ??= PoolCandidate(
        productId: pid,
        name: r.read<String>('name'),
        baseUnit: r.read<String>('base_unit'),
        stockPolicy: r.read<String>('stock_policy'),
        sizes: [],
      );
      c.sizes.add(
        CandidateSize(
          variantId: r.read<String>('vid'),
          label: r.read<String>('label'),
          baseQuantity: r.read<int>('base_quantity'),
          mapped: r.read<bool>('mapped'),
        ),
      );
    }
    return byProduct.values.take(limit).toList();
  }

  // --------------------------------------------------------------------
  // Stock setup queue (Day 4.1)
  // --------------------------------------------------------------------

  static const _setupSql = '''
SELECT p.id AS pid, p.name, v.id AS vid, v.label, m.item_id,
  i.active, i.initialized_at_utc, b.quantity
FROM products p
JOIN product_variants v ON v.product_id = p.id AND v.deleted_at_utc IS NULL
LEFT JOIN inventory_variant_maps m ON m.variant_id = v.id
  AND m.deleted_at_utc IS NULL
LEFT JOIN inventory_items i ON i.id = m.item_id AND i.deleted_at_utc IS NULL
LEFT JOIN inventory_balances b ON b.item_id = i.id
WHERE p.store_id = ?1 AND p.deleted_at_utc IS NULL
  AND p.kind = 'merchandise'
  AND p.stock_policy IN ('tracked', 'bulk_shared', 'prepared')
  AND (?2 = '' OR p.search_text LIKE ?3 ESCAPE '\\' OR v.barcode = ?4)
  AND (i.id IS NULL OR i.active = 0 OR i.initialized_at_utc IS NULL
    OR (?5 = 1 AND b.quantity = 0))
ORDER BY p.name COLLATE NOCASE, v.base_quantity, v.label
''';

  /// Tracked products that cannot be sold yet, and why: no pool, not
  /// counted, switched off, or (with [includeEmpty]) counted at zero.
  /// Read-only; setting up reuses the normal pool and opening commands.
  Future<List<StockSetupEntry>> setupQueue({
    String query = '',
    bool includeEmpty = true,
  }) async {
    final q = SearchText.normalize(query);
    final like =
        '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    final rows = await _db
        .customSelect(
          _setupSql,
          variables: [
            Variable.withString(_store),
            Variable.withString(q),
            Variable.withString(like),
            Variable.withString(query.trim()),
            Variable.withBool(includeEmpty),
          ],
        )
        .get();
    final entries = <String, StockSetupEntry>{};
    for (final r in rows) {
      final item = r.read<String?>('item_id');
      final reason = item == null
          ? StockSetupReason.noPool
          : !r.read<bool>('active')
          ? StockSetupReason.inactive
          : r.read<int?>('initialized_at_utc') == null
          ? StockSetupReason.notCounted
          : StockSetupReason.zeroStock;
      final pid = r.read<String>('pid');
      final key = item ?? 'product:$pid';
      final e = entries[key] ??= StockSetupEntry(
        reason: reason,
        productId: pid,
        name: r.read<String>('name'),
        sizes: [],
        variantIds: [],
        itemId: item,
      );
      e.sizes.add(r.read<String>('label'));
      e.variantIds.add(r.read<String>('vid'));
    }
    return entries.values.toList();
  }

  /// The setup row for one size, or null when it can be sold.
  Future<StockSetupEntry?> setupFor(String variantId) async {
    for (final e in await setupQueue()) {
      if (e.variantIds.contains(variantId)) return e;
    }
    return null;
  }

  // --------------------------------------------------------------------
  // History
  // --------------------------------------------------------------------

  /// Newest first; pass the last row's sequence as [beforeSequence] for the
  /// next page.
  Future<List<InventoryMovement>> movements({
    String? itemId,
    InventoryDocType? type,
    int? fromUtc,
    int? toUtc,
    int? beforeSequence,
    int limit = 50,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT m.*, d.doc_type, d.reason, d.reference, d.notes, '
          'd.reverses_document_id, r.id AS reversed_by, i.dimension, i.label, '
          'p.name AS pname FROM inventory_movements m '
          'JOIN inventory_documents d ON d.id = m.document_id '
          'JOIN inventory_items i ON i.id = m.item_id '
          'LEFT JOIN products p ON p.id = i.product_id '
          'LEFT JOIN inventory_documents r ON r.reverses_document_id = d.id '
          'WHERE m.store_id = ?1 AND (?2 IS NULL OR m.item_id = ?2) '
          'AND (?3 IS NULL OR d.doc_type = ?3) '
          'AND (?4 IS NULL OR m.posted_at_utc >= ?4) '
          'AND (?5 IS NULL OR m.posted_at_utc < ?5) '
          'AND (?6 IS NULL OR m.sequence < ?6) '
          'ORDER BY m.sequence DESC LIMIT ?7',
          variables: [
            Variable.withString(_store),
            Variable<String>(itemId),
            Variable<String>(type?.code),
            Variable<int>(fromUtc),
            Variable<int>(toUtc),
            Variable<int>(beforeSequence),
            Variable.withInt(limit.clamp(1, 200)),
          ],
          readsFrom: {_db.inventoryMovements, _db.inventoryDocuments},
        )
        .get();
    return [
      for (final r in rows)
        InventoryMovement(
          id: r.read<String>('id'),
          documentId: r.read<String>('document_id'),
          docType: InventoryDocType.fromCode(r.read<String>('doc_type')),
          reason: switch (r.readNullable<String>('reason')) {
            final c? => AdjustmentReason.fromCode(c),
            null => null,
          },
          reference: r.readNullable<String>('reference'),
          notes: r.readNullable<String>('notes'),
          itemId: r.read<String>('item_id'),
          itemName: [
            r.readNullable<String>('pname'),
            r.readNullable<String>('label'),
          ].whereType<String>().join(' · '),
          dimension: StockDimension.fromCode(r.read<String>('dimension')),
          delta: StockDelta(
            quantity: r.read<int>('quantity_delta'),
            unknown: r.read<int>('unknown_cost_delta'),
            value: r.read<int>('value_delta'),
          ),
          after: StockState(
            quantity: r.read<int>('quantity_after'),
            unknown: r.read<int>('unknown_after'),
            value: r.read<int>('value_after'),
          ),
          sequence: r.read<int>('sequence'),
          postedAtUtc: r.read<int>('posted_at_utc'),
          reversesDocumentId: r.readNullable<String>('reverses_document_id'),
          reversedByDocumentId: r.readNullable<String>('reversed_by'),
        ),
    ];
  }

  // --------------------------------------------------------------------
  // Checks and reports
  // --------------------------------------------------------------------

  /// Pools whose cached balance differs from the sum of their movements or
  /// from the last movement's after-values. Empty when consistent.
  Future<List<String>> reconcile() async {
    final rows = await _db
        .customSelect(
          'SELECT b.item_id FROM inventory_balances b LEFT JOIN ('
          'SELECT item_id, SUM(quantity_delta) q, SUM(unknown_cost_delta) u, '
          'SUM(value_delta) v, MAX(sequence) s FROM inventory_movements '
          'WHERE store_id = ?1 GROUP BY item_id) t ON t.item_id = b.item_id '
          'LEFT JOIN inventory_movements last ON last.item_id = b.item_id '
          'AND last.sequence = t.s '
          'WHERE b.store_id = ?1 AND (b.quantity <> COALESCE(t.q, 0) '
          'OR b.unknown_cost_quantity <> COALESCE(t.u, 0) '
          'OR b.value_centavos <> COALESCE(t.v, 0) '
          'OR b.last_sequence <> COALESCE(t.s, 0) '
          'OR (last.id IS NOT NULL AND (last.quantity_after <> b.quantity '
          'OR last.unknown_after <> b.unknown_cost_quantity '
          'OR last.value_after <> b.value_centavos)))',
          variables: [Variable.withString(_store)],
        )
        .get();
    return [for (final r in rows) r.read<String>('item_id')];
  }

  /// Carrying value per kind of pool, each pool counted once. Unknown-cost
  /// and uninitialized pools make a group (and the total) incomplete.
  Future<InventoryValuation> valuation() async {
    final groups = <InventoryItemKind, ValuationGroup>{
      for (final k in InventoryItemKind.values) k: const ValuationGroup(),
    };
    for (final i in await items(const InventoryFilter(includeInactive: true))) {
      if (!i.active && i.balance.quantity == 0) continue;
      groups[i.kind] = groups[i.kind]!.add(i);
    }
    return InventoryValuation(groups);
  }

  Stream<InventoryCounts> watchCounts() => watchItems().map((items) {
    var (inStock, low, out, uninit) = (0, 0, 0, 0);
    for (final i in items) {
      switch (i.status) {
        case StockStatus.inStock:
          inStock++;
        case StockStatus.low:
          low++;
        case StockStatus.out:
          out++;
        case StockStatus.uninitialized:
          uninit++;
      }
    }
    return InventoryCounts(
      inStock: inStock,
      low: low,
      out: out,
      uninitialized: uninit,
    );
  });

  // --------------------------------------------------------------------
  // Links and previews
  // --------------------------------------------------------------------

  Future<List<ContainerLink>> containerLinks() async => [
    for (final r in await (_db.select(
      _db.inventoryContainerLinks,
    )..where((l) => l.storeId.equals(_store) & l.deletedAtUtc.isNull())).get())
      ContainerLink(
        id: r.id,
        variantId: r.variantId,
        containerItemId: r.containerItemId,
        perUnit: r.containersPerUnit,
        version: r.version,
      ),
  ];

  Future<List<SupplyLink>> supplyLinks({String? variantId}) async => [
    for (final r
        in await (_db.select(_db.inventorySupplyLinks)..where(
              (l) =>
                  l.storeId.equals(_store) &
                  l.deletedAtUtc.isNull() &
                  (variantId == null
                      ? const Constant(true)
                      : l.variantId.equals(variantId)),
            ))
            .get())
      SupplyLink(
        id: r.id,
        variantId: r.variantId,
        itemId: r.itemId,
        perUnit: r.quantityPerUnit,
        version: r.version,
      ),
  ];

  /// "Product · size" for [variantId] (deleted ones too, for history).
  Future<String?> variantName(String variantId) async {
    final r = await _db
        .customSelect(
          "SELECT p.name || ' · ' || v.label AS n FROM product_variants v "
          'JOIN products p ON p.id = v.product_id WHERE v.id = ? AND v.store_id = ?',
          variables: [
            Variable.withString(variantId),
            Variable.withString(_store),
          ],
        )
        .getSingleOrNull();
    return r?.read<String>('n');
  }

  /// What selling [lines] would take, per pool: the sizes' own stock plus
  /// linked supplies. Read-only (never posts); the Day 4 checkout contract.
  Future<List<ConsumptionNeed>> previewConsumption(
    List<({String variantId, int quantity})> lines,
  ) async {
    final need = <String, (int, bool)>{};
    for (final l in lines) {
      if (l.quantity <= 0) {
        throw const InventoryException(InventoryError.invalidQuantity);
      }
      final map =
          await (_db.select(_db.inventoryVariantMaps)..where(
                (m) =>
                    m.variantId.equals(l.variantId) & m.deletedAtUtc.isNull(),
              ))
              .getSingleOrNull();
      if (map != null) {
        final (q, s) = need[map.itemId] ?? (0, false);
        need[map.itemId] = (
          q + toBaseUnits(l.quantity, map.quantityPerUnit),
          s,
        );
      }
      for (final s in await supplyLinks(variantId: l.variantId)) {
        final (q, _) = need[s.itemId] ?? (0, true);
        need[s.itemId] = (q + toBaseUnits(l.quantity, s.perUnit), true);
      }
    }
    return [
      for (final MapEntry(key: id, value: (q, supply)) in need.entries)
        if (await getItem(id) case final item?)
          ConsumptionNeed(
            itemId: id,
            itemName: item.displayName,
            required: q,
            onHand: item.balance.quantity,
            initialized: item.initialized,
            fromSupplyLink: supply,
          ),
    ];
  }
}
