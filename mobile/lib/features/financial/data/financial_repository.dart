import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../catalog/data/catalog_payloads.dart';
import '../domain/fees.dart';

/// A configured financial service with its fee schedule.
class FinancialServiceView {
  const FinancialServiceView({
    required this.id,
    required this.version,
    required this.providerLabel,
    required this.direction,
    required this.collection,
    required this.active,
    required this.tiers,
  });

  final String id;
  final int version;
  final String providerLabel;
  final FinancialDirection direction;
  final FeeCollection collection;
  final bool active;
  final List<FeeTier> tiers;
}

/// Local fee configuration for cash-in/cash-out. There is no provider API,
/// no credentials and no transaction posting (Day 6). Real stores start
/// with no services: the owner enters their own rates.
class FinancialRepository {
  FinancialRepository(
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

  static const maxLabelLength = 60;

  int _now() => _clock().toUtc().millisecondsSinceEpoch;

  static FeeTier _tierOf(FeeTierRow t) => FeeTier(
    id: t.id,
    lowerCentavos: t.lowerCentavos,
    upperCentavos: t.upperCentavos,
    mode: FeeMode.fromCode(t.feeMode),
    fixedCentavos: t.fixedCentavos,
    percentBps: t.percentBps,
    minFeeCentavos: t.minFeeCentavos,
    maxFeeCentavos: t.maxFeeCentavos,
  );

  Stream<List<FinancialServiceView>> watchServices() {
    final services = _db.select(_db.financialServices)
      ..where(
        (s) => s.storeId.equals(_identity.storeId) & s.deletedAtUtc.isNull(),
      )
      ..orderBy([
        (s) => OrderingTerm.asc(s.direction),
        (s) => OrderingTerm.asc(s.providerLabel),
      ]);
    return services.watch().asyncMap((rows) async {
      final tiers =
          await (_db.select(_db.feeTiers)
                ..where(
                  (t) =>
                      t.storeId.equals(_identity.storeId) &
                      t.deletedAtUtc.isNull(),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.lowerCentavos)]))
              .get();
      return [
        for (final s in rows)
          FinancialServiceView(
            id: s.id,
            version: s.version,
            providerLabel: s.providerLabel,
            direction: FinancialDirection.fromCode(s.direction),
            collection: FeeCollection.fromCode(s.feeCollection),
            active: s.active,
            tiers: [
              for (final t in tiers.where((t) => t.serviceId == s.id))
                _tierOf(t),
            ],
          ),
      ];
    });
  }

  String _label(String raw) {
    final label = raw.trim();
    if (label.isEmpty || label.length > maxLabelLength) {
      throw const FeeException(FeeError.blankProvider);
    }
    return label;
  }

  Future<String> createService({
    required String providerLabel,
    required FinancialDirection direction,
    required FeeCollection collection,
    required List<FeeTier> tiers,
  }) => _lock.run(() async {
    final label = _label(providerLabel);
    if (!FeeCollection.allowedFor(direction).contains(collection)) {
      throw const FeeException(FeeError.invalidCollection);
    }
    final sorted = FeeSchedule.validate(tiers);
    final id = _uuid.v4();
    final now = _now();
    await _db.transaction(() async {
      await _db
          .into(_db.financialServices)
          .insert(
            FinancialServicesCompanion.insert(
              id: id,
              storeId: _identity.storeId,
              providerLabel: label,
              direction: direction.code,
              feeCollection: collection.code,
              createdAtUtc: now,
              updatedAtUtc: now,
              version: 1,
            ),
          );
      await _recordService(id, SyncOperationType.create);
      await _insertTiers(id, sorted, now);
    });
    return id;
  });

  /// Updates the service. A changed schedule replaces the tiers (old tiers
  /// become tombstones; the service version increases), so a future
  /// transaction snapshot can name the exact version it used.
  /// Returns false on a no-op.
  Future<bool> updateService(
    String id, {
    required int expectedVersion,
    required String providerLabel,
    required FeeCollection collection,
    required bool active,
    required List<FeeTier> tiers,
  }) => _lock.run(() async {
    final label = _label(providerLabel);
    final sorted = FeeSchedule.validate(tiers);
    var changed = false;
    await _db.transaction(() async {
      final row = await _service(id);
      if (row.version != expectedVersion) {
        throw const FeeException(FeeError.staleVersion);
      }
      if (!FeeCollection.allowedFor(FinancialDirection.fromCode(row.direction))
          .contains(collection)) {
        throw const FeeException(FeeError.invalidCollection);
      }
      final current = await _tiers(id);
      final tiersChanged = !_sameTiers(current.map(_tierOf).toList(), sorted);
      final serviceChanged =
          row.providerLabel != label ||
          row.feeCollection != collection.code ||
          row.active != active;
      if (!tiersChanged && !serviceChanged) return;
      final now = _now();
      await (_db.update(_db.financialServices)
            ..where((s) => s.id.equals(id) & s.version.equals(expectedVersion)))
          .write(
            FinancialServicesCompanion(
              providerLabel: Value(label),
              feeCollection: Value(collection.code),
              active: Value(active),
              updatedAtUtc: Value(now),
              version: Value(expectedVersion + 1),
            ),
          );
      await _recordService(id, SyncOperationType.update);
      if (tiersChanged) {
        for (final t in current) {
          await _retireTier(t, now);
        }
        await _insertTiers(id, sorted, now);
      }
      changed = true;
    });
    return changed;
  });

  Future<void> deleteService(String id, {required int expectedVersion}) =>
      _lock.run(
        () => _db.transaction(() async {
          final row = await _service(id);
          if (row.version != expectedVersion) {
            throw const FeeException(FeeError.staleVersion);
          }
          final now = _now();
          for (final t in await _tiers(id)) {
            await _retireTier(t, now); // Children first.
          }
          await (_db.update(
            _db.financialServices,
          )..where((s) => s.id.equals(id))).write(
            FinancialServicesCompanion(
              deletedAtUtc: Value(now),
              updatedAtUtc: Value(now),
              version: Value(expectedVersion + 1),
            ),
          );
          await _recordService(id, SyncOperationType.delete);
        }),
      );

  static bool _sameTiers(List<FeeTier> a, List<FeeTier> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final x = a[i];
      final y = b[i];
      if (x.lowerCentavos != y.lowerCentavos ||
          x.upperCentavos != y.upperCentavos ||
          x.mode != y.mode ||
          x.fixedCentavos != y.fixedCentavos ||
          x.percentBps != y.percentBps ||
          x.minFeeCentavos != y.minFeeCentavos ||
          x.maxFeeCentavos != y.maxFeeCentavos) {
        return false;
      }
    }
    return true;
  }

  Future<void> _insertTiers(
    String serviceId,
    List<FeeTier> tiers,
    int now,
  ) async {
    for (final t in tiers) {
      final id = _uuid.v4();
      await _db
          .into(_db.feeTiers)
          .insert(
            FeeTiersCompanion.insert(
              id: id,
              storeId: _identity.storeId,
              serviceId: serviceId,
              lowerCentavos: t.lowerCentavos,
              upperCentavos: Value(t.upperCentavos),
              feeMode: t.mode.code,
              fixedCentavos: Value(
                t.mode == FeeMode.fixed ? t.fixedCentavos : null,
              ),
              percentBps: Value(
                t.mode == FeeMode.percent ? t.percentBps : null,
              ),
              minFeeCentavos: Value(t.minFeeCentavos),
              maxFeeCentavos: Value(t.maxFeeCentavos),
              createdAtUtc: now,
              updatedAtUtc: now,
              version: 1,
            ),
          );
      await _recordTier(id, SyncOperationType.create);
    }
  }

  Future<void> _retireTier(FeeTierRow t, int now) async {
    await (_db.update(_db.feeTiers)..where((x) => x.id.equals(t.id))).write(
      FeeTiersCompanion(
        deletedAtUtc: Value(now),
        updatedAtUtc: Value(now),
        version: Value(t.version + 1),
      ),
    );
    await _recordTier(t.id, SyncOperationType.delete);
  }

  Future<FinancialService> _service(String id) async {
    final row =
        await (_db.select(_db.financialServices)..where(
              (s) =>
                  s.id.equals(id) &
                  s.storeId.equals(_identity.storeId) &
                  s.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) throw const FeeException(FeeError.notFound);
    return row;
  }

  Future<List<FeeTierRow>> _tiers(String serviceId) =>
      (_db.select(_db.feeTiers)
            ..where(
              (t) => t.serviceId.equals(serviceId) & t.deletedAtUtc.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.lowerCentavos)]))
          .get();

  Future<void> _recordService(String id, String op) async => _sync.record(
    entityType: SyncEntityType.financialService,
    entityId: id,
    operationType: op,
    payload: financialServicePayload(
      await (_db.select(
        _db.financialServices,
      )..where((s) => s.id.equals(id))).getSingle(),
    ),
  );

  Future<void> _recordTier(String id, String op) async => _sync.record(
    entityType: SyncEntityType.feeTier,
    entityId: id,
    operationType: op,
    payload: feeTierPayload(
      await (_db.select(
        _db.feeTiers,
      )..where((t) => t.id.equals(id))).getSingle(),
    ),
  );
}
