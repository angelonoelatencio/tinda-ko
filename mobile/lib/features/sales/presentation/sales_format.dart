import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/sale_models.dart';

String peso(int centavos) => Centavos.formatPeso(centavos);

String paymentLabel(AppLocalizations l10n, PaymentMethod m) => switch (m) {
  PaymentMethod.cash => l10n.payCash,
  PaymentMethod.gcash => l10n.payGcash,
};

/// Plain-language text for any error from the sales ledger.
String saleErrorText(AppLocalizations l10n, Object error) {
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
