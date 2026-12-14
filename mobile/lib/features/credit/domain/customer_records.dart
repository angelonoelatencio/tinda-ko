import '../../sales/domain/payment.dart';
import '../../sales/domain/sale_models.dart';
import 'credit_models.dart';

/// What the owner typed for a customer. Only [name] is required.
class CustomerInput {
  const CustomerInput({
    required this.name,
    this.alias,
    this.phone,
    this.notes,
    this.creditLimitCentavos,
    this.termDays,
  });

  final String name;
  final String? alias;
  final String? phone;
  final String? notes;

  /// null = no limit; 0 = no new credit.
  final int? creditLimitCentavos;

  /// Default days until a credit sale is due; null = no due date.
  final int? termDays;
}

/// List filter: "May Utang", "Bayad Na", "Lahat", "Naka-archive".
enum CustomerFilter { owing, paidUp, all, archived }

/// A row of the palista.
class CustomerSummary {
  const CustomerSummary({
    required this.id,
    required this.name,
    required this.balanceCentavos,
    required this.archived,
    this.alias,
    this.creditLimitCentavos,
    this.overdue = false,
  });

  final String id;
  final String name;
  final String? alias;
  final int balanceCentavos;
  final int? creditLimitCentavos;
  final bool archived;

  /// Something still owed past its due date (Manila today).
  final bool overdue;

  bool get overLimit =>
      creditLimitCentavos != null && balanceCentavos > creditLimitCentavos!;
}

/// Dashboard tile: what all customers owe.
class PalistaTotals {
  const PalistaTotals({required this.outstandingCentavos, required this.owing});
  final int outstandingCentavos;
  final int owing;
}

/// One obligation with what is still owed on it.
class ObligationView {
  const ObligationView({
    required this.id,
    required this.kind,
    required this.amountCentavos,
    required this.outstandingCentavos,
    required this.businessDate,
    this.saleId,
    this.receiptNumber,
    this.originalDate,
    this.dueDate,
    this.cancelled = false,
  });

  final String id;
  final ObligationKind kind;
  final int amountCentavos;
  final int outstandingCentavos;
  final String businessDate;
  final String? saleId;
  final int? receiptNumber;
  final String? originalDate;
  final String? dueDate;

  /// The credit sale was reversed or returned.
  final bool cancelled;

  bool overdueOn(String today) =>
      outstandingCentavos > 0 &&
      dueDate != null &&
      dueDate!.compareTo(today) < 0;
}

/// One line of the statement, with the running balance after it.
class StatementLine {
  const StatementLine({
    required this.eventId,
    required this.kind,
    required this.amountCentavos,
    required this.balanceAfterCentavos,
    required this.businessDate,
    required this.postedAtUtc,
    this.reason,
    this.receiptNumber,
    this.saleId,
    this.method,
    this.originalDate,
    this.undone = false,
    this.undoable = false,
    this.refundedCentavos = 0,
  });

  final String eventId;
  final DebtEventKind kind;
  final int amountCentavos;
  final int balanceAfterCentavos;
  final String businessDate;
  final int postedAtUtc;
  final String? reason;
  final int? receiptNumber;
  final String? saleId;

  /// Repayments: the actual money method.
  final PaymentMethod? method;
  final String? originalDate;

  /// A repayment or downward correction that was undone later.
  final bool undone;

  /// The owner may undo it now (no refund, no cancelled sale involved).
  final bool undoable;

  /// Repayments: money already given back by sale cancellations.
  final int refundedCentavos;
}

/// A customer's statement: opening balance before the period, the lines
/// in posting order, and the totals of the whole history.
class CustomerStatement {
  const CustomerStatement({
    required this.balanceBeforeCentavos,
    required this.lines,
    required this.obligations,
    required this.totals,
  });

  final int balanceBeforeCentavos;
  final List<StatementLine> lines;

  /// Obligations with something still owed, oldest first.
  final List<ObligationView> obligations;
  final StatementTotals totals;
}

class StatementTotals {
  const StatementTotals({
    this.creditCentavos = 0,
    this.openingCentavos = 0,
    this.repaidCentavos = 0,
    this.refundedCentavos = 0,
    this.correctionsCentavos = 0,
    this.cancelledCentavos = 0,
  });

  /// Bought on credit (financed part of sales).
  final int creditCentavos;
  final int openingCentavos;

  /// Money received on the debt (undone payments excluded).
  final int repaidCentavos;

  /// Repayment money given back by sale cancellations.
  final int refundedCentavos;

  /// Signed net of corrections (undone ones excluded).
  final int correctionsCentavos;

  /// Debt cancelled by reversed/returned credit sales.
  final int cancelledCentavos;
}

/// The customer and their statement.
class CustomerDetail {
  const CustomerDetail({
    required this.id,
    required this.name,
    required this.balanceCentavos,
    required this.archived,
    required this.version,
    required this.hasOpening,
    this.alias,
    this.phone,
    this.notes,
    this.creditLimitCentavos,
    this.termDays,
  });

  final String id;
  final String name;
  final String? alias;
  final String? phone;
  final String? notes;
  final int? creditLimitCentavos;
  final int? termDays;
  final int balanceCentavos;
  final bool archived;
  final int version;
  final bool hasOpening;

  bool get overLimit =>
      creditLimitCentavos != null && balanceCentavos > creditLimitCentavos!;

  CustomerInput get input => CustomerInput(
    name: name,
    alias: alias,
    phone: phone,
    notes: notes,
    creditLimitCentavos: creditLimitCentavos,
    termDays: termDays,
  );
}

/// One allocation of a preview, with what it pays.
class AllocationView {
  const AllocationView({
    required this.obligation,
    required this.amountCentavos,
  });
  final ObligationView obligation;
  final int amountCentavos;
}

/// What a repayment or downward correction would do (no writes).
class ReductionPreview {
  const ReductionPreview({
    required this.balanceCentavos,
    required this.amountCentavos,
    required this.allocations,
  });

  final int balanceCentavos;
  final int amountCentavos;
  final List<AllocationView> allocations;

  int get balanceAfterCentavos => balanceCentavos - amountCentavos;

  List<Allocation> get plain => [
    for (final a in allocations) Allocation(a.obligation.id, a.amountCentavos),
  ];
}

/// "Panimulang Utang": debt from the handwritten palista.
class OpeningDebtCommand {
  const OpeningDebtCommand({
    required this.operationId,
    required this.customerId,
    required this.amountCentavos,
    required this.confirmed,
    this.originalDate,
    this.note,
  });

  final String operationId;
  final String customerId;
  final int amountCentavos;

  /// The owner checked it against the old notebook.
  final bool confirmed;
  final String? originalDate;
  final String? note;

  Object? get payload => {
    'c': customerId,
    'a': amountCentavos,
    'd': originalDate,
    'n': note?.trim(),
  };
}

/// "Magbayad ng Utang".
class RepaymentCommand {
  const RepaymentCommand({
    required this.operationId,
    required this.customerId,
    required this.amountCentavos,
    required this.payment,
    required this.expected,
  });

  final String operationId;
  final String customerId;

  /// Applied to the debt (cash change is on top).
  final int amountCentavos;
  final PaymentInput payment;

  /// The allocation the attendant saw; a different one is refused.
  final List<Allocation> expected;

  Object? get payload => {
    'c': customerId,
    'a': amountCentavos,
    'p': payment.toJson(),
    'x': [
      for (final a in expected) [a.obligationId, a.amountCentavos],
    ],
  };
}

/// "Itama ang Utang" (owner): up = new obligation, down = noncash
/// reduction allocated FIFO.
class CorrectionCommand {
  const CorrectionCommand({
    required this.operationId,
    required this.customerId,
    required this.amountCentavos,
    required this.increase,
    required this.reason,
    this.expected = const [],
  });

  final String operationId;
  final String customerId;
  final int amountCentavos;
  final bool increase;
  final String reason;

  /// Downward only: the allocation the owner saw.
  final List<Allocation> expected;

  Object? get payload => {
    'c': customerId,
    'a': amountCentavos,
    'u': increase,
    'r': reason.trim(),
    'x': [
      for (final a in expected) [a.obligationId, a.amountCentavos],
    ],
  };
}

/// Undo a repayment (money back by its method) or a downward correction.
class DebtUndoCommand {
  const DebtUndoCommand({
    required this.operationId,
    required this.eventId,
    required this.reason,
    this.moneyReturned = false,
  });

  final String operationId;

  /// The repayment or downward-correction event.
  final String eventId;
  final String reason;

  /// Repayments: the money was physically given back.
  final bool moneyReturned;

  Object? get payload => {'e': eventId, 'r': reason.trim()};
}

/// Result of a repayment (receipt summary, not a BIR invoice).
class RepaymentResult {
  const RepaymentResult({
    required this.repaymentId,
    required this.amountCentavos,
    required this.method,
    required this.balanceAfterCentavos,
    this.changeCentavos,
    this.replayed = false,
  });

  final String repaymentId;
  final int amountCentavos;
  final PaymentMethod method;
  final int balanceAfterCentavos;
  final int? changeCentavos;
  final bool replayed;
}
