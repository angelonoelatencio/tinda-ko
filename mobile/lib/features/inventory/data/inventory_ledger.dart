import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import 'consumption_guard.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';

/// Every inventory write: configuration and posted documents.
///
/// **Transaction-aware, lock-free.** Each method must run inside a Drift
/// transaction while the caller holds the app's [WriteLock] —
/// [InventoryRepository.post] does both. Day 4 checkout will call these
/// methods inside its own sale transaction, so stock and the sale commit or
/// roll back together (no nested lock, no second commit).
///
/// Posting: validate → re-read balances → compute deltas with
/// `stock_math` → insert the document and its movements → update cached
/// balances under their version → outbox (document before movements).
/// Any failure throws, and the surrounding transaction rolls everything
/// back. A retry with the same operation ID and the same content returns
/// the first result; different content is refused.
class InventoryLedger {
  InventoryLedger(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _sync = SyncRecorder(_db, _identity, outbox: outbox),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalIdentity _identity;
  final SyncRecorder _sync;
  final Uuid _uuid;
  final DateTime Function() _clock;

  /// Lines one document may carry.
  static const maxLines = 200;

  /// Stock policies that keep a stock count.
  static const trackedPolicies = {'tracked', 'bulk_shared', 'prepared'};

  String get _store => _identity.storeId;
  ConsumptionGuard get _guard => ConsumptionGuard(_db, _store);
  int _now() => _clock().toUtc().millisecondsSinceEpoch;

  // --------------------------------------------------------------------
  // Configuration
  // --------------------------------------------------------------------

  /// Creates a stock pool for [productId] serving [sizes] (variant, base
  /// units per sale unit). Several sizes = one shared pool (e.g. oil sold
  /// as 250 mL and 500 mL from one 5 L stock); call once per size for
  /// separate packaged stock. [kind] `finished` is repacked stock; its
  /// [dimension] may differ from the product's (e.g. bags of ice counted
  /// in pieces). The pool starts **uninitialized**.
  Future<String> createProductPool({
    required String productId,
    required List<({String variantId, int perUnit})> sizes,
    InventoryItemKind kind = InventoryItemKind.product,
    StockDimension? dimension,
    String? label,
    int threshold = 0,
  }) async {
    if (!kind.hasProduct) {
      throw const InventoryException(InventoryError.notTracked);
    }
    final product = await _activeProduct(productId);
    _checkTracked(product);
    final productDim = StockDimension.fromBaseUnit(product.baseUnit);
    if (kind == InventoryItemKind.product &&
        dimension != null &&
        dimension != productDim) {
      throw const InventoryException(InventoryError.dimensionMismatch);
    }
    _checkThreshold(threshold);
    final cleanLabel = _optionalLabel(label);
    final now = _now();
    final id = _uuid.v4();
    await _db
        .into(_db.inventoryItems)
        .insert(
          InventoryItemsCompanion.insert(
            id: id,
            storeId: _store,
            itemKind: kind.code,
            productId: Value(productId),
            label: Value(cleanLabel),
            dimension: (dimension ?? productDim).code,
            reorderThreshold: Value(threshold),
            createdAtUtc: now,
            updatedAtUtc: now,
            version: 1,
          ),
        );
    await _insertBalance(id, now);
    await _recordRow(
      SyncEntityType.inventoryItem,
      id,
      SyncOperationType.create,
    );
    final seen = <String>{};
    for (final s in sizes) {
      if (!seen.add(s.variantId)) {
        throw const InventoryException(InventoryError.alreadyMapped);
      }
      await _insertMap(id, productId, s.variantId, s.perUnit, now);
    }
    return id;
  }

  /// A supply (paper, plates) or empty-container pool without a product.
  Future<String> createSupplyItem({
    required InventoryItemKind kind,
    required String label,
    required StockDimension dimension,
    int threshold = 0,
  }) async {
    if (kind.hasProduct) {
      throw const InventoryException(InventoryError.notTracked);
    }
    final clean = _optionalLabel(label);
    if (clean == null) {
      throw const InventoryException(InventoryError.blankLabel);
    }
    _checkThreshold(threshold);
    final now = _now();
    final id = _uuid.v4();
    await _db
        .into(_db.inventoryItems)
        .insert(
          InventoryItemsCompanion.insert(
            id: id,
            storeId: _store,
            itemKind: kind.code,
            label: Value(clean),
            dimension: dimension.code,
            reorderThreshold: Value(threshold),
            createdAtUtc: now,
            updatedAtUtc: now,
            version: 1,
          ),
        );
    await _insertBalance(id, now);
    await _recordRow(
      SyncEntityType.inventoryItem,
      id,
      SyncOperationType.create,
    );
    return id;
  }

  /// Changes the threshold, label or active flag. A pool with stock cannot
  /// be deactivated.
  Future<void> updateItem(
    String itemId, {
    required int expectedVersion,
    int? threshold,
    String? label,
    bool? active,
  }) async {
    final item = await _item(itemId);
    if (item.version != expectedVersion) {
      throw const InventoryException(InventoryError.staleVersion);
    }
    if (threshold != null) _checkThreshold(threshold);
    final newLabel = label == null ? item.label : _optionalLabel(label);
    if (!InventoryItemKind.fromCode(item.itemKind).hasProduct &&
        newLabel == null) {
      throw const InventoryException(InventoryError.blankLabel);
    }
    if (active == false && item.active) {
      final b = await _balance(itemId);
      if (b.quantity > 0) {
        throw const InventoryException(InventoryError.hasStock);
      }
    }
    final unchanged =
        (threshold ?? item.reorderThreshold) == item.reorderThreshold &&
        newLabel == item.label &&
        (active ?? item.active) == item.active;
    if (unchanged) return;
    await _bumpItem(
      item,
      InventoryItemsCompanion(
        reorderThreshold: Value(threshold ?? item.reorderThreshold),
        label: Value(newLabel),
        active: Value(active ?? item.active),
      ),
    );
  }

  /// Adds [variantId] to pool [itemId]. A size already in another pool can
  /// move only while neither pool has history.
  Future<void> mapVariant({
    required String itemId,
    required String variantId,
    required int perUnit,
  }) async {
    final item = await _item(itemId);
    if (!item.active) throw const InventoryException(InventoryError.inactive);
    if (item.productId == null) {
      throw const InventoryException(InventoryError.notTracked);
    }
    _checkTracked(await _activeProduct(item.productId!));
    final existing = await _activeMap(variantId);
    if (existing != null) {
      if (existing.itemId == itemId && existing.quantityPerUnit == perUnit) {
        return;
      }
      if (await _hasMovements(existing.itemId) || await _hasMovements(itemId)) {
        throw const InventoryException(InventoryError.hasHistory);
      }
      await _retireMap(existing);
    }
    await _insertMap(itemId, item.productId!, variantId, perUnit, _now());
  }

  /// Removes a size from its pool (only while the pool has no history).
  Future<void> unmapVariant(String variantId) async {
    final existing = await _activeMap(variantId);
    if (existing == null) {
      throw const InventoryException(InventoryError.notFound);
    }
    if (await _hasMovements(existing.itemId)) {
      throw const InventoryException(InventoryError.hasHistory);
    }
    await _retireMap(existing);
  }

  /// [variantId] (e.g. Softdrink 8oz) comes in [perUnit] containers of the
  /// empty-container pool [containerItemId].
  Future<String> linkContainer({
    required String variantId,
    required String containerItemId,
    int perUnit = 1,
  }) async {
    final container = await _item(containerItemId);
    if (container.itemKind != InventoryItemKind.container.code) {
      throw const InventoryException(InventoryError.incompatibleContainer);
    }
    if (!container.active) {
      throw const InventoryException(InventoryError.inactive);
    }
    final v = await _activeVariant(variantId);
    final p = await _activeProduct(v.productId);
    if (p.kind != 'merchandise') {
      throw const InventoryException(InventoryError.notTracked);
    }
    _checkPerUnit(perUnit);
    final now = _now();
    final id = _uuid.v4();
    try {
      await _db
          .into(_db.inventoryContainerLinks)
          .insert(
            InventoryContainerLinksCompanion.insert(
              id: id,
              storeId: _store,
              containerItemId: containerItemId,
              variantId: variantId,
              containersPerUnit: perUnit,
              createdAtUtc: now,
              updatedAtUtc: now,
              version: 1,
            ),
          );
    } on Object catch (e) {
      if (_isUnique(e)) {
        throw const InventoryException(InventoryError.alreadyMapped);
      }
      rethrow;
    }
    await _recordRow(
      SyncEntityType.inventoryContainerLink,
      id,
      SyncOperationType.create,
    );
    return id;
  }

  Future<void> unlinkContainer(
    String linkId, {
    required int expectedVersion,
  }) async {
    final row =
        await (_db.select(_db.inventoryContainerLinks)..where(
              (l) =>
                  l.id.equals(linkId) &
                  l.storeId.equals(_store) &
                  l.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const InventoryException(InventoryError.notFound);
    final now = _now();
    final n =
        await (_db.update(_db.inventoryContainerLinks)..where(
              (l) => l.id.equals(linkId) & l.version.equals(expectedVersion),
            ))
            .write(
              InventoryContainerLinksCompanion(
                deletedAtUtc: Value(now),
                updatedAtUtc: Value(now),
                version: Value(expectedVersion + 1),
              ),
            );
    if (n != 1) throw const InventoryException(InventoryError.staleVersion);
    await _recordRow(
      SyncEntityType.inventoryContainerLink,
      linkId,
      SyncOperationType.delete,
    );
  }

  /// One unit of [variantId] (e.g. printing, 1 page) uses [perUnit] base
  /// units of pool [itemId] (1 sheet). Refused when the same stock would be
  /// deducted twice: the size itself draws from that pool, or one of its
  /// add-ons is a tracked size of that pool.
  Future<String> linkSupply({
    required String variantId,
    required String itemId,
    required int perUnit,
  }) async {
    final item = await _item(itemId);
    if (!item.active) throw const InventoryException(InventoryError.inactive);
    if (item.itemKind == InventoryItemKind.container.code) {
      throw const InventoryException(InventoryError.incompatibleContainer);
    }
    final v = await _activeVariant(variantId);
    _checkPerUnit(perUnit);
    if (await _guard.supplyConflicts(
      variantId: variantId,
      productId: v.productId,
      itemId: itemId,
    )) {
      throw const InventoryException(InventoryError.duplicateConsumption);
    }
    final now = _now();
    final id = _uuid.v4();
    try {
      await _db
          .into(_db.inventorySupplyLinks)
          .insert(
            InventorySupplyLinksCompanion.insert(
              id: id,
              storeId: _store,
              variantId: variantId,
              itemId: itemId,
              quantityPerUnit: perUnit,
              createdAtUtc: now,
              updatedAtUtc: now,
              version: 1,
            ),
          );
    } on Object catch (e) {
      if (_isUnique(e)) {
        throw const InventoryException(InventoryError.alreadyMapped);
      }
      rethrow;
    }
    await _recordRow(
      SyncEntityType.inventorySupplyLink,
      id,
      SyncOperationType.create,
    );
    return id;
  }

  Future<void> unlinkSupply(
    String linkId, {
    required int expectedVersion,
  }) async {
    final row =
        await (_db.select(_db.inventorySupplyLinks)..where(
              (l) =>
                  l.id.equals(linkId) &
                  l.storeId.equals(_store) &
                  l.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const InventoryException(InventoryError.notFound);
    final now = _now();
    final n =
        await (_db.update(_db.inventorySupplyLinks)..where(
              (l) => l.id.equals(linkId) & l.version.equals(expectedVersion),
            ))
            .write(
              InventorySupplyLinksCompanion(
                deletedAtUtc: Value(now),
                updatedAtUtc: Value(now),
                version: Value(expectedVersion + 1),
              ),
            );
    if (n != 1) throw const InventoryException(InventoryError.staleVersion);
    await _recordRow(
      SyncEntityType.inventorySupplyLink,
      linkId,
      SyncOperationType.delete,
    );
  }

  // --------------------------------------------------------------------
  // Posting
  // --------------------------------------------------------------------

  /// Opening balances (one per pool, before any other movement). A zero
  /// line initializes the pool without a movement. Lines post together.
  Future<PostResult> postOpening({
    required String operationId,
    required List<OpeningLine> lines,
    String? businessDate,
    String? notes,
  }) {
    _checkBatch(lines.length);
    final ids = lines.map((l) => l.itemId).toList();
    if (ids.toSet().length != ids.length) {
      throw const InventoryException(InventoryError.sameItem);
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.opening,
      payload: [for (final l in lines) l.toJson()],
      itemIds: ids.toSet(),
      requireInitialized: false,
      initialize: ids.toSet(),
      allowEmpty: true,
      businessDate: businessDate,
      notes: notes,
      build: (d) {
        for (final l in lines) {
          final pool = d.pool(l.itemId);
          if (pool.item.initializedAtUtc != null ||
              pool.balance.lastSequence > 0) {
            throw const InventoryException(InventoryError.alreadyInitialized);
          }
          if (l.quantity < 0) {
            throw const InventoryException(InventoryError.invalidQuantity);
          }
          if (l.quantity == 0) continue;
          d.add(
            l.itemId,
            receiveDelta(l.quantity, costCentavos: l.cost.centavos),
          );
        }
      },
    );
  }

  /// Stock received (one or more lines). With [startAtZero], pools that
  /// have no opening yet are first initialized at zero in their own
  /// opening document — only when the user confirms the shelf was empty.
  Future<PostResult> receive({
    required String operationId,
    required List<ReceiptLine> lines,
    String? reference,
    String? notes,
    String? businessDate,
    bool startAtZero = false,
  }) async {
    _checkBatch(lines.length);
    if (lines.isEmpty) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
    final payload = [for (final l in lines) l.toJson()];
    final replay = await _replay(
      operationId,
      InventoryDocType.receipt,
      payload,
      reference,
      notes,
    );
    if (replay != null) return replay;
    if (startAtZero) {
      for (final id in lines.map((l) => l.itemId).toSet()) {
        final item = await _item(id);
        if (item.initializedAtUtc != null) continue;
        await postOpening(
          operationId: '$operationId/opening/$id',
          lines: [
            OpeningLine(
              itemId: id,
              quantity: 0,
              cost: const EnteredCost.known(0),
            ),
          ],
        );
      }
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.receipt,
      payload: payload,
      itemIds: lines.map((l) => l.itemId).toSet(),
      reference: reference,
      notes: notes,
      businessDate: businessDate,
      build: (d) {
        for (final l in lines) {
          d.add(
            l.itemId,
            receiveDelta(l.quantity, costCentavos: l.cost.centavos),
            variantId: l.variantId,
          );
        }
      },
    );
  }

  /// Signed adjustment ([quantity] > 0 adds, < 0 removes) for [reason].
  /// Added stock needs a [cost] (known, possibly 0, or explicitly unknown);
  /// removed stock leaves at its weighted-average carrying value.
  Future<PostResult> adjust({
    required String operationId,
    required String itemId,
    required int quantity,
    required AdjustmentReason reason,
    EnteredCost? cost,
    String? notes,
  }) {
    if (quantity == 0) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
    if (reason == AdjustmentReason.count ||
        (reason.removes && quantity > 0) ||
        (reason.adds && quantity < 0)) {
      throw const InventoryException(InventoryError.invalidReason);
    }
    if (reason == AdjustmentReason.other && _clean(notes) == null) {
      throw const InventoryException(InventoryError.noteRequired);
    }
    if (quantity > 0 && cost == null) {
      throw const InventoryException(InventoryError.invalidCost);
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.adjustment,
      reason: reason,
      payload: {'item': itemId, 'q': quantity, 'c': cost?.toJson()},
      itemIds: {itemId},
      notes: notes,
      build: (d) => d.add(
        itemId,
        quantity > 0
            ? receiveDelta(quantity, costCentavos: cost!.centavos)
            : issueDelta(d.pool(itemId).state, -quantity),
      ),
    );
  }

  /// Physical count. The difference from the balance the user saw
  /// ([expectedBalanceVersion]) is posted; a stale count is refused. A
  /// surplus needs [surplusCost]. A matching count posts a document with
  /// no movement (the count is still on record).
  Future<PostResult> count({
    required String operationId,
    required String itemId,
    required int counted,
    required int expectedBalanceVersion,
    EnteredCost? surplusCost,
    String? notes,
  }) {
    if (counted < 0) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.count,
      reason: AdjustmentReason.count,
      payload: {
        'item': itemId,
        'n': counted,
        'bv': expectedBalanceVersion,
        'c': surplusCost?.toJson(),
      },
      itemIds: {itemId},
      notes: notes,
      allowEmpty: true,
      build: (d) {
        final pool = d.pool(itemId);
        if (pool.balance.version != expectedBalanceVersion) {
          throw const InventoryException(InventoryError.staleVersion);
        }
        final diff = counted - pool.state.quantity;
        if (diff > 0) {
          if (surplusCost == null) {
            throw const InventoryException(InventoryError.invalidCost);
          }
          d.add(itemId, receiveDelta(diff, costCentavos: surplusCost.centavos));
        } else if (diff < 0) {
          d.add(itemId, issueDelta(pool.state, -diff));
        }
      },
    );
  }

  /// Repacking/portioning: takes [sourceQuantity] of the source (outputs
  /// plus explicit [waste]) and any extra tracked [inputs] (e.g. empty
  /// bottles), and adds [outputs]. Values follow [planRepack].
  Future<PostResult> repack({
    required String operationId,
    required String sourceItemId,
    required int sourceQuantity,
    required List<RepackLine> outputs,
    int waste = 0,
    List<IssueLine> inputs = const [],
    String? notes,
  }) async {
    _checkBatch(outputs.length + inputs.length + 1);
    final ids = [
      sourceItemId,
      ...outputs.map((o) => o.itemId),
      ...inputs.map((i) => i.itemId),
    ];
    if (ids.toSet().length != ids.length) {
      throw const InventoryException(InventoryError.sameItem);
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.repack,
      payload: {
        'src': sourceItemId,
        'q': sourceQuantity,
        'w': waste,
        'out': [for (final o in outputs) o.toJson()],
        'in': [for (final i in inputs) i.toJson()],
      },
      itemIds: ids.toSet(),
      notes: notes,
      build: (d) {
        final src = d.pool(sourceItemId);
        final srcDim = StockDimension.fromCode(src.item.dimension);
        for (final o in outputs) {
          final out = d.pool(o.itemId);
          if (out.item.itemKind == InventoryItemKind.container.code) {
            throw const InventoryException(
              InventoryError.incompatibleContainer,
            );
          }
          final outDim = StockDimension.fromCode(out.item.dimension);
          final ok = outDim == srcDim
              ? o.sourcePerUnit == 1
              : outDim == StockDimension.count;
          if (!ok) {
            throw const InventoryException(InventoryError.dimensionMismatch);
          }
        }
        final plan = planRepack(
          source: src.state,
          sourceQuantity: sourceQuantity,
          waste: waste,
          outputs: [
            for (final o in outputs)
              RepackOutput(
                quantity: o.quantity,
                sourcePerUnit: o.sourcePerUnit,
              ),
          ],
          inputs: [
            for (final i in inputs) (d.pool(i.itemId).state, i.quantity),
          ],
        );
        d.add(sourceItemId, plan.source);
        for (final (k, i) in inputs.indexed) {
          d.add(i.itemId, plan.inputs[k]);
        }
        for (final (k, o) in outputs.indexed) {
          d.add(
            o.itemId,
            plan.outputs[k],
            variantId: o.variantId,
            sourcePerUnit: o.sourcePerUnit,
          );
        }
        d.wasteQuantity = waste;
        d.wasteValue = plan.wasteValue;
      },
    );
  }

  /// Supplier exchange: full drinks received and empty containers handed
  /// back, in one document. Every empty must be the container type of one
  /// of the received sizes. No customer deposit is involved.
  Future<PostResult> exchangeContainers({
    required String operationId,
    required List<ReceiptLine> fullReceived,
    required List<IssueLine> emptiesReturned,
    String? reference,
    String? notes,
  }) async {
    _checkBatch(fullReceived.length + emptiesReturned.length);
    if (fullReceived.isEmpty || emptiesReturned.isEmpty) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
    final compatible = <String>{};
    for (final l in fullReceived) {
      if (l.variantId == null) {
        throw const InventoryException(InventoryError.incompatibleContainer);
      }
      final link =
          await (_db.select(_db.inventoryContainerLinks)..where(
                (c) =>
                    c.storeId.equals(_store) &
                    c.variantId.equals(l.variantId!) &
                    c.deletedAtUtc.isNull(),
              ))
              .getSingleOrNull();
      if (link != null) compatible.add(link.containerItemId);
    }
    for (final e in emptiesReturned) {
      if (!compatible.contains(e.itemId)) {
        throw const InventoryException(InventoryError.incompatibleContainer);
      }
    }
    final ids = [
      ...fullReceived.map((l) => l.itemId),
      ...emptiesReturned.map((e) => e.itemId),
    ];
    return _post(
      operationId: operationId,
      type: InventoryDocType.containerExchange,
      payload: {
        'full': [for (final l in fullReceived) l.toJson()],
        'empty': [for (final e in emptiesReturned) e.toJson()],
      },
      itemIds: ids.toSet(),
      reference: reference,
      notes: notes,
      build: (d) {
        for (final l in fullReceived) {
          d.add(
            l.itemId,
            receiveDelta(l.quantity, costCentavos: l.cost.centavos),
            variantId: l.variantId,
          );
        }
        for (final e in emptiesReturned) {
          d.add(e.itemId, issueDelta(d.pool(e.itemId).state, e.quantity));
        }
      },
    );
  }

  /// Value-only correction with a required note: gives [resolveUnknown]
  /// units of unknown-cost stock a cost, and/or changes the carrying value
  /// by [valueDelta]. Quantities never change here.
  Future<PostResult> correctCost({
    required String operationId,
    required String itemId,
    required String notes,
    int resolveUnknown = 0,
    int valueDelta = 0,
  }) {
    if (_clean(notes) == null) {
      throw const InventoryException(InventoryError.noteRequired);
    }
    if (resolveUnknown < 0) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
    if (resolveUnknown == 0 && valueDelta == 0) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.costCorrection,
      payload: {'item': itemId, 'u': resolveUnknown, 'v': valueDelta},
      itemIds: {itemId},
      notes: notes,
      build: (d) {
        if (resolveUnknown > d.pool(itemId).state.unknown) {
          throw const InventoryException(InventoryError.invalidQuantity);
        }
        d.add(
          itemId,
          StockDelta(quantity: 0, unknown: -resolveUnknown, value: valueDelta),
        );
      },
    );
  }

  /// Stock of a sale or a bottle-deposit refund (Day 4), posted inside the
  /// caller's sales transaction (never on its own).
  ///
  /// [issues] leave at weighted-average cost, one movement each and in
  /// order, so every sale line gets its own cost snapshot. [receipts] are
  /// empty bottles physically received from the customer; their cost is
  /// unknown (a refundable deposit is not the bottle's cost). Movements
  /// are written in the order issues, then receipts.
  Future<PostResult> postSaleStock({
    required String operationId,
    required InventoryDocType type,
    required List<SaleStockLine> issues,
    List<SaleStockLine> receipts = const [],
    required String businessDate,
    String? reference,
  }) {
    if (!type.salesOwned) {
      throw const InventoryException(InventoryError.notReversible);
    }
    _checkBatch(issues.length + receipts.length);
    for (final l in [...issues, ...receipts]) {
      if (l.quantity <= 0) {
        throw const InventoryException(InventoryError.invalidQuantity);
      }
    }
    return _post(
      operationId: operationId,
      type: type,
      payload: {
        'out': [for (final l in issues) l.toJson()],
        'in': [for (final l in receipts) l.toJson()],
      },
      itemIds: {
        ...issues.map((l) => l.itemId),
        ...receipts.map((l) => l.itemId),
      },
      reference: reference,
      businessDate: businessDate,
      build: (d) {
        for (final l in issues) {
          d.add(
            l.itemId,
            issueDelta(d.pool(l.itemId).state, l.quantity),
            variantId: l.variantId,
          );
        }
        for (final l in receipts) {
          d.add(
            l.itemId,
            receiveDelta(l.quantity, costCentavos: null),
            variantId: l.variantId,
          );
        }
      },
    );
  }

  /// Stock of a compensating sale return (Day 4.1), posted inside the
  /// caller's sales transaction. Restocked lines add back exactly what the
  /// original movement took (quantity, known value, unknown quantity), so
  /// the pool's weighted average combines the original cost with today's
  /// balance; later movements are never overwritten. Issue lines leave at
  /// the current average. One movement per line, in order.
  Future<PostResult> postSaleReturnStock({
    required String operationId,
    required String saleDocumentId,
    required List<ReturnStockLine> lines,
    required String businessDate,
  }) {
    _checkBatch(lines.length);
    for (final l in lines) {
      if (l.quantity <= 0 ||
          l.restockValue < 0 ||
          l.restockUnknown < 0 ||
          l.restockUnknown > l.quantity) {
        throw const InventoryException(InventoryError.invalidQuantity);
      }
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.saleReturn,
      payload: {
        'sale': saleDocumentId,
        'lines': [for (final l in lines) l.toJson()],
      },
      itemIds: lines.map((l) => l.itemId).toSet(),
      businessDate: businessDate,
      build: (d) {
        for (final l in lines) {
          d.add(
            l.itemId,
            l.restock
                ? StockDelta(
                    quantity: l.quantity,
                    unknown: l.restockUnknown,
                    value: l.restockValue,
                  )
                : issueDelta(d.pool(l.itemId).state, l.quantity),
            variantId: l.variantId,
            sourcePerUnit: l.sourcePerUnit,
          );
        }
      },
    );
  }

  /// Undoes [documentId] exactly with a new reversal document. Refused for
  /// openings and reversals, twice for the same document, and when any
  /// affected pool has moved since (use an adjustment instead).
  ///
  /// Sale and deposit-refund documents are undone only by the sales
  /// ledger ([fromSales]), which reverses the money and deposit together.
  Future<PostResult> reverse({
    required String operationId,
    required String documentId,
    String? notes,
    bool fromSales = false,
  }) async {
    final payload = {'doc': documentId};
    final replay = await _replay(
      operationId,
      InventoryDocType.reversal,
      payload,
      null,
      notes,
    );
    if (replay != null) return replay;
    final doc =
        await (_db.select(
              _db.inventoryDocuments,
            )..where((d) => d.id.equals(documentId) & d.storeId.equals(_store)))
            .getSingleOrNull();
    if (doc == null) throw const InventoryException(InventoryError.notFound);
    if (doc.docType == InventoryDocType.opening.code ||
        doc.docType == InventoryDocType.reversal.code) {
      throw const InventoryException(InventoryError.notReversible);
    }
    if (!fromSales && InventoryDocType.fromCode(doc.docType).salesOwned) {
      throw const InventoryException(InventoryError.ownedBySales);
    }
    final already = await (_db.select(
      _db.inventoryDocuments,
    )..where((d) => d.reversesDocumentId.equals(documentId))).getSingleOrNull();
    if (already != null) {
      throw const InventoryException(InventoryError.alreadyReversed);
    }
    final moves =
        await (_db.select(_db.inventoryMovements)
              ..where((m) => m.documentId.equals(documentId))
              ..orderBy([(m) => OrderingTerm.desc(m.sequence)]))
            .get();
    if (moves.isEmpty) {
      throw const InventoryException(InventoryError.notReversible);
    }
    for (final itemId in moves.map((m) => m.itemId).toSet()) {
      final last = moves.where((m) => m.itemId == itemId).first.sequence;
      final later = await _db
          .customSelect(
            'SELECT 1 FROM inventory_movements WHERE item_id = ? AND sequence > ? LIMIT 1',
            variables: [Variable.withString(itemId), Variable.withInt(last)],
          )
          .getSingleOrNull();
      if (later != null) {
        throw const InventoryException(InventoryError.reversalUnsafe);
      }
    }
    return _post(
      operationId: operationId,
      type: InventoryDocType.reversal,
      payload: payload,
      itemIds: moves.map((m) => m.itemId).toSet(),
      notes: notes,
      reversesDocumentId: documentId,
      reason: doc.reason == null
          ? null
          : AdjustmentReason.fromCode(doc.reason!),
      build: (d) {
        for (final m in moves) {
          d.add(
            m.itemId,
            -StockDelta(
              quantity: m.quantityDelta,
              unknown: m.unknownCostDelta,
              value: m.valueDelta,
            ),
            variantId: m.variantId,
            sourcePerUnit: m.sourcePerUnit,
          );
        }
      },
    );
  }

  // --------------------------------------------------------------------
  // Core
  // --------------------------------------------------------------------

  static String _hash(
    InventoryDocType type,
    Object? payload,
    String? reference,
    String? notes,
  ) => sha256
      .convert(
        utf8.encode(
          jsonEncode({
            't': type.code,
            'p': payload,
            'r': reference,
            'n': notes,
          }),
        ),
      )
      .toString();

  Future<PostResult?> _replay(
    String operationId,
    InventoryDocType type,
    Object? payload,
    String? reference,
    String? notes,
  ) async {
    if (operationId.trim().isEmpty) {
      throw const InventoryException(InventoryError.operationConflict);
    }
    final existing =
        await (_db.select(_db.inventoryDocuments)..where(
              (d) =>
                  d.storeId.equals(_store) & d.operationId.equals(operationId),
            ))
            .getSingleOrNull();
    if (existing == null) return null;
    if (existing.payloadHash !=
        _hash(type, payload, _clean(reference), _clean(notes))) {
      throw const InventoryException(InventoryError.operationConflict);
    }
    return PostResult(existing.id, replayed: true);
  }

  Future<PostResult> _post({
    required String operationId,
    required InventoryDocType type,
    required Object? payload,
    required Set<String> itemIds,
    required void Function(_Draft d) build,
    AdjustmentReason? reason,
    String? reference,
    String? notes,
    String? businessDate,
    String? reversesDocumentId,
    bool requireInitialized = true,
    bool allowEmpty = false,
    Set<String> initialize = const {},
  }) async {
    final ref = _clean(reference);
    final note = _clean(notes);
    if ((ref?.length ?? 0) > 80 || (note?.length ?? 0) > 500) {
      throw const InventoryException(InventoryError.textTooLong);
    }
    if (businessDate != null && !_isDate(businessDate)) {
      throw const InventoryException(InventoryError.invalidDate);
    }
    final replay = await _replay(operationId, type, payload, ref, note);
    if (replay != null) return replay;

    final pools = <String, _Pool>{};
    for (final id in itemIds) {
      final item = await _item(id);
      if (!item.active) throw const InventoryException(InventoryError.inactive);
      if (requireInitialized && item.initializedAtUtc == null) {
        throw const InventoryException(InventoryError.notInitialized);
      }
      pools[id] = _Pool(item, await _balance(id));
    }
    final draft = _Draft(pools);
    try {
      build(draft);
    } on StockException catch (e) {
      throw InventoryException.fromStock(e);
    }
    if (draft.lines.isEmpty && !allowEmpty) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }

    final now = _now();
    final docId = _uuid.v4();
    final docSeq = await _next('inventory_documents');
    await _db
        .into(_db.inventoryDocuments)
        .insert(
          InventoryDocumentsCompanion.insert(
            id: docId,
            storeId: _store,
            deviceId: _identity.deviceId,
            operationId: operationId,
            payloadHash: _hash(type, payload, ref, note),
            docType: type.code,
            reason: Value(reason?.code),
            reference: Value(ref),
            notes: Value(note),
            businessDate: Value(businessDate),
            reversesDocumentId: Value(reversesDocumentId),
            wasteQuantity: Value(draft.wasteQuantity),
            wasteValueCentavos: Value(draft.wasteValue),
            sequence: docSeq,
            postedAtUtc: now,
          ),
        );
    await _recordRow(
      SyncEntityType.inventoryDocument,
      docId,
      SyncOperationType.create,
    );

    var seq = await _next('inventory_movements');
    final moveIds = <String>[];
    for (final (i, l) in draft.lines.indexed) {
      final id = _uuid.v4();
      moveIds.add(id);
      await _db
          .into(_db.inventoryMovements)
          .insert(
            InventoryMovementsCompanion.insert(
              id: id,
              storeId: _store,
              documentId: docId,
              itemId: l.itemId,
              lineNo: i + 1,
              quantityDelta: l.delta.quantity,
              unknownCostDelta: l.delta.unknown,
              valueDelta: l.delta.value,
              variantId: Value(l.variantId),
              sourcePerUnit: Value(l.sourcePerUnit),
              quantityAfter: l.after.quantity,
              unknownAfter: l.after.unknown,
              valueAfter: l.after.value,
              sequence: seq,
              postedAtUtc: now,
            ),
          );
      pools[l.itemId]!.lastSequence = seq;
      seq++;
    }
    for (final id in moveIds) {
      await _recordRow(
        SyncEntityType.inventoryMovement,
        id,
        SyncOperationType.create,
      );
    }
    for (final p in pools.values.where((p) => p.touched)) {
      final n =
          await (_db.update(_db.inventoryBalances)..where(
                (b) =>
                    b.itemId.equals(p.item.id) &
                    b.version.equals(p.balance.version),
              ))
              .write(
                InventoryBalancesCompanion(
                  quantity: Value(p.state.quantity),
                  unknownCostQuantity: Value(p.state.unknown),
                  valueCentavos: Value(p.state.value),
                  lastSequence: Value(p.lastSequence),
                  updatedAtUtc: Value(now),
                  version: Value(p.balance.version + 1),
                ),
              );
      if (n != 1) throw const InventoryException(InventoryError.staleVersion);
    }
    for (final id in initialize) {
      final p = pools[id]!;
      await _bumpItem(
        p.item,
        InventoryItemsCompanion(initializedAtUtc: Value(now)),
        now: now,
      );
    }
    return PostResult(docId);
  }

  // --------------------------------------------------------------------
  // Helpers
  // --------------------------------------------------------------------

  Future<int> _next(String table) async =>
      (await _db
              .customSelect(
                'SELECT COALESCE(MAX(sequence), 0) + 1 AS n FROM $table WHERE store_id = ?',
                variables: [Variable.withString(_store)],
              )
              .getSingle())
          .read<int>('n');

  Future<InventoryItemRow> _item(String id) async {
    final row =
        await (_db.select(_db.inventoryItems)..where(
              (i) =>
                  i.id.equals(id) &
                  i.storeId.equals(_store) &
                  i.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const InventoryException(InventoryError.notFound);
    return row;
  }

  Future<InventoryBalanceRow> _balance(String itemId) => (_db.select(
    _db.inventoryBalances,
  )..where((b) => b.itemId.equals(itemId))).getSingle();

  Future<bool> _hasMovements(String itemId) async =>
      (await _balance(itemId)).lastSequence > 0;

  Future<Product> _activeProduct(String id) async {
    final row =
        await (_db.select(_db.products)..where(
              (p) =>
                  p.id.equals(id) &
                  p.storeId.equals(_store) &
                  p.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const InventoryException(InventoryError.notFound);
    return row;
  }

  Future<ProductVariant> _activeVariant(String id) async {
    final row =
        await (_db.select(_db.productVariants)..where(
              (v) =>
                  v.id.equals(id) &
                  v.storeId.equals(_store) &
                  v.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const InventoryException(InventoryError.notFound);
    return row;
  }

  Future<InventoryVariantMapRow?> _activeMap(String variantId) =>
      (_db.select(_db.inventoryVariantMaps)..where(
            (m) => m.variantId.equals(variantId) & m.deletedAtUtc.isNull(),
          ))
          .getSingleOrNull();

  static void _checkTracked(Product p) {
    if (p.kind != 'merchandise' || !trackedPolicies.contains(p.stockPolicy)) {
      throw const InventoryException(InventoryError.notTracked);
    }
  }

  static void _checkThreshold(int t) {
    if (t < 0 || t > maxInventoryAmount) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
  }

  static void _checkPerUnit(int perUnit) {
    if (perUnit <= 0 || perUnit > 1000000000) {
      throw const InventoryException(InventoryError.invalidQuantity);
    }
  }

  static void _checkBatch(int n) {
    if (n > maxLines) {
      throw const InventoryException(InventoryError.batchTooLarge);
    }
  }

  static String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  static String? _optionalLabel(String? s) {
    final t = _clean(s);
    if (t != null && t.length > 60) {
      throw const InventoryException(InventoryError.textTooLong);
    }
    return t;
  }

  static bool _isDate(String s) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return false;
    final d = DateTime.tryParse(s);
    return d != null && d.toIso8601String().startsWith(s);
  }

  static bool _isUnique(Object e) =>
      e.toString().contains('UNIQUE constraint failed');

  Future<void> _insertBalance(String itemId, int now) => _db
      .into(_db.inventoryBalances)
      .insert(
        InventoryBalancesCompanion.insert(
          itemId: itemId,
          storeId: _store,
          quantity: 0,
          unknownCostQuantity: 0,
          valueCentavos: 0,
          updatedAtUtc: now,
          version: 1,
        ),
      );

  Future<void> _insertMap(
    String itemId,
    String productId,
    String variantId,
    int perUnit,
    int now,
  ) async {
    _checkPerUnit(perUnit);
    final v = await _activeVariant(variantId);
    if (v.productId != productId) {
      throw const InventoryException(InventoryError.notFound);
    }
    if (await _activeMap(variantId) != null) {
      throw const InventoryException(InventoryError.alreadyMapped);
    }
    if (await _guard.mapConflicts(variantId: variantId, itemId: itemId)) {
      throw const InventoryException(InventoryError.duplicateConsumption);
    }
    final id = _uuid.v4();
    await _db
        .into(_db.inventoryVariantMaps)
        .insert(
          InventoryVariantMapsCompanion.insert(
            id: id,
            storeId: _store,
            variantId: variantId,
            itemId: itemId,
            quantityPerUnit: perUnit,
            createdAtUtc: now,
            updatedAtUtc: now,
            version: 1,
          ),
        );
    await _recordRow(
      SyncEntityType.inventoryVariantMap,
      id,
      SyncOperationType.create,
    );
  }

  Future<void> _retireMap(InventoryVariantMapRow m) async {
    final now = _now();
    final n =
        await (_db.update(
          _db.inventoryVariantMaps,
        )..where((r) => r.id.equals(m.id) & r.version.equals(m.version))).write(
          InventoryVariantMapsCompanion(
            deletedAtUtc: Value(now),
            updatedAtUtc: Value(now),
            version: Value(m.version + 1),
          ),
        );
    if (n != 1) throw const InventoryException(InventoryError.staleVersion);
    await _recordRow(
      SyncEntityType.inventoryVariantMap,
      m.id,
      SyncOperationType.delete,
    );
  }

  Future<void> _bumpItem(
    InventoryItemRow item,
    InventoryItemsCompanion values, {
    int? now,
  }) async {
    final t = now ?? _now();
    final n =
        await (_db.update(_db.inventoryItems)..where(
              (i) => i.id.equals(item.id) & i.version.equals(item.version),
            ))
            .write(
              values.copyWith(
                updatedAtUtc: Value(t),
                version: Value(item.version + 1),
              ),
            );
    if (n != 1) throw const InventoryException(InventoryError.staleVersion);
    await _recordRow(
      SyncEntityType.inventoryItem,
      item.id,
      SyncOperationType.update,
    );
  }

  /// Outbox entry with the row's current Drift JSON as payload.
  Future<void> _recordRow(String entityType, String id, String op) async {
    if (!_sync.enabled) return;
    final Map<String, Object?> payload = switch (entityType) {
      SyncEntityType.inventoryItem => (await (_db.select(
        _db.inventoryItems,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.inventoryVariantMap => (await (_db.select(
        _db.inventoryVariantMaps,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.inventoryContainerLink => (await (_db.select(
        _db.inventoryContainerLinks,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.inventorySupplyLink => (await (_db.select(
        _db.inventorySupplyLinks,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.inventoryDocument => (await (_db.select(
        _db.inventoryDocuments,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      _ => (await (_db.select(
        _db.inventoryMovements,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
    };
    await _sync.record(
      entityType: entityType,
      entityId: id,
      operationType: op,
      payload: payload,
    );
  }
}

class _Pool {
  _Pool(this.item, this.balance)
    : state = StockState(
        quantity: balance.quantity,
        unknown: balance.unknownCostQuantity,
        value: balance.valueCentavos,
      ),
      lastSequence = balance.lastSequence;

  final InventoryItemRow item;
  final InventoryBalanceRow balance;
  StockState state;
  int lastSequence;
  bool touched = false;
}

class _Line {
  const _Line(
    this.itemId,
    this.delta,
    this.after,
    this.variantId,
    this.sourcePerUnit,
  );
  final String itemId;
  final StockDelta delta;
  final StockState after;
  final String? variantId;
  final int? sourcePerUnit;
}

/// Running balances while a document is being built.
class _Draft {
  _Draft(this._pools);
  final Map<String, _Pool> _pools;
  final lines = <_Line>[];
  int? wasteQuantity;
  int? wasteValue;

  _Pool pool(String itemId) =>
      _pools[itemId] ??
      (throw const InventoryException(InventoryError.notFound));

  void add(
    String itemId,
    StockDelta d, {
    String? variantId,
    int? sourcePerUnit,
  }) {
    if (d.isZero) return;
    final p = pool(itemId);
    p.state = p.state.apply(d);
    p.touched = true;
    lines.add(_Line(itemId, d, p.state, variantId, sourcePerUnit));
  }
}
