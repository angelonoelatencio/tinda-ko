import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../l10n/app_localizations.dart';
import '../../credit/domain/credit_models.dart';
import '../domain/sale_models.dart';

String peso(int centavos) => Centavos.formatPeso(centavos);

String paymentLabel(AppLocalizations l10n, PaymentMethod m) => switch (m) {
  PaymentMethod.cash => l10n.payCash,
  PaymentMethod.gcash => l10n.payGcash,
};

/// The method of money taken at checkout; "Utang" when nothing was paid.
String methodLabel(AppLocalizations l10n, PaymentMethod? m) =>
    m == null ? l10n.creditPay : paymentLabel(l10n, m);

/// "Utang" / "Bahagyang Bayad" / "Bayad Na" for credit sales; null for a
/// sale paid at the counter (old sales keep their old look).
String? settlementLabel(AppLocalizations l10n, SaleSettlement s) => switch (s) {
  SaleSettlement.paid => null,
  SaleSettlement.credit => l10n.settleCredit,
  SaleSettlement.partlyPaid => l10n.settlePartly,
  SaleSettlement.settled => l10n.settleSettled,
};

/// Plain-language text for any palista error.
String creditErrorText(AppLocalizations l10n, CreditError code) =>
    switch (code) {
      CreditError.nameRequired => l10n.credErrNameRequired,
      CreditError.textTooLong => l10n.credErrTooLong,
      CreditError.invalidAmount => l10n.credErrAmount,
      CreditError.amountTooLarge => l10n.credErrTooLarge,
      CreditError.invalidLimit => l10n.credErrLimit,
      CreditError.invalidTerm => l10n.credErrTerm,
      CreditError.invalidDate => l10n.credErrDate,
      CreditError.notFound => l10n.credErrNotFound,
      CreditError.customerArchived => l10n.credErrArchived,
      CreditError.balanceNotZero => l10n.credErrBalanceNotZero,
      CreditError.openingExists => l10n.credErrOpeningExists,
      CreditError.nothingToCredit => l10n.credErrNothingToCredit,
      CreditError.depositMustBePaid => l10n.credErrDeposit,
      CreditError.creditLimitExceeded => l10n.credErrLimitExceeded,
      CreditError.exceedsBalance => l10n.credErrExceedsBalance,
      CreditError.previewChanged => l10n.credErrPreviewChanged,
      CreditError.paymentInsufficient => l10n.credErrPaymentShort,
      CreditError.gcashNotConfirmed => l10n.credErrGcash,
      CreditError.confirmationRequired => l10n.credErrConfirm,
      CreditError.reasonRequired => l10n.credErrReason,
      CreditError.obligationCancelled => l10n.credErrObligationCancelled,
      CreditError.repaymentRefunded => l10n.credErrRepaymentRefunded,
      CreditError.alreadyUndone => l10n.credErrAlreadyUndone,
      CreditError.noncashBlocksCancel => l10n.credErrNoncash,
      CreditError.operationConflict => l10n.credErrConflict,
    };

/// Plain-language text for any error from the sales ledger.
String saleErrorText(AppLocalizations l10n, Object error) {
  if (error is CreditException) return creditErrorText(l10n, error.code);
  if (error is! SaleException) return l10n.saleErrGeneric;
  final name = error.itemName ?? '';
  return switch (error.code) {
    SaleError.emptyCart => l10n.saleErrEmptyCart,
    SaleError.tooManyLines => l10n.saleErrTooManyLines,
    SaleError.unavailable => l10n.saleErrUnavailable(name),
    SaleError.invalidQuantity => l10n.saleErrInvalidQuantity,
    SaleError.serviceInputRequired => l10n.saleErrServiceInput(name),
    SaleError.manualOutOfRange => l10n.saleErrManualRange(name),
    SaleError.addonInvalid => l10n.saleErrAddon(name),
    SaleError.duplicateConsumption => l10n.saleErrDuplicate(name),
    SaleError.ambiguousSupply => l10n.saleErrAmbiguousSupply(name),
    SaleError.stockSetupNeeded => l10n.saleErrStockSetup(name),
    SaleError.insufficientStock => l10n.saleErrInsufficient(name),
    SaleError.depositSetupNeeded => l10n.saleErrDepositSetup(name),
    SaleError.excessEmpties => l10n.saleErrExcessEmpties,
    SaleError.quoteChanged => l10n.saleErrQuoteChanged,
    SaleError.amountTooLarge => l10n.saleErrTooLarge,
    SaleError.paymentInsufficient => l10n.saleErrPaymentShort,
    SaleError.gcashNotConfirmed => l10n.saleErrGcash,
    SaleError.zeroTotalNotConfirmed => l10n.saleErrZero,
    SaleError.operationConflict => l10n.saleErrConflict,
    SaleError.notFound => l10n.saleErrNotFound,
    SaleError.alreadyReversed => l10n.saleErrAlreadyReversed,
    SaleError.reversalUnsafe => l10n.saleErrReversalUnsafe,
    SaleError.hasRefunds => l10n.saleErrHasRefunds,
    SaleError.nothingToRefund => l10n.saleErrNothingToRefund,
    SaleError.refundExceedsRemaining => l10n.saleErrRefundExceeds,
    SaleError.confirmationRequired => l10n.saleErrConfirm,
    SaleError.reasonRequired => l10n.saleErrReason,
    SaleError.textTooLong => l10n.saleErrTooLong,
    SaleError.alreadyReturned => l10n.saleErrAlreadyReturned,
    SaleError.dispositionRequired => l10n.saleErrDisposition(name),
    SaleError.cannotRestock => l10n.saleErrCannotRestock(name),
    SaleError.returnUnsupported => l10n.saleErrReturnUnsupported,
    SaleError.openingExists => l10n.saleErrOpeningExists,
    SaleError.liabilityNegative => l10n.saleErrLiabilityNegative,
  };
}

/// Error text in the theme's error colour, announced to screen readers.
class SaleErrorText extends StatelessWidget {
  const SaleErrorText(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Large − n + control (min 64 dp targets) for counts.
class CountStepper extends StatelessWidget {
  const CountStepper({
    required this.value,
    required this.onChanged,
    required this.label,
    this.min = 0,
    this.max = SaleLimits.maxQuantity,
    this.keyPrefix = 'count',
    super.key,
  });

  final int value;
  final int min;
  final int max;
  final String label;
  final String keyPrefix;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120),
            child: Text(label, style: theme.textTheme.titleMedium),
          ),
          IconButton.outlined(
            key: Key('$keyPrefix-minus'),
            tooltip: l10n.posDecrease,
            iconSize: 32,
            constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          Semantics(
            label: label,
            value: '$value',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48),
              child: Text(
                '$value',
                key: Key('$keyPrefix-value'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          IconButton.outlined(
            key: Key('$keyPrefix-plus'),
            tooltip: l10n.posIncrease,
            iconSize: 32,
            constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

/// Store time (Asia/Manila, UTC+8) of a posting, e.g. "2026-12-12 14:05".
String manilaTime(int postedAtUtcMillis) {
  final t = DateTime.fromMillisecondsSinceEpoch(
    postedAtUtcMillis,
    isUtc: true,
  ).add(const Duration(hours: 8));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} '
      '${two(t.hour)}:${two(t.minute)}';
}
