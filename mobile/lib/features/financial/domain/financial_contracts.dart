import 'fees.dart';

/// Status of a future financial transaction. Day 6 records a transaction
/// only after the attendant confirms it in the provider's own app.
enum ConfirmationStatus { pending, confirmed, reversed }

/// Contract for the Day 6 financial transaction snapshot. Defined now so the
/// configuration and previews agree with it; **nothing is persisted on
/// Day 2** and there is no table for it yet.
///
/// Rules for Day 6:
/// - Snapshot the fee and collection mode at the time of the transaction
///   (configuration edits never change history).
/// - Post cash/wallet movements atomically with the confirmed transaction
///   and its outbox entry; reject insufficient cash or wallet funds.
/// - Corrections are explicit reversals, never edits.
/// - Principal is a transfer, never revenue; only the fee is income.
///   Provider fees are expenses.
/// - No account credentials, PINs or OTPs are ever stored; the provider
///   reference is optional and minimized.
class FinancialTransactionSnapshot {
  const FinancialTransactionSnapshot({
    required this.idempotencyId,
    required this.storeId,
    required this.deviceId,
    required this.serviceId,
    required this.serviceVersion,
    required this.direction,
    required this.collection,
    required this.principalCentavos,
    required this.feeCentavos,
    required this.status,
    required this.createdAtUtc,
    this.providerFeeCentavos,
    this.reference,
  });

  final String idempotencyId;
  final String storeId;
  final String deviceId;
  final String serviceId;
  final int serviceVersion;
  final FinancialDirection direction;
  final FeeCollection collection;
  final int principalCentavos;
  final int feeCentavos;
  final int? providerFeeCentavos;
  final String? reference;
  final ConfirmationStatus status;
  final int createdAtUtc;
}
