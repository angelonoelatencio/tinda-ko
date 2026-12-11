import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../../core/text/search_text.dart';
import '../domain/units.dart';
import 'catalog_payloads.dart';

/// Store units: standard ones (read-only reference data) and owner units.
class UnitRepository {
  UnitRepository(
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

  static UnitDef toDef(UnitDefinition u) => UnitDef(
    id: u.id,
    code: u.code,
    label: u.label,
    dimension: UnitDimension.fromCode(u.dimension),
    factor: u.factor,
    version: u.version,
  );

  SimpleSelectStatement<$UnitDefinitionsTable, UnitDefinition> _active() =>
      _db.select(_db.unitDefinitions)
        ..where(
          (u) => u.storeId.equals(_identity.storeId) & u.deletedAtUtc.isNull(),
        )
        ..orderBy([
          (u) => OrderingTerm.asc(u.dimension),
          (u) => OrderingTerm.asc(u.factor),
          (u) => OrderingTerm.asc(u.code),
          (u) => OrderingTerm.asc(u.normalizedLabel),
        ]);

  Stream<List<UnitDef>> watchUnits() =>
      _active().watch().map((rows) => rows.map(toDef).toList());

  Future<List<UnitDef>> listUnits() async =>
      (await _active().get()).map(toDef).toList();

  /// Number of active pricing rules using [unitId].
  Future<int> usageCount(String unitId) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM service_pricing '
          'WHERE unit_id = ? AND deleted_at_utc IS NULL',
          variables: [Variable.withString(unitId)],
          readsFrom: {_db.servicePricing},
        )
        .getSingle();
    return row.read<int>('n');
  }

  String _label(String raw) {
    final label = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (label.isEmpty) throw const UnitException(UnitError.blankLabel);
    if (label.length > UnitDef.maxLabelLength) {
      throw const UnitException(UnitError.labelTooLong);
    }
    return label;
  }

  Future<void> _checkLabelFree(String normalized, {String? exceptId}) async {
    final clash =
        await (_db.select(_db.unitDefinitions)..where(
              (u) =>
                  u.storeId.equals(_identity.storeId) &
                  u.normalizedLabel.equals(normalized) &
                  u.deletedAtUtc.isNull() &
                  (exceptId == null
                      ? const Constant(true)
                      : u.id.equals(exceptId).not()),
            ))
            .getSingleOrNull();
    if (clash != null) throw const UnitException(UnitError.labelTaken);
  }

  Future<String> createUnit({
    required String label,
    required UnitDimension dimension,
    required int factor,
  }) => _lock.run(() async {
    final clean = _label(label);
    UnitMath.checkFactor(factor);
    final id = _uuid.v4();
    final now = _now();
    await _db.transaction(() async {
      await _checkLabelFree(SearchText.normalize(clean));
      await _db
          .into(_db.unitDefinitions)
          .insert(
            UnitDefinitionsCompanion.insert(
              id: id,
              storeId: _identity.storeId,
              label: Value(clean),
              normalizedLabel: Value(SearchText.normalize(clean)),
              dimension: dimension.code,
              factor: factor,
              createdAtUtc: now,
              updatedAtUtc: now,
              version: 1,
            ),
          );
      await _record(id, SyncOperationType.create);
    });
    return id;
  });

  /// Renames, or changes dimension/factor. A unit used by pricing rules may
  /// only be renamed: changing its meaning would reinterpret history, so
  /// the owner creates a replacement unit instead. Standard units are
  /// read-only. Returns false on a no-op.
  Future<bool> updateUnit(
    String id, {
    required int expectedVersion,
    required String label,
    required UnitDimension dimension,
    required int factor,
  }) => _lock.run(() async {
    final clean = _label(label);
    UnitMath.checkFactor(factor);
    var changed = false;
    await _db.transaction(() async {
      final row = await _byId(id);
      if (row.code != null) {
        throw const UnitException(UnitError.standardReadOnly);
      }
      if (row.version != expectedVersion) {
        throw const UnitException(UnitError.staleVersion);
      }
      final meaningChanged =
          row.dimension != dimension.code || row.factor != factor;
      if (row.label == clean && !meaningChanged) return;
      if (meaningChanged && await usageCount(id) > 0) {
        throw const UnitException(UnitError.inUse);
      }
      await _checkLabelFree(SearchText.normalize(clean), exceptId: id);
      await (_db.update(_db.unitDefinitions)
            ..where((u) => u.id.equals(id) & u.version.equals(expectedVersion)))
          .write(
            UnitDefinitionsCompanion(
              label: Value(clean),
              normalizedLabel: Value(SearchText.normalize(clean)),
              dimension: Value(dimension.code),
              factor: Value(factor),
              updatedAtUtc: Value(_now()),
              version: Value(expectedVersion + 1),
            ),
          );
      await _record(id, SyncOperationType.update);
      changed = true;
    });
    return changed;
  });

  /// Refused while pricing rules use it; standard units cannot be deleted.
  Future<void> deleteUnit(String id, {required int expectedVersion}) =>
      _lock.run(
        () => _db.transaction(() async {
          final row = await _byId(id);
          if (row.code != null) {
            throw const UnitException(UnitError.standardReadOnly);
          }
          if (row.version != expectedVersion) {
            throw const UnitException(UnitError.staleVersion);
          }
          if (await usageCount(id) > 0) {
            throw const UnitException(UnitError.inUse);
          }
          final now = _now();
          await (_db.update(
            _db.unitDefinitions,
          )..where((u) => u.id.equals(id))).write(
            UnitDefinitionsCompanion(
              deletedAtUtc: Value(now),
              updatedAtUtc: Value(now),
              version: Value(expectedVersion + 1),
            ),
          );
          await _record(id, SyncOperationType.delete);
        }),
      );

  Future<UnitDefinition> _byId(String id) async {
    final row =
        await (_db.select(_db.unitDefinitions)..where(
              (u) =>
                  u.id.equals(id) &
                  u.storeId.equals(_identity.storeId) &
                  u.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const UnitException(UnitError.notFound);
    return row;
  }

  Future<void> _record(String id, String op) async => _sync.record(
    entityType: SyncEntityType.unitDefinition,
    entityId: id,
    operationType: op,
    payload: unitPayload(
      await (_db.select(
        _db.unitDefinitions,
      )..where((u) => u.id.equals(id))).getSingle(),
    ),
  );
}
