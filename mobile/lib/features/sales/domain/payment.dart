import 'sale_models.dart';

/// What the attendant entered on the payment screen.
sealed class PaymentInput {
  const PaymentInput();
  PaymentMethod get method;
  Map<String, Object?> toJson();
}

/// Cash handed over by the customer.
class CashInput extends PaymentInput {
  const CashInput(this.tenderedCentavos);
  final int tenderedCentavos;

  @override
  PaymentMethod get method => PaymentMethod.cash;

  @override
  Map<String, Object?> toJson() => {'m': 'cash', 't': tenderedCentavos};
}

/// A GCash transfer the customer made to the store's own GCash, which the
/// attendant checked on their own phone. The app does not contact GCash and
/// cannot verify it; [confirmed] records the attendant's confirmation.
class GcashInput extends PaymentInput {
  const GcashInput({required this.confirmed, this.reference});
  final bool confirmed;
  final String? reference;

  @override
  PaymentMethod get method => PaymentMethod.gcash;

  @override
  Map<String, Object?> toJson() => {
    'm': 'gcash',
    'c': confirmed,
    'r': SettledPayment.cleanReference(reference),
  };
}

/// A validated payment: cash received, change and the net kept, or an
/// exact GCash amount.
class SettledPayment {
  const SettledPayment({
    required this.method,
    required this.netCentavos,
    this.tenderedCentavos,
    this.changeCentavos,
    this.reference,
  });

  final PaymentMethod method;

  /// What the store keeps: always the sale total.
  final int netCentavos;
  final int? tenderedCentavos;
  final int? changeCentavos;
  final String? reference;

  static const maxReferenceLength = 40;

  static String? cleanReference(String? raw) {
    final t = raw?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// Checks [input] against [totalCentavos]. No credit, no partial
  /// payment, no split tender. A zero total needs [zeroConfirmed].
  static SettledPayment settle(
    int totalCentavos,
    PaymentInput input, {
    bool zeroConfirmed = false,
  }) {
    if (totalCentavos < 0 || totalCentavos > SaleLimits.maxTotalCentavos) {
      throw const SaleException(SaleError.amountTooLarge);
    }
    if (totalCentavos == 0 && !zeroConfirmed) {
      throw const SaleException(SaleError.zeroTotalNotConfirmed);
    }
    switch (input) {
      case CashInput(:final tenderedCentavos):
        if (tenderedCentavos > SaleLimits.maxTotalCentavos) {
          throw const SaleException(SaleError.amountTooLarge);
        }
        if (tenderedCentavos < totalCentavos) {
          throw const SaleException(SaleError.paymentInsufficient);
        }
        return SettledPayment(
          method: PaymentMethod.cash,
          netCentavos: totalCentavos,
          tenderedCentavos: tenderedCentavos,
          changeCentavos: tenderedCentavos - totalCentavos,
        );
      case GcashInput(:final confirmed, :final reference):
        if (!confirmed) {
          throw const SaleException(SaleError.gcashNotConfirmed);
        }
        final ref = cleanReference(reference);
        if (ref != null && ref.length > maxReferenceLength) {
          throw const SaleException(SaleError.textTooLong);
        }
        return SettledPayment(
          method: PaymentMethod.gcash,
          netCentavos: totalCentavos,
          reference: ref,
        );
    }
  }

  /// Quick cash buttons: the exact amount, then the common bills (₱20 to
  /// ₱1,000) that cover the total, at most [count] in all.
  static List<int> quickTenders(int totalCentavos, {int count = 4}) {
    const bills = [2000, 5000, 10000, 20000, 50000, 100000];
    final out = <int>[totalCentavos];
    for (final b in bills) {
      if (out.length >= count) break;
      if (b > totalCentavos) out.add(b);
    }
    return out;
  }
}
