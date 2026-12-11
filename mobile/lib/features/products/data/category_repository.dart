import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../domain/product_errors.dart';
import '../domain/product_models.dart';
import 'sync_payloads.dart';

/// Where products of a deleted category go.
class CategoryReassignment {
  /// [targetCategoryId] null = Uncategorized.
  const CategoryReassignment(this.targetCategoryId);
  final String? targetCategoryId;
}

abstract interface class CategoryRepository {
  /// Active categories, sorted by name, with active product counts.
  Stream<List<CategoryView>> watchCategories();

  Future<String> createCategory(String name);

  /// Returns false when the name is unchanged (nothing written).
  Future<bool> renameCategory(
    String id, {
    required int expectedVersion,
    required String name,
  });

  /// Refused with [ProductErrorCode.categoryInUse] while active products use
  /// it, unless [reassign] says where they go. Atomic.
  Future<void> deleteCategory(
    String id, {
    required int expectedVersion,
    CategoryReassignment? reassign,
  });
}

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(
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

  int _now() => _clock().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<CategoryView>> watchCategories() => _db
      .customSelect(
        'SELECT c.id, c.name, c.version, '
        '(SELECT COUNT(*) FROM products p WHERE p.category_id = c.id '
        'AND p.store_id = c.store_id AND p.deleted_at_utc IS NULL) AS n '
        'FROM categories c WHERE c.store_id = ? AND c.deleted_at_utc IS NULL '
        'ORDER BY c.normalized_name, c.id',
        variables: [Variable.withString(_identity.storeId)],
        readsFrom: {_db.categories, _db.products},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            CategoryView(
              id: r.read<String>('id'),
              name: r.read<String>('name'),
              version: r.read<int>('version'),
              activeProductCount: r.read<int>('n'),
            ),
        ],
      );

  ({String name, String key}) _clean(String raw) {
    final name = ProductNormalizer.name(raw);
    if (name.isEmpty) {
      throw const ProductException(ProductErrorCode.blankCategoryName);
    }
    if (name.length > ProductNormalizer.maxCategoryLength) {
      throw const ProductException(ProductErrorCode.categoryNameTooLong);
    }
    return (name: name, key: ProductNormalizer.categoryKey(name));
  }

  Future<void> _checkNameFree(String key, {String? exceptId}) async {
    final clash =
        await (_db.select(_db.categories)..where(
              (c) =>
                  c.storeId.equals(_identity.storeId) &
                  c.normalizedName.equals(key) &
                  c.deletedAtUtc.isNull() &
                  (exceptId == null
                      ? const Constant(true)
                      : c.id.equals(exceptId).not()),
            ))
            .getSingleOrNull();
    if (clash != null) {
      throw const ProductException(ProductErrorCode.categoryNameTaken);
    }
  }

  Future<Category> _active(String id) async {
    final c =
        await (_db.select(_db.categories)..where(
              (c) =>
                  c.id.equals(id) &
                  c.storeId.equals(_identity.storeId) &
                  c.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (c == null) throw const ProductException(ProductErrorCode.notFound);
    return c;
  }

  @override
  Future<String> createCategory(String name) async {
    final clean = _clean(name);
    final id = _uuid.v4();
    final now = _now();
    await _db.transaction(() async {
      await _checkNameFree(clean.key);
      await _db
          .into(_db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: id,
              storeId: _identity.storeId,
              name: clean.name,
              normalizedName: clean.key,
              createdAtUtc: now,
              updatedAtUtc: now,
              version: 1,
            ),
          );
      await _record(id, SyncOperationType.create);
    });
    return id;
  }

  @override
  Future<bool> renameCategory(
    String id, {
    required int expectedVersion,
    required String name,
  }) async {
    final clean = _clean(name);
    return _db.transaction(() async {
      final c = await _active(id);
      if (c.version != expectedVersion) {
        throw const ProductException(ProductErrorCode.staleVersion);
      }
      if (c.name == clean.name) return false;
      await _checkNameFree(clean.key, exceptId: id);
      await _bump(
        c,
        CategoriesCompanion(
          name: Value(clean.name),
          normalizedName: Value(clean.key),
        ),
      );
      await _record(id, SyncOperationType.update);
      return true;
    });
  }

  @override
  Future<void> deleteCategory(
    String id, {
    required int expectedVersion,
    CategoryReassignment? reassign,
  }) async {
    final now = _now();
    await _db.transaction(() async {
      final c = await _active(id);
      if (c.version != expectedVersion) {
        throw const ProductException(ProductErrorCode.staleVersion);
      }
      final users =
          await (_db.select(_db.products)..where(
                (p) =>
                    p.storeId.equals(_identity.storeId) &
                    p.categoryId.equals(id) &
                    p.deletedAtUtc.isNull(),
              ))
              .get();
      if (users.isNotEmpty) {
        if (reassign == null) {
          throw ProductException(
            ProductErrorCode.categoryInUse,
            count: users.length,
          );
        }
        final target = reassign.targetCategoryId;
        if (target == id) {
          throw const ProductException(ProductErrorCode.invalidCategory);
        }
        if (target != null) await _active(target);
        for (final p in users) {
          await (_db.update(_db.products)
                ..where((t) => t.id.equals(p.id) & t.version.equals(p.version)))
              .write(
                ProductsCompanion(
                  categoryId: Value(target),
                  version: Value(p.version + 1),
                  updatedAtUtc: Value(now),
                ),
              );
          await _recordProduct(p.id);
        }
      }
      // Deleted products may still point at it; the composite FK keeps
      // that valid because the tombstoned row remains.
      await _bump(c, CategoriesCompanion(deletedAtUtc: Value(now)));
      await _record(id, SyncOperationType.delete);
    });
  }

  Future<void> _bump(Category c, CategoriesCompanion values) async {
    final n =
        await (_db.update(
          _db.categories,
        )..where((t) => t.id.equals(c.id) & t.version.equals(c.version))).write(
          values.copyWith(
            version: Value(c.version + 1),
            updatedAtUtc: Value(_now()),
          ),
        );
    if (n != 1) throw const ProductException(ProductErrorCode.staleVersion);
  }

  Future<void> _record(String id, String op) async {
    if (!_sync.enabled) return;
    final c = await (_db.select(
      _db.categories,
    )..where((t) => t.id.equals(id))).getSingle();
    await _sync.record(
      entityType: SyncEntityType.category,
      entityId: id,
      operationType: op,
      payload: {
        'id': c.id,
        'storeId': c.storeId,
        'name': c.name,
        'createdAtUtc': c.createdAtUtc,
        'updatedAtUtc': c.updatedAtUtc,
        'version': c.version,
        'deletedAtUtc': c.deletedAtUtc,
      },
    );
  }

  Future<void> _recordProduct(String id) async {
    if (!_sync.enabled) return;
    final p = await (_db.select(
      _db.products,
    )..where((t) => t.id.equals(id))).getSingle();
    await _sync.record(
      entityType: SyncEntityType.product,
      entityId: id,
      operationType: SyncOperationType.update,
      payload: productPayload(p),
    );
  }
}
