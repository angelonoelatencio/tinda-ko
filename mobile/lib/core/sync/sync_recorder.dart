import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../identity/local_identity.dart';
import 'outbox_writer.dart';

/// Records syncable mutations for the real store; does nothing for the
/// demo store (demo data must never reach a future server).
///
/// Call only inside the transaction that performs the business write.
class SyncRecorder {
  SyncRecorder(this._db, this._identity, {OutboxWriter? outbox})
    : _outbox = outbox ?? OutboxWriter();

  final AppDatabase _db;
  final LocalIdentity _identity;
  final OutboxWriter _outbox;

  bool get enabled => !_identity.isDemo;

  Future<void> record({
    required String entityType,
    required String entityId,
    required String operationType,
    required Map<String, Object?> payload,
  }) async {
    if (!enabled) return;
    await _outbox.enqueue(
      _db,
      storeId: _identity.storeId,
      deviceId: _identity.deviceId,
      entityType: entityType,
      entityId: entityId,
      operationType: operationType,
      payload: payload,
    );
  }

  /// True when a pending (not yet synced) operation references [entityId].
  /// Files such operations describe must be kept.
  Future<bool> hasPendingFor(String entityId) async {
    final row = await _db
        .customSelect(
          "SELECT 1 FROM sync_outbox WHERE entity_id = ? AND status = 'pending' "
          'LIMIT 1',
          variables: [Variable.withString(entityId)],
          readsFrom: {_db.syncOutbox},
        )
        .getSingleOrNull();
    return row != null;
  }
}
