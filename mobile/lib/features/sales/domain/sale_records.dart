import '../../catalog/domain/catalog_kinds.dart';
import 'sale_models.dart';

/// Result of posting a sale.
class SaleResult {
  const SaleResult({
    required this.saleId,
    required this.receiptNumber,
    required this.totalCentavos,
    this.changeCentavos,
    this.replayed = false,
  });

  final String saleId;
  final int receiptNumber;
  final int totalCentavos;
  final int? changeCentavos;

  /// True when the same checkout had already been posted (retry).
  final bool replayed;
}

/// Receipt number as printed: zero-padded to six digits.
String receiptLabel(int number) => number.toString().padLeft(6, '0');

/// A row of the sales history.
class SaleSummary {
  const SaleSummary({
    required this.id,
    required this.receiptNumber,
    required this.businessDate,
    required this.postedAtUtc,
    required this.totalCentavos,
    required this.method,
    required this.lineCount,
    required this.firstItem,
    required this.reversed,
    required this.refunds,
  });

  final String id;
  final int receiptNumber;
  final String businessDate;
  final int postedAtUtc;
  final int totalCentavos;
  final PaymentMethod method;
  final int lineCount;
  final String firstItem;
  final bool reversed;

  /// Deposit refunds still in effect.
  final int refunds;
}

/// History filter.
class SaleFilter {
  const SaleFilter({this.query = '', this.date, this.method});

  /// Receipt number or item name.
  final String query;

  /// `YYYY-MM-DD`, or null for all dates.
  final String? date;
  final PaymentMethod? method;
}

class SaleLineView {
  const SaleLineView({
    required this.id,
    required this.role,
    required this.parentLineId,
    required this.name,
    required this.kind,
    required this.quantity,
    required this.unitPriceCentavos,
    required this.amountCentavos,
    this.pricingMode,
    this.serviceQuantity,
    this.containerLabel,
    this.depositRateCentavos = 0,
    this.containersRequired = 0,
    this.emptiesAccepted = 0,
    this.containersCharged = 0,
    this.depositCentavos = 0,
    this.refundableContainers = 0,
    this.costKnownCentavos = 0,
    this.costUnknownQuantity = 0,
    this.costRecorded = false,
  });

  final String id;

  /// `item` or `addon`.
  final String role;
  final String? parentLineId;
  final String name;
  final SellableKind kind;
  final int quantity;
  final int unitPriceCentavos;
  final int amountCentavos;
  final String? pricingMode;
  final int? serviceQuantity;
  final String? containerLabel;
  final int depositRateCentavos;
  final int containersRequired;
  final int emptiesAccepted;
  final int containersCharged;
  final int depositCentavos;

  /// Charged bottles not yet refunded.
  final int refundableContainers;
  final int costKnownCentavos;
  final int costUnknownQuantity;
  final bool costRecorded;

  bool get isAddon => role == 'addon';
}

class SalePaymentView {
  const SalePaymentView({
    required this.kind,
    required this.method,
    required this.netCentavos,
    required this.postedAtUtc,
    this.tenderedCentavos,
    this.changeCentavos,
    this.reference,
  });

  /// `sale`, `deposit_refund`, `sale_reversal` or `refund_reversal`.
  final String kind;
  final PaymentMethod method;
  final int netCentavos;
  final int postedAtUtc;
  final int? tenderedCentavos;
  final int? changeCentavos;
  final String? reference;
}

class RefundView {
  const RefundView({
    required this.id,
    required this.saleLineId,
    required this.lineName,
    required this.containers,
    required this.amountCentavos,
    required this.method,
    required this.businessDate,
    required this.postedAtUtc,
    required this.reversed,
  });

  final String id;
  final String saleLineId;
  final String lineName;
  final int containers;
  final int amountCentavos;
  final PaymentMethod method;
  final String businessDate;
  final int postedAtUtc;
  final bool reversed;
}

class ReversalView {
  const ReversalView({
    required this.reason,
    required this.businessDate,
    required this.postedAtUtc,
    required this.totalCentavos,
  });
  final String reason;
  final String businessDate;
  final int postedAtUtc;
  final int totalCentavos;
}

/// Everything about one sale, from its immutable snapshots.
class SaleDetail {
  const SaleDetail({
    required this.id,
    required this.receiptNumber,
    required this.businessDate,
    required this.postedAtUtc,
    required this.merchandiseCentavos,
    required this.serviceCentavos,
    required this.chargeCentavos,
    required this.depositCentavos,
    required this.totalCentavos,
    required this.method,
    required this.costKnownCentavos,
    required this.costIncomplete,
    required this.lines,
    required this.payments,
    required this.refunds,
    this.reversal,
  });

  final String id;
  final int receiptNumber;
  final String businessDate;
  final int postedAtUtc;
  final int merchandiseCentavos;
  final int serviceCentavos;
  final int chargeCentavos;
  final int depositCentavos;
  final int totalCentavos;
  final PaymentMethod method;
  final int costKnownCentavos;
  final bool costIncomplete;
  final List<SaleLineView> lines;
  final List<SalePaymentView> payments;
  final List<RefundView> refunds;
  final ReversalView? reversal;

  int get revenueCentavos =>
      merchandiseCentavos + serviceCentavos + chargeCentavos;
  bool get reversed => reversal != null;
  bool get hasActiveRefunds => refunds.any((r) => !r.reversed);
  int get refundableContainers =>
      lines.fold(0, (s, l) => s + l.refundableContainers);

  SalePaymentView? get salePayment =>
      payments.where((p) => p.kind == 'sale').firstOrNull;
}

/// Totals of one business day. Sales revenue excludes deposits; a reversal
/// counts on the day it was made (the original day stays as it was).
class DailyTotals {
  const DailyTotals({
    required this.date,
    this.saleCount = 0,
    this.reversalCount = 0,
    this.refundCount = 0,
    this.merchandiseCentavos = 0,
    this.serviceCentavos = 0,
    this.chargeCentavos = 0,
    this.reversedRevenueCentavos = 0,
    this.depositsCollectedCentavos = 0,
    this.depositsRefundedCentavos = 0,
    this.depositsReversedCentavos = 0,
    this.cashTenderedCentavos = 0,
    this.cashChangeCentavos = 0,
    this.cashNetCentavos = 0,
    this.gcashNetCentavos = 0,
  });

  final String date;
  final int saleCount;
  final int reversalCount;
  final int refundCount;
  final int merchandiseCentavos;
  final int serviceCentavos;
  final int chargeCentavos;

  /// Revenue of sales reversed on this day (whatever day they were sold).
  final int reversedRevenueCentavos;
  final int depositsCollectedCentavos;
  final int depositsRefundedCentavos;

  /// Deposits undone by reversals on this day (net of refund reversals).
  final int depositsReversedCentavos;
  final int cashTenderedCentavos;
  final int cashChangeCentavos;

  /// Cash kept: sales minus refunds and reversals paid out in cash.
  final int cashNetCentavos;
  final int gcashNetCentavos;

  int get grossRevenueCentavos =>
      merchandiseCentavos + serviceCentavos + chargeCentavos;
  int get netRevenueCentavos => grossRevenueCentavos - reversedRevenueCentavos;

  /// Change in what the store owes customers for bottles.
  int get netDepositLiabilityCentavos =>
      depositsCollectedCentavos -
      depositsRefundedCentavos -
      depositsReversedCentavos;
}
