import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// Entity types that may be synchronized in the future.
abstract final class SyncEntityType {
  static const store = 'store';
  static const category = 'category';
  static const product = 'product';
  static const productVariant = 'product_variant';

  /// Photo metadata only; the image bytes are never put in the outbox.
  static const productPhoto = 'product_photo';

  // v3 catalog configuration.
  static const unitDefinition = 'unit_definition';
  static const servicePricing = 'service_pricing';
  static const addonLink = 'addon_link';
  static const depositRule = 'deposit_rule';
  static const favorite = 'favorite';
  static const financialService = 'financial_service';
  static const feeTier = 'fee_tier';

  // v5 inventory (payload v4). Cached balances are derived and never synced.
  static const inventoryItem = 'inventory_item';
  static const inventoryVariantMap = 'inventory_variant_map';
  static const inventoryContainerLink = 'inventory_container_link';
  static const inventorySupplyLink = 'inventory_supply_link';

  /// Posted, immutable; recorded before its movements.
  static const inventoryDocument = 'inventory_document';
  static const inventoryMovement = 'inventory_movement';

  // v6 point of sale (payload v5). Recorded in dependency order inside the
  // posting transaction: inventory document and movements, then the sale
  // (or refund/reversal), its lines, deposit events and payments. Drafts
  // are local working state and never synced.
  static const sale = 'sale';
  static const saleLine = 'sale_line';
  static const depositRefund = 'deposit_refund';
  static const saleReversal = 'sale_reversal';
  static const salePayment = 'sale_payment';
  static const depositEvent = 'deposit_event';

  // v7 (Day 4.1, payload v6): compensating returns and opening deposits.
  static const saleReturn = 'sale_return';
  static const saleReturnLine = 'sale_return_line';
  static const depositOpeningBatch = 'deposit_opening_batch';
  static const depositOpeningCohort = 'deposit_opening_cohort';
  static const depositOpeningEvent = 'deposit_opening_event';

  // v8 (Day 5, payload v7): palista. Dependency order inside one posting:
  // customer (create/update), then the sale (if any), the debt event, its
  // obligation, the repayment, allocations and repayment refunds.
  static const customer = 'customer';
  static const customerDebtEvent = 'customer_debt_event';
  static const customerDebtObligation = 'customer_debt_obligation';
  static const customerRepayment = 'customer_repayment';
  static const customerDebtAllocation = 'customer_debt_allocation';
  static const customerRepaymentRefund = 'customer_repayment_refund';
}

/// Operation types recorded in the outbox.
abstract final class SyncOperationType {
  static const create = 'create';
  static const update = 'update';

  /// Tombstone: the payload carries identity, version and deletedAtUtc.
  static const delete = 'delete';
}

/// There is no transport yet, so every entry stays `pending`.
abstract final class OutboxStatus {
  static const pending = 'pending';
}

/// Appends an operation to the local outbox.
///
/// Must be called inside the same Drift transaction as the business write so
/// both commit or both roll back. Each entry gets the next [sequence]
/// number; callers enqueue in dependency order (category → product →
/// variant → photo). This class never contacts a server.
class OutboxWriter {
  OutboxWriter({Uuid? uuid, DateTime Function()? clock})
    : _uuid = uuid ?? const Uuid(),
      _clock = clock ?? DateTime.now;

  final Uuid _uuid;
  final DateTime Function() _clock;

  /// Payload schema version for the JSON written by this app version.
  /// v1: Day 1 product/variant payloads. v2 adds category, store, photo and
  /// variant cost fields; v3 adds product kind/stock policy/charge class and
  /// the v3 catalog entities; v4 adds the inventory entity types (rows as
  /// Drift JSON, camelCase); v5 adds the point-of-sale entity types and the
  /// `sale` and `deposit_refund` inventory document types; v6 (Day 4.1) adds
  /// sale returns, opening deposits, the `sale_return` document type, payment
  /// kind `sale_return`, deposit event kind `sale_returned` and the
  /// `returnId` field of payments and deposit events; v7 (Day 5) adds the
  /// palista entity types, sale fields `customerId`/`creditCentavos` and
  /// method `credit`, and the cancellation breakdown fields of reversals
  /// and returns. Earlier fields keep
  /// their meaning, and pending entries keep the version they were written
  /// with (never rewritten).
  static const payloadVersion = 7;

  Future<void> enqueue(
    AppDatabase db, {
    required String storeId,
    required String deviceId,
    required String entityType,
    required String entityId,
    required String operationType,
    required Map<String, Object?> payload,
  }) async {
    final next = await db
        .customSelect(
          'SELECT COALESCE(MAX(sequence), 0) + 1 AS next FROM sync_outbox',
          readsFrom: {db.syncOutbox},
        )
        .getSingle();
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
            sequence: Value(next.read<int>('next')),
          ),
        );
  }
}
