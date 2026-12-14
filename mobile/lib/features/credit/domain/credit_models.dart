import '../../sales/domain/payment.dart';
import '../../sales/domain/sale_models.dart';

/// Why a customer or credit action was refused. Nothing is written when any
/// of these is thrown.
enum CreditError {
  nameRequired,
  textTooLong,
  invalidAmount,
  amountTooLarge,
  invalidLimit,
  invalidTerm,
  invalidDate,
  notFound,

  /// The customer is archived: reactivate first.
  customerArchived,

  /// Archive needs a zero balance.
  balanceNotZero,

  /// This customer's opening debt was already entered.
  openingExists,

  /// Credit checkout: the financed amount must be more than zero (paid in
  /// full → use Cash or GCash).
  nothingToCredit,

  /// Bottle deposits must be paid now, in the initial payment.
  depositMustBePaid,

  /// The new debt would go over the customer's credit limit.
  creditLimitExceeded,

  /// More than the customer owes (no overpayment, no wallet).
  exceedsBalance,

  /// The allocation preview changed: show it again.
  previewChanged,

  /// Cash received is less than the amount applied.
  paymentInsufficient,
  gcashNotConfirmed,
  confirmationRequired,
  reasonRequired,

  /// Undo is refused: a sale this repayment paid for was cancelled.
  obligationCancelled,

  /// Undo is refused: part of this repayment was already refunded.
  repaymentRefunded,
  alreadyUndone,

  /// Credit-sale cancellation is refused while a downward correction is
  /// still applied to the sale: undo the correction first.
  noncashBlocksCancel,

  /// The same operation ID was used for different content.
  operationConflict,
}

class CreditException implements Exception {
  const CreditException(this.code);
  final CreditError code;

  @override
  String toString() => 'CreditException(${code.name})';
}

/// Field limits (privacy: keep personal data short and optional).
abstract final class CustomerLimits {
  static const maxName = 80;
  static const maxAlias = 60;
  static const maxPhone = 20;
  static const maxNotes = 200;
  static const maxReason = 200;
  static const maxTermDays = 365;
}

/// Kinds of debt events (signed; never zero).
enum DebtEventKind {
  /// + financed part of a sale.
  saleCredit('sale_credit'),

  /// + debt carried over from the handwritten palista.
  opening('opening'),

  /// + owner correction (a new obligation, not a sale).
  correctionUp('correction_up'),

  /// − owner correction (noncash reduction, allocated FIFO).
  correctionDown('correction_down'),

  /// + undo of a downward correction.
  correctionUndo('correction_undo'),

  /// − money received.
  repayment('repayment'),

  /// + undo of a repayment (money given back).
  repaymentUndo('repayment_undo'),

  /// − remaining debt of a cancelled (reversed/returned) credit sale.
  saleCancel('sale_cancel');

  const DebtEventKind(this.code);
  final String code;

  static DebtEventKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);

  bool get increases => switch (this) {
    saleCredit ||
    opening ||
    correctionUp ||
    correctionUndo ||
    repaymentUndo => true,
    _ => false,
  };
}

/// Kinds of obligations (what created the debt).
enum ObligationKind {
  sale('sale'),
  opening('opening'),
  correction('correction');

  const ObligationKind(this.code);
  final String code;

  static ObligationKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}

/// An obligation with what is still owed on it, as allocation input.
class OpenObligation {
  const OpenObligation({
    required this.id,
    required this.businessDate,
    required this.sequence,
    required this.outstandingCentavos,
  });

  final String id;
  final String businessDate;
  final int sequence;
  final int outstandingCentavos;
}

/// One part of a reduction applied to one obligation.
class Allocation {
  const Allocation(this.obligationId, this.amountCentavos);
  final String obligationId;
  final int amountCentavos;

  @override
  bool operator ==(Object other) =>
      other is Allocation &&
      other.obligationId == obligationId &&
      other.amountCentavos == amountCentavos;

  @override
  int get hashCode => Object.hash(obligationId, amountCentavos);

  @override
  String toString() => 'Allocation($obligationId, $amountCentavos)';
}

/// Pure money rules of the palista.
abstract final class CreditMath {
  /// Spreads [amountCentavos] over [open] oldest first (business date, then
  /// sequence). Refuses zero/negative amounts and anything above the total
  /// outstanding: there is no overpayment or customer wallet.
  static List<Allocation> fifo(List<OpenObligation> open, int amountCentavos) {
    if (amountCentavos <= 0) {
      throw const CreditException(CreditError.invalidAmount);
    }
    final sorted = [...open.where((o) => o.outstandingCentavos > 0)]
      ..sort((a, b) {
        final d = a.businessDate.compareTo(b.businessDate);
        return d != 0 ? d : a.sequence.compareTo(b.sequence);
      });
    final total = sorted.fold(0, (s, o) => s + o.outstandingCentavos);
    if (amountCentavos > total) {
      throw const CreditException(CreditError.exceedsBalance);
    }
    final out = <Allocation>[];
    var left = amountCentavos;
    for (final o in sorted) {
      if (left == 0) break;
      final take = o.outstandingCentavos < left ? o.outstandingCentavos : left;
      out.add(Allocation(o.id, take));
      left -= take;
    }
    return out;
  }

  /// True when [newCreditCentavos] may be added to [balanceCentavos] under
  /// [limitCentavos] (null = unlimited, 0 = no new credit; equality ok).
  static bool withinLimit(
    int balanceCentavos,
    int newCreditCentavos,
    int? limitCentavos,
  ) {
    if (limitCentavos == null) return true;
    return balanceCentavos + newCreditCentavos <= limitCentavos;
  }

  /// The cancellation equation of a credit sale: total = paid at checkout +
  /// repayments allocated + noncash reductions + still owed.
  static bool cancellationBalanced({
    required int totalCentavos,
    required int paidCentavos,
    required int repaidCentavos,
    required int noncashCentavos,
    required int outstandingCentavos,
  }) =>
      paidCentavos >= 0 &&
      repaidCentavos >= 0 &&
      noncashCentavos >= 0 &&
      outstandingCentavos >= 0 &&
      totalCentavos ==
          paidCentavos + repaidCentavos + noncashCentavos + outstandingCentavos;

  /// `YYYY-MM-DD` [days] after [date] (calendar days, Manila dates).
  static String addDays(String date, int days) {
    final d = DateTime.utc(
      int.parse(date.substring(0, 4)),
      int.parse(date.substring(5, 7)),
      int.parse(date.substring(8, 10)),
    ).add(Duration(days: days));
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-'
        '${two(d.day)}';
  }

  static final _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// A real calendar date `YYYY-MM-DD`.
  static bool validDate(String? date) {
    if (date == null || !_date.hasMatch(date)) return false;
    final y = int.parse(date.substring(0, 4));
    final m = int.parse(date.substring(5, 7));
    final d = int.parse(date.substring(8, 10));
    final dt = DateTime.utc(y, m, d);
    return dt.year == y && dt.month == m && dt.day == d;
  }
}

/// The money handed over as an initial payment or a repayment: one tender,
/// [appliedCentavos] kept by the store.
class SettledApplied {
  const SettledApplied({
    required this.method,
    required this.appliedCentavos,
    this.tenderedCentavos,
    this.changeCentavos,
    this.reference,
  });

  final PaymentMethod method;
  final int appliedCentavos;
  final int? tenderedCentavos;
  final int? changeCentavos;
  final String? reference;

  /// Validates [input] for [appliedCentavos] (> 0). Cash: received ≥
  /// applied, change = received − applied. GCash: confirmed, exact.
  static SettledApplied settle(int appliedCentavos, PaymentInput input) {
    if (appliedCentavos <= 0) {
      throw const CreditException(CreditError.invalidAmount);
    }
    if (appliedCentavos > SaleLimits.maxTotalCentavos) {
      throw const CreditException(CreditError.amountTooLarge);
    }
    switch (input) {
      case CashInput(:final tenderedCentavos):
        if (tenderedCentavos > SaleLimits.maxTotalCentavos) {
          throw const CreditException(CreditError.amountTooLarge);
        }
        if (tenderedCentavos < appliedCentavos) {
          throw const CreditException(CreditError.paymentInsufficient);
        }
        return SettledApplied(
          method: PaymentMethod.cash,
          appliedCentavos: appliedCentavos,
          tenderedCentavos: tenderedCentavos,
          changeCentavos: tenderedCentavos - appliedCentavos,
        );
      case GcashInput(:final confirmed, :final reference):
        if (!confirmed) {
          throw const CreditException(CreditError.gcashNotConfirmed);
        }
        final ref = SettledPayment.cleanReference(reference);
        if (ref != null && ref.length > SettledPayment.maxReferenceLength) {
          throw const CreditException(CreditError.textTooLong);
        }
        return SettledApplied(
          method: PaymentMethod.gcash,
          appliedCentavos: appliedCentavos,
          reference: ref,
        );
    }
  }
}

/// "Ilista / Utang" at checkout: who owes, and what was paid now.
class CreditInput {
  const CreditInput({
    required this.customerId,
    this.paidCentavos = 0,
    this.payment,
    this.dueDate,
  });

  final String customerId;

  /// Initial payment kept by the store (0 = nothing paid now).
  final int paidCentavos;

  /// The tender of the initial payment; required when [paidCentavos] > 0.
  final PaymentInput? payment;

  /// Optional Manila due date `YYYY-MM-DD`.
  final String? dueDate;

  Map<String, Object?> toJson() => {
    'c': customerId,
    'a': paidCentavos,
    'p': payment?.toJson(),
    'd': dueDate,
  };
}

/// Settlement of a sale, derived from the ledger (never stored).
enum SaleSettlement {
  /// Paid in full at the counter (no credit).
  paid,

  /// Credit sale, nothing collected on the debt yet.
  credit,

  /// Credit sale, part of the debt collected or reduced.
  partlyPaid,

  /// Credit sale, debt fully settled.
  settled,
}
