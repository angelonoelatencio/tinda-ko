import '../../catalog/domain/catalog_kinds.dart';
import '../../credit/domain/credit_models.dart';
import 'sale_models.dart';

export '../../credit/domain/credit_models.dart' show SaleSettlement;

/// Result of posting a sale.
class SaleResult {
  const SaleResult({
    required this.saleId,
    required this.receiptNumber,
    required this.totalCentavos,
    this.changeCentavos,
    this.replayed = false,
    this.creditCentavos = 0,
  });

  final String saleId;
  final int receiptNumber;
  final int totalCentavos;
  final int? changeCentavos;

  /// Financed part of a credit sale (Day 5); 0 for a paid sale.
  final int creditCentavos;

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
    this.returned = false,
    this.creditCentavos = 0,
    this.outstandingCentavos = 0,
    this.customerName,
  });

  final String id;
  final int receiptNumber;
  final String businessDate;
  final int postedAtUtc;
  final int totalCentavos;

  /// Method of the money taken at checkout; null for a credit sale with
  /// nothing paid at once (Day 5).
  final PaymentMethod? method;

  /// Day 5: financed part, what is still owed on it, and who owes it.
  final int creditCentavos;
  final int outstandingCentavos;
  final String? customerName;

  SaleSettlement get settlement => settlementOf(
    creditCentavos: creditCentavos,
    outstandingCentavos: outstandingCentavos,
  );
  final int lineCount;
  final String firstItem;
  final bool reversed;

  /// Compensating return posted (Day 4.1).
  final bool returned;

  /// Deposit refunds still in effect.
  final int refunds;
}

/// Settlement of a sale, derived from its debt obligation.
SaleSettlement settlementOf({
  required int creditCentavos,
  required int outstandingCentavos,
}) {
  if (creditCentavos == 0) return SaleSettlement.paid;
  if (outstandingCentavos == creditCentavos) return SaleSettlement.credit;
  if (outstandingCentavos == 0) return SaleSettlement.settled;
  return SaleSettlement.partlyPaid;
}

/// History filter.
class SaleFilter {
  const SaleFilter({
    this.query = '',
    this.date,
    this.method,
    this.creditOnly = false,
  });

  /// Receipt number or item name.
  final String query;

  /// `YYYY-MM-DD`, or null for all dates.
  final String? date;
  final PaymentMethod? method;

  /// Day 5: only credit sales ("Utang").
  final bool creditOnly;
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

/// A compensating return of the whole sale (Day 4.1).
class ReturnView {
  const ReturnView({
    required this.reason,
    required this.businessDate,
    required this.postedAtUtc,
    required this.totalCentavos,
    required this.method,
    required this.recoveredCostCentavos,
    required this.unrecoveredCostCentavos,
    required this.costIncomplete,
  });
  final String reason;
  final String businessDate;
  final int postedAtUtc;

  /// Money given back (the whole sale total, deposits included).
  final int totalCentavos;

  /// Method of the money paid back at checkout; null when nothing was paid.
  final PaymentMethod? method;
  final int recoveredCostCentavos;
  final int unrecoveredCostCentavos;
  final bool costIncomplete;
}

/// The debt side of a credit sale (Day 5).
class SaleCreditView {
  const SaleCreditView({
    required this.customerId,
    required this.customerName,
    required this.creditCentavos,
    required this.outstandingCentavos,
    this.dueDate,
    this.repaymentRefundCentavos = 0,
    this.cancelledCentavos = 0,
  });

  final String customerId;
  final String customerName;
  final int creditCentavos;
  final int outstandingCentavos;
  final String? dueDate;

  /// After a cancellation: repayment money given back, debt cancelled.
  final int repaymentRefundCentavos;
  final int cancelledCentavos;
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
    this.saleReturn,
    this.credit,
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

  /// Method of the money taken at checkout; null when nothing was paid.
  final PaymentMethod? method;

  /// Credit sale (Day 5).
  final SaleCreditView? credit;

  SaleSettlement get settlement => credit == null
      ? SaleSettlement.paid
      : settlementOf(
          creditCentavos: credit!.creditCentavos,
          outstandingCentavos: credit!.outstandingCentavos,
        );
  final int costKnownCentavos;
  final bool costIncomplete;
  final List<SaleLineView> lines;
  final List<SalePaymentView> payments;
  final List<RefundView> refunds;
  final ReversalView? reversal;
  final ReturnView? saleReturn;

  int get revenueCentavos =>
      merchandiseCentavos + serviceCentavos + chargeCentavos;
  bool get reversed => reversal != null;
  bool get returned => saleReturn != null;

  /// Reversed or returned: nothing more can be done to it.
  bool get cancelled => reversed || returned;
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
    this.returnCount = 0,
    this.returnedRevenueCentavos = 0,
    this.depositsReturnedCentavos = 0,
    this.returnRecoveredCostCentavos = 0,
    this.returnUnrecoveredCostCentavos = 0,
    this.returnCostIncomplete = false,
    this.openingRefundCount = 0,
    this.openingRefundCashCentavos = 0,
    this.openingRefundGcashCentavos = 0,
    this.openingAdjustmentCentavos = 0,
    this.saleDepositsOutstandingCentavos = 0,
    this.openingDepositsOutstandingCentavos = 0,
    this.creditSaleCount = 0,
    this.creditSalesRevenueCentavos = 0,
    this.creditIssuedCentavos = 0,
    this.openingDebtCentavos = 0,
    this.debtCorrectionCentavos = 0,
    this.creditCancelledCentavos = 0,
    this.collectionsCashCentavos = 0,
    this.collectionsGcashCentavos = 0,
    this.repaymentRefundCashCentavos = 0,
    this.repaymentRefundGcashCentavos = 0,
    this.receivablesOutstandingCentavos = 0,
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

  // Day 4.1: compensating returns on this day (whatever day sold).
  final int returnCount;
  final int returnedRevenueCentavos;

  /// Deposits cancelled by returns on this day (bottles not handed back).
  final int depositsReturnedCentavos;
  final int returnRecoveredCostCentavos;
  final int returnUnrecoveredCostCentavos;
  final bool returnCostIncomplete;

  // Day 4.1: opening (pre-app) bottle deposits on this day. Never revenue.
  final int openingRefundCount;

  /// Paid out for opening deposits, net of undone refunds (positive = out).
  final int openingRefundCashCentavos;
  final int openingRefundGcashCentavos;

  /// Signed change of opening liabilities by audited adjustments.
  final int openingAdjustmentCentavos;

  /// Still owed to customers at the end of this day.
  final int saleDepositsOutstandingCentavos;
  final int openingDepositsOutstandingCentavos;

  // Day 5: palista. Revenue of credit sales is already in the sales
  // totals (recognized once, at the sale); none of these are revenue.
  final int creditSaleCount;

  /// Revenue (excluding deposits) of this day's sales that were on credit.
  final int creditSalesRevenueCentavos;

  /// New debt from this day's credit sales (financed parts).
  final int creditIssuedCentavos;

  /// Opening debts recorded this day (not sales, not cash).
  final int openingDebtCentavos;

  /// Signed net of noncash corrections (and their undo) this day.
  final int debtCorrectionCentavos;

  /// Debt cancelled by credit sales reversed/returned this day.
  final int creditCancelledCentavos;

  /// Money received on debts this day, by method.
  final int collectionsCashCentavos;
  final int collectionsGcashCentavos;

  /// Repayment money given back this day (undo or sale cancellation).
  final int repaymentRefundCashCentavos;
  final int repaymentRefundGcashCentavos;

  /// What customers owe at the end of this day (separate from deposits).
  final int receivablesOutstandingCentavos;

  int get depositsOutstandingCentavos =>
      saleDepositsOutstandingCentavos + openingDepositsOutstandingCentavos;

  /// Net cash moved by this day's activity: sale payments (returns and
  /// refunds included; for credit sales only the initial payment) minus
  /// opening refunds, plus debt collections minus repayment refunds
  /// (Day 5). Not a drawer balance:
  /// opening cash and expenses are later scope.
  int get cashMovementCentavos =>
      cashNetCentavos -
      openingRefundCashCentavos +
      collectionsCashCentavos -
      repaymentRefundCashCentavos;
  int get gcashMovementCentavos =>
      gcashNetCentavos -
      openingRefundGcashCentavos +
      collectionsGcashCentavos -
      repaymentRefundGcashCentavos;

  int get grossRevenueCentavos =>
      merchandiseCentavos + serviceCentavos + chargeCentavos;
  int get netRevenueCentavos =>
      grossRevenueCentavos - reversedRevenueCentavos - returnedRevenueCentavos;

  /// Change in what the store owes customers for bottles.
  int get netDepositLiabilityCentavos =>
      depositsCollectedCentavos -
      depositsRefundedCentavos -
      depositsReversedCentavos -
      depositsReturnedCentavos;
}

/// What happens to the stock of one pool when a sale is returned (Day 4.1).
enum ReturnDisposition {
  /// Back on the shelf at its original cost ("Maibabalik sa Stock").
  restock('restock'),

  /// Damaged, used up or a supply ("Hindi na Maibabalik sa Stock").
  notRecoverable('not_recoverable');

  const ReturnDisposition(this.code);
  final String code;
}

/// One stock pool the sale took from, as offered for a return.
class ReturnStockItem {
  const ReturnStockItem({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.valueCentavos,
    required this.unknownQuantity,
    required this.canRestock,
    required this.dimension,
  });

  final String itemId;
  final String name;

  /// Base units the sale took (all its movements on this pool).
  final int quantity;
  final int valueCentavos;
  final int unknownQuantity;

  /// False for supplies and consumables: never put back.
  final bool canRestock;
  final String dimension;
}

/// Empty bottles accepted at the sale that go back to the customer.
class ReturnEmpties {
  const ReturnEmpties({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.onHand,
  });
  final String itemId;
  final String name;
  final int quantity;
  final int onHand;
  bool get enough => onHand >= quantity;
}

/// Why a sale cannot be returned now.
enum ReturnBlock {
  cancelled,
  activeRefunds,
  missingStock,
  notEnoughEmpties,

  /// Day 5: a downward debt correction is still applied to this credit
  /// sale; undo it first.
  noncashCredit,
}

/// The palista side of cancelling a credit sale (Day 5): what goes back
/// and what is simply cancelled. Unpaid debt is never refunded.
class CreditRefundPlan {
  const CreditRefundPlan({
    required this.customerId,
    required this.paidCentavos,
    required this.creditCentavos,
    required this.outstandingCentavos,
    required this.noncashCentavos,
    required this.repayments,
  });

  final String customerId;

  /// Paid at checkout: refunded with the sale's own method.
  final int paidCentavos;
  final int creditCentavos;

  /// Still owed: cancelled, not refunded.
  final int outstandingCentavos;
  final int noncashCentavos;

  /// Later repayments applied to this sale, refunded by their methods.
  final List<({PaymentMethod method, int amountCentavos, String businessDate})>
  repayments;

  int get repaidCentavos => repayments.fold(0, (s, r) => s + r.amountCentavos);

  /// Money given back in all, by method (cash, GCash).
  int refundFor(PaymentMethod m, String saleMethod) =>
      (saleMethod == m.code ? paidCentavos : 0) +
      repayments
          .where((r) => r.method == m)
          .fold(0, (s, r) => s + r.amountCentavos);
}

/// Everything the return drawer needs, read in one go (no writes).
class ReturnPlan {
  const ReturnPlan({
    required this.saleId,
    required this.receiptNumber,
    required this.totalCentavos,
    required this.depositCentavos,
    required this.paymentMethod,
    required this.stock,
    required this.empties,
    required this.exactReversalPossible,
    this.block,
    this.blockItem,
    this.credit,
  });

  final String saleId;
  final int receiptNumber;
  final int totalCentavos;
  final int depositCentavos;

  /// `cash`, `gcash`, or `credit` (credit sale with nothing paid at once).
  final String paymentMethod;

  /// Credit sale (Day 5): debt cancelled and refunds by source.
  final CreditRefundPlan? credit;
  final List<ReturnStockItem> stock;
  final List<ReturnEmpties> empties;

  /// The exact reversal (Bawiin) is still safe: offer it first.
  final bool exactReversalPossible;
  final ReturnBlock? block;
  final String? blockItem;

  /// Deposits or empties are involved: the seller must review them.
  bool get hasDeposits => depositCentavos > 0 || empties.isNotEmpty;
}
