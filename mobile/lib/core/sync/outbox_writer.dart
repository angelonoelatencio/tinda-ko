import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// Entity types that may be synchronized in the future.
abstract final class SyncEntityType {
  static const product = 'product';
  static const productVariant = 'product_variant';
}

/// Operation types recorded in the outbox.
abstract final class SyncOperationType {
  static const create = 'create';
  static const update = 'update';
  static const delete = 'delete';
}

/// Day 1 has no transport, so every entry stays `pending`.
abstract final class OutboxStatus {
  static const pending = 'pending';
}

/// Appends an operation to the local outbox.
///
/// Must be called inside the same Drift transaction as the business write so
/// both commit or both roll back. This class never contacts a server.
class OutboxWriter {
  OutboxWriter({Uuid? uuid, DateTime Function()? clock})
    : _uuid = uuid ?? const Uuid(),
      _clock = clock ?? DateTime.now;

  final Uuid _uuid;
  final DateTime Function() _clock;

  /// Payload schema version for the JSON written by this app version.
  static const payloadVersion = 1;

  Future<void> enqueue(
    AppDatabase db, {
    required String storeId,
    required String deviceId,
    required String entityType,
    required String entityId,
    required String operationType,
    required Map<String, Object?> payload,
  }) async {
    await db
        .into(db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            operationId: _uuid.v4(),
            storeId: storeId,
            deviceId: deviceId,
            entityType: entityType,
            entityId: entityId,
            operationType: operationType,
            payloadJson: jsonEncode(payload),
            payloadVersion: payloadVersion,
            createdAtUtc: _clock().toUtc().millisecondsSinceEpoch,
          ),
        );
  }
}
