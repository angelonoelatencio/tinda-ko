import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart' show SqliteException;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../inventory/data/consumption_guard.dart';
import '../domain/addons.dart';
import '../domain/catalog_kinds.dart';
import 'catalog_payloads.dart';

/// An active variant that can be linked as an add-on (or targeted by a
/// favorite), with display data.
class CatalogVariantRef {
  const CatalogVariantRef({
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.variantLabel,
    required this.kind,
    required this.priceCentavos,
    this.chargeClass,
  });

  final String productId;
  final String variantId;
  final String productName;
  final String variantLabel;
  final SellableKind kind;
  final ChargeClass? chargeClass;
  final int priceCentavos;

  String get displayName => '$productName · $variantLabel';
}

/// A configured link with what it points at.
class AddonLinkView {
  const AddonLinkView({
    required this.rule,
    required this.target,
    this.parentVariantLabel,
  });
  final AddonRule rule;
  final CatalogVariantRef target;

  /// Set when the link applies to one size only.
  final String? parentVariantLabel;
}

class AddonRepository {
  AddonRepository(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    WriteLock? lock,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _sync = SyncRecorder(_db, _identity, outbox: outbox),
       _lock = lock ?? WriteLock(),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalIdentity _identity;
  final SyncRecorder _sync;
  final WriteLock _lock;
  final Uuid _uuid;
  final DateTime Function() _clock;

  int _now() => _clock().toUtc().millisecondsSinceEpoch;

  static const _refColumns =
      'p.id AS p_id, v.id AS v_id, p.name AS p_name, v.label AS v_label, '
      'p.kind AS p_kind, p.charge_class AS p_charge, '
      'v.selling_price_centavos AS v_price';

  static CatalogVariantRef refOf(QueryRow r) => CatalogVariantRef(
    productId: r.read<String>('p_id'),
    variantId: r.read<String>('v_id'),
    productName: r.read<String>('p_name'),
    variantLabel: r.read<String>('v_label'),
    kind: SellableKind.fromCode(r.read<String>('p_kind')),
    chargeClass: ChargeClass.fromCode(r.readNullable<String>('p_charge')),
    priceCentavos: r.read<int>('v_price'),
  );

  /// Active variants of other products that may be offered as add-ons.
  Future<List<CatalogVariantRef>> candidates({
    required String excludeProductId,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT $_refColumns FROM product_variants v JOIN products p '
          'ON p.id = v.product_id AND p.store_id = v.store_id '
          'WHERE v.store_id = ? AND v.deleted_at_utc IS NULL '
          'AND p.deleted_at_utc IS NULL AND p.id <> ? '
          "ORDER BY CASE p.kind WHEN 'service' THEN 0 WHEN 'charge' THEN 1 "
          'ELSE 2 END, lower(p.name), v.base_quantity',
          variables: [
            Variable.withString(_identity.storeId),
            Variable.withString(excludeProductId),
          ],
          readsFrom: {_db.productVariants, _db.products},
        )
        .get();
    return rows.map(refOf).toList();
  }

  Stream<List<AddonLinkView>> watchForProduct(String productId) => _db
      .customSelect(
        'SELECT a.*, $_refColumns, pv.label AS parent_label '
        'FROM addon_links a '
        'JOIN product_variants v ON v.id = a.addon_variant_id '
        'AND v.store_id = a.store_id '
        'JOIN products p ON p.id = v.product_id AND p.store_id = v.store_id '
        'LEFT JOIN product_variants pv ON pv.id = a.parent_variant_id '
        'WHERE a.store_id = ? AND a.parent_product_id = ? '
        'AND a.deleted_at_utc IS NULL AND v.deleted_at_utc IS NULL '
        'AND p.deleted_at_utc IS NULL '
        'ORDER BY a.sort_order, lower(p.name), a.id',
        variables: [
          Variable.withString(_identity.storeId),
          Variable.withString(productId),
        ],
        readsFrom: {_db.addonLinks, _db.productVariants, _db.products},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            AddonLinkView(
              rule: _ruleOf(_db.addonLinks.map(r.data)),
              target: refOf(r),
              parentVariantLabel: r.readNullable<String>('parent_label'),
            ),
        ],
      );

  static AddonRule _ruleOf(AddonLink a) => AddonRule(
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
  );

  Future<String> createLink(AddonRule draft) => _lock.run(() async {
    draft.validateBounds();
    final id = _uuid.v4();
    final now = _now();
    await _guard(
      () => _db.transaction(() async {
        await _checkTargets(draft);
        final nextOrder = await _db
            .customSelect(
              'SELECT COALESCE(MAX(sort_order), -1) + 1 AS n FROM addon_links '
              'WHERE parent_product_id = ? AND deleted_at_utc IS NULL',
              variables: [Variable.withString(draft.parentProductId)],
            )
            .getSingle();
        await _db
            .into(_db.addonLinks)
            .insert(
              AddonLinksCompanion.insert(
                id: id,
                storeId: _identity.storeId,
                parentProductId: draft.parentProductId,
                parentVariantId: Value(draft.parentVariantId),
                addonVariantId: draft.addonVariantId,
                required: Value(draft.required),
                chargePer: draft.chargePer.code,
                defaultQuantity: draft.defaultQuantity,
                minQuantity: draft.minQuantity,
                maxQuantity: draft.maxQuantity,
                sortOrder: Value(nextOrder.read<int>('n')),
                active: Value(draft.active),
                createdAtUtc: now,
                updatedAtUtc: now,
                version: 1,
              ),
            );
        await _record(id, SyncOperationType.create);
      }),
    );
    return id;
  });

  /// Changes selection rules. Parent and target are fixed: delete and
  /// re-create to point elsewhere. Returns false on a no-op.
  Future<bool> updateLink(
    String id, {
    required int expectedVersion,
    required AddonRule rule,
  }) => _lock.run(() async {
    rule.validateBounds();
    var changed = false;
    await _db.transaction(() async {
      final row = await _byId(id);
      if (row.version != expectedVersion) {
        throw const AddonException(AddonError.staleVersion);
      }
      final current = _ruleOf(row);
      if (current.required == rule.required &&
          current.chargePer == rule.chargePer &&
          current.defaultQuantity == rule.defaultQuantity &&
          current.minQuantity == rule.minQuantity &&
          current.maxQuantity == rule.maxQuantity &&
          current.active == rule.active) {
        return;
      }
      await (_db.update(_db.addonLinks)
            ..where((a) => a.id.equals(id) & a.version.equals(expectedVersion)))
          .write(
            AddonLinksCompanion(
              required: Value(rule.required),
              chargePer: Value(rule.chargePer.code),
              defaultQuantity: Value(rule.defaultQuantity),
              minQuantity: Value(rule.minQuantity),
              maxQuantity: Value(rule.maxQuantity),
              active: Value(rule.active),
              updatedAtUtc: Value(_now()),
              version: Value(expectedVersion + 1),
            ),
          );
      await _record(id, SyncOperationType.update);
      changed = true;
    });
    return changed;
  });

  Future<void> deleteLink(String id, {required int expectedVersion}) =>
      _lock.run(
        () => _db.transaction(() async {
          final row = await _byId(id);
          if (row.version != expectedVersion) {
            throw const AddonException(AddonError.staleVersion);
          }
          final now = _now();
          await (_db.update(
            _db.addonLinks,
          )..where((a) => a.id.equals(id))).write(
            AddonLinksCompanion(
              deletedAtUtc: Value(now),
              active: const Value(false),
              updatedAtUtc: Value(now),
              version: Value(expectedVersion + 1),
            ),
          );
          await _record(id, SyncOperationType.delete);
        }),
      );

  /// Parent and target must be active, in this store, distinct products,
  /// and the link must not create a cycle between products.
  Future<void> _checkTargets(AddonRule draft) async {
    final store = _identity.storeId;
    final parent = await _db
        .customSelect(
          'SELECT 1 FROM products WHERE id = ? AND store_id = ? '
          'AND deleted_at_utc IS NULL',
          variables: [
            Variable.withString(draft.parentProductId),
            Variable.withString(store),
          ],
        )
        .getSingleOrNull();
    if (parent == null) throw const AddonException(AddonError.notFound);
    if (draft.parentVariantId != null) {
      final pv = await _db
          .customSelect(
            'SELECT 1 FROM product_variants WHERE id = ? AND product_id = ? '
            'AND store_id = ? AND deleted_at_utc IS NULL',
            variables: [
              Variable.withString(draft.parentVariantId!),
              Variable.withString(draft.parentProductId),
              Variable.withString(store),
            ],
          )
          .getSingleOrNull();
      if (pv == null) throw const AddonException(AddonError.crossStore);
    }
    final target = await _db
        .customSelect(
          'SELECT v.product_id AS pid FROM product_variants v JOIN products p '
          'ON p.id = v.product_id AND p.store_id = v.store_id '
          'WHERE v.id = ? AND v.store_id = ? AND v.deleted_at_utc IS NULL '
          'AND p.deleted_at_utc IS NULL',
          variables: [
            Variable.withString(draft.addonVariantId),
            Variable.withString(store),
          ],
        )
        .getSingleOrNull();
    if (target == null) throw const AddonException(AddonError.inactiveTarget);
    final edges = <String, Set<String>>{};
    final links = await _db
        .customSelect(
          'SELECT a.parent_product_id AS parent, v.product_id AS child '
          'FROM addon_links a JOIN product_variants v ON v.id = a.addon_variant_id '
          'WHERE a.store_id = ? AND a.deleted_at_utc IS NULL',
          variables: [Variable.withString(store)],
        )
        .get();
    for (final l in links) {
      edges
          .putIfAbsent(l.read<String>('parent'), () => {})
          .add(l.read<String>('child'));
    }
    final targetProduct = target.read<String>('pid');
    if (targetProduct == draft.parentProductId) {
      throw const AddonException(AddonError.selfReference);
    }
    if (AddonResolver.createsCycle(
      edges,
      parentProductId: draft.parentProductId,
      targetProductId: targetProduct,
    )) {
      throw const AddonException(AddonError.cycle);
    }
    // Day 3.1: the parent must not already take this add-on's stock
    // through a supply link (one sale would deduct it twice).
    if (await ConsumptionGuard(_db, store).addonConflicts(
      parentProductId: draft.parentProductId,
      parentVariantId: draft.parentVariantId,
      addonVariantId: draft.addonVariantId,
    )) {
      throw const AddonException(AddonError.duplicateConsumption);
    }
  }

  Future<AddonLink> _byId(String id) async {
    final row =
        await (_db.select(_db.addonLinks)..where(
              (a) =>
                  a.id.equals(id) &
                  a.storeId.equals(_identity.storeId) &
                  a.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const AddonException(AddonError.notFound);
    return row;
  }

  Future<void> _guard(Future<void> Function() body) async {
    try {
      await body();
    } on SqliteException catch (e) {
      // 2067 = UNIQUE constraint: the same add-on is already linked.
      if (e.extendedResultCode == 2067) {
        throw const AddonException(AddonError.duplicate);
      }
      rethrow;
    }
  }

  Future<void> _record(String id, String op) async => _sync.record(
    entityType: SyncEntityType.addonLink,
    entityId: id,
    operationType: op,
    payload: addonPayload(
      await (_db.select(
        _db.addonLinks,
      )..where((a) => a.id.equals(id))).getSingle(),
    ),
  );
}
