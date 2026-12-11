import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import 'addon_repository.dart' show AddonRepository, CatalogVariantRef;
import 'catalog_payloads.dart';

/// A favorite with its (active) target.
class FavoriteView {
  const FavoriteView({
    required this.id,
    required this.version,
    required this.sortOrder,
    required this.target,
  });
  final String id;
  final int version;
  final int sortOrder;
  final CatalogVariantRef target;
}

/// Quick-access favorites. Store-shared: each change is an outbox entry and
/// favorites are part of backups. Deleted targets are hidden here and their
/// favorites are retired when the item is deleted.
class FavoritesRepository {
  FavoritesRepository(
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

  Stream<List<FavoriteView>> watchFavorites() => _db
      .customSelect(
        'SELECT f.id AS f_id, f.version AS f_version, f.sort_order AS f_order, '
        'p.id AS p_id, v.id AS v_id, p.name AS p_name, v.label AS v_label, '
        'p.kind AS p_kind, p.charge_class AS p_charge, '
        'v.selling_price_centavos AS v_price '
        'FROM favorites f JOIN product_variants v ON v.id = f.variant_id '
        'AND v.store_id = f.store_id '
        'JOIN products p ON p.id = v.product_id AND p.store_id = v.store_id '
        'WHERE f.store_id = ? AND f.deleted_at_utc IS NULL '
        'AND v.deleted_at_utc IS NULL AND p.deleted_at_utc IS NULL '
        'ORDER BY f.sort_order, f.id',
        variables: [Variable.withString(_identity.storeId)],
        readsFrom: {_db.favorites, _db.productVariants, _db.products},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            FavoriteView(
              id: r.read<String>('f_id'),
              version: r.read<int>('f_version'),
              sortOrder: r.read<int>('f_order'),
              target: AddonRepository.refOf(r),
            ),
        ],
      );

  /// Variant IDs that are favorites (for star toggles).
  Stream<Set<String>> watchFavoriteVariantIds() =>
      (_db.select(_db.favorites)..where(
            (f) =>
                f.storeId.equals(_identity.storeId) & f.deletedAtUtc.isNull(),
          ))
          .watch()
          .map((rows) => {for (final r in rows) r.variantId});

  /// Adds or removes [variantId]. Returns true when it is now a favorite.
  Future<bool> toggle(String variantId) => _lock.run(
    () => _db.transaction(() async {
      final now = _now();
      final existing = await _active(variantId);
      if (existing != null) {
        await (_db.update(
          _db.favorites,
        )..where((f) => f.id.equals(existing.id))).write(
          FavoritesCompanion(
            deletedAtUtc: Value(now),
            updatedAtUtc: Value(now),
            version: Value(existing.version + 1),
          ),
        );
        await _record(existing.id, SyncOperationType.delete);
        return false;
      }
      final target = await _db
          .customSelect(
            'SELECT 1 FROM product_variants v JOIN products p ON p.id = v.product_id '
            'WHERE v.id = ? AND v.store_id = ? AND v.deleted_at_utc IS NULL '
            'AND p.deleted_at_utc IS NULL',
            variables: [
              Variable.withString(variantId),
              Variable.withString(_identity.storeId),
            ],
          )
          .getSingleOrNull();
      if (target == null) throw StateError('Favorite target is not active.');
      final next = await _db
          .customSelect(
            'SELECT COALESCE(MAX(sort_order), -1) + 1 AS n FROM favorites '
            'WHERE store_id = ? AND deleted_at_utc IS NULL',
            variables: [Variable.withString(_identity.storeId)],
          )
          .getSingle();
      final id = _uuid.v4();
      await _db
          .into(_db.favorites)
          .insert(
            FavoritesCompanion.insert(
              id: id,
              storeId: _identity.storeId,
              variantId: variantId,
              sortOrder: next.read<int>('n'),
              createdAtUtc: now,
              updatedAtUtc: now,
              version: 1,
            ),
          );
      await _record(id, SyncOperationType.create);
      return true;
    }),
  );

  /// Moves a favorite one place up (delta −1) or down (+1) by swapping
  /// sort orders with its neighbour. Returns false at either end.
  Future<bool> move(String favoriteId, int delta) => _lock.run(
    () => _db.transaction(() async {
      final list =
          await (_db.select(_db.favorites)
                ..where(
                  (f) =>
                      f.storeId.equals(_identity.storeId) &
                      f.deletedAtUtc.isNull(),
                )
                ..orderBy([
                  (f) => OrderingTerm.asc(f.sortOrder),
                  (f) => OrderingTerm.asc(f.id),
                ]))
              .get();
      final i = list.indexWhere((f) => f.id == favoriteId);
      final j = i + delta;
      if (i < 0 || j < 0 || j >= list.length) return false;
      final now = _now();
      // Renumber densely so equal orders never stall a move.
      final reordered = [...list];
      reordered[i] = list[j];
      reordered[j] = list[i];
      for (final (n, f) in reordered.indexed) {
        if (f.sortOrder == n) continue;
        await (_db.update(
          _db.favorites,
        )..where((t) => t.id.equals(f.id))).write(
          FavoritesCompanion(
            sortOrder: Value(n),
            updatedAtUtc: Value(now),
            version: Value(f.version + 1),
          ),
        );
        await _record(f.id, SyncOperationType.update);
      }
      return true;
    }),
  );

  Future<Favorite?> _active(String variantId) =>
      (_db.select(_db.favorites)..where(
            (f) =>
                f.storeId.equals(_identity.storeId) &
                f.variantId.equals(variantId) &
                f.deletedAtUtc.isNull(),
          ))
          .getSingleOrNull();

  Future<void> _record(String id, String op) async => _sync.record(
    entityType: SyncEntityType.favorite,
    entityId: id,
    operationType: op,
    payload: favoritePayload(
      await (_db.select(
        _db.favorites,
      )..where((f) => f.id.equals(id))).getSingle(),
    ),
  );
}
