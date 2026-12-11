import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../products/domain/pricing.dart' show maxCentavos;
import '../domain/deposits.dart';
import 'catalog_payloads.dart';

/// Bottle deposit rules: at most one active rule per variant. Configuration
/// only; no liability, refund or container stock is recorded on Day 2.
class DepositRepository {
  DepositRepository(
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

  static DepositRule toRule(DepositRuleRow r) => DepositRule(
    id: r.id,
    variantId: r.variantId,
    containerLabel: r.containerLabel,
    depositCentavos: r.depositCentavos,
    containersPerUnit: r.containersPerUnit,
    active: r.active,
    version: r.version,
  );

  SimpleSelectStatement<$DepositRulesTable, DepositRuleRow> _forVariants(
    Iterable<String> variantIds,
  ) => _db.select(_db.depositRules)
    ..where(
      (d) =>
          d.storeId.equals(_identity.storeId) &
          d.variantId.isIn(variantIds) &
          d.deletedAtUtc.isNull(),
    );

  /// Active rules of the given variants, keyed by variant ID.
  Stream<Map<String, DepositRule>> watchForVariants(List<String> variantIds) =>
      variantIds.isEmpty
      ? Stream.value(const {})
      : _forVariants(variantIds)
            .watch()
            .map((rows) => {for (final r in rows) r.variantId: toRule(r)});

  static void _validate(DepositRule rule) {
    if (rule.containerLabel.trim().isEmpty ||
        rule.containerLabel.trim().length > 60) {
      throw const DepositException(DepositError.blankLabel);
    }
    if (rule.depositCentavos <= 0 || rule.depositCentavos > maxCentavos) {
      throw const DepositException(DepositError.invalidAmount);
    }
    if (rule.containersPerUnit <= 0 ||
        rule.containersPerUnit > DepositRule.maxContainersPerUnit) {
      throw const DepositException(DepositError.invalidContainers);
    }
  }

  /// Creates the rule for [rule.variantId], or updates the existing one
  /// (with [expectedVersion]). Returns the rule ID.
  Future<String> save(
    DepositRule rule, {
    int? expectedVersion,
  }) => _lock.run(() async {
    _validate(rule);
    final label = rule.containerLabel.trim();
    final now = _now();
    return _db.transaction(() async {
      final variant = await _db
          .customSelect(
            'SELECT 1 FROM product_variants WHERE id = ? AND store_id = ? '
            'AND deleted_at_utc IS NULL',
            variables: [
              Variable.withString(rule.variantId),
              Variable.withString(_identity.storeId),
            ],
          )
          .getSingleOrNull();
      if (variant == null) throw const DepositException(DepositError.notFound);
      final existing = await _forVariants([rule.variantId]).getSingleOrNull();
      if (existing == null) {
        if (expectedVersion != null) {
          throw const DepositException(DepositError.staleVersion);
        }
        final id = _uuid.v4();
        await _db
            .into(_db.depositRules)
            .insert(
              DepositRulesCompanion.insert(
                id: id,
                storeId: _identity.storeId,
                variantId: rule.variantId,
                containerLabel: label,
                depositCentavos: rule.depositCentavos,
                containersPerUnit: rule.containersPerUnit,
                active: Value(rule.active),
                createdAtUtc: now,
                updatedAtUtc: now,
                version: 1,
              ),
            );
        await _record(id, SyncOperationType.create);
        return id;
      }
      if (existing.version != expectedVersion) {
        throw const DepositException(DepositError.staleVersion);
      }
      final unchanged =
          existing.containerLabel == label &&
          existing.depositCentavos == rule.depositCentavos &&
          existing.containersPerUnit == rule.containersPerUnit &&
          existing.active == rule.active;
      if (unchanged) return existing.id;
      await (_db.update(_db.depositRules)..where(
            (d) =>
                d.id.equals(existing.id) & d.version.equals(existing.version),
          ))
          .write(
            DepositRulesCompanion(
              containerLabel: Value(label),
              depositCentavos: Value(rule.depositCentavos),
              containersPerUnit: Value(rule.containersPerUnit),
              active: Value(rule.active),
              updatedAtUtc: Value(now),
              version: Value(existing.version + 1),
            ),
          );
      await _record(existing.id, SyncOperationType.update);
      return existing.id;
    });
  });

  Future<void> delete(String id, {required int expectedVersion}) => _lock.run(
    () => _db.transaction(() async {
      final row =
          await (_db.select(_db.depositRules)..where(
                (d) =>
                    d.id.equals(id) &
                    d.storeId.equals(_identity.storeId) &
                    d.deletedAtUtc.isNull(),
              ))
              .getSingleOrNull();
      if (row == null) throw const DepositException(DepositError.notFound);
      if (row.version != expectedVersion) {
        throw const DepositException(DepositError.staleVersion);
      }
      final now = _now();
      await (_db.update(_db.depositRules)..where((d) => d.id.equals(id))).write(
        DepositRulesCompanion(
          deletedAtUtc: Value(now),
          updatedAtUtc: Value(now),
          version: Value(expectedVersion + 1),
        ),
      );
      await _record(id, SyncOperationType.delete);
    }),
  );

  Future<void> _record(String id, String op) async => _sync.record(
    entityType: SyncEntityType.depositRule,
    entityId: id,
    operationType: op,
    payload: depositPayload(
      await (_db.select(
        _db.depositRules,
      )..where((d) => d.id.equals(id))).getSingle(),
    ),
  );
}
