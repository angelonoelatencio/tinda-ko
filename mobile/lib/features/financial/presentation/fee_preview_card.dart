import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../../products/domain/pricing.dart' show formatBasisPoints;
import '../domain/fees.dart';

/// Worked example of one cash-in/out: fee, cash drawer, wallet and fee
/// income. Computes only; nothing is recorded.
class FeePreviewCard extends StatefulWidget {
  const FeePreviewCard({
    required this.direction,
    required this.collection,
    required this.tiers,
    super.key,
  });

  final FinancialDirection direction;
  final FeeCollection collection;

  /// null when the schedule being edited is not valid yet.
  final List<FeeTier>? tiers;

  @override
  State<FeePreviewCard> createState() => _FeePreviewCardState();
}

class _FeePreviewCardState extends State<FeePreviewCard> {
  final _amount = TextEditingController(text: '500');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  static String _signed(int c) =>
      '${c > 0 ? '+' : ''}${Centavos.formatPeso(c)}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget result;
    final principal = Centavos.tryParsePeso(_amount.text);
    final tiers = widget.tiers;
    if (principal == null || principal == 0) {
      result = Text(l10n.errInvalidAmount);
    } else if (tiers == null) {
      result = Text(l10n.errFeeValue);
    } else {
      try {
        final fee = FeeSchedule.feeFor(principal, tiers);
        final p = FinancialPreview.compute(
          direction: widget.direction,
          collection: widget.collection,
          principalCentavos: principal,
          feeCentavos: fee,
        );
        Widget row(String label, String value, Key key) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: MergeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              children: [
                Text(label, style: theme.textTheme.bodyLarge),
                Text(value, key: key, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        );
        result = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(
              l10n.previewFee,
              Centavos.formatPeso(p.feeCentavos),
              const Key('fee-preview-fee'),
            ),
            row(
              l10n.previewCashDrawer,
              _signed(p.cashDeltaCentavos),
              const Key('fee-preview-cash'),
            ),
            row(
              l10n.previewWallet,
              _signed(p.walletDeltaCentavos),
              const Key('fee-preview-wallet'),
            ),
            row(
              l10n.previewFeeIncome,
              Centavos.formatPeso(p.feeRevenueCentavos),
              const Key('fee-preview-income'),
            ),
          ],
        );
      } on FeeException catch (e) {
        result = Text(feeErrorText(l10n, e));
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                '${l10n.feePreviewHeader}: '
                '${directionLabel(l10n, widget.direction)}',
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('fee-preview-amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,₱]')),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.fieldPrincipal,
                prefixText: '₱ ',
              ),
            ),
            const SizedBox(height: 8),
            Semantics(liveRegion: true, child: result),
          ],
        ),
      ),
    );
  }
}

/// "₱1.00 – ₱500.00: ₱10.00" or "… : 2.00% (min ₱25.00)".
String tierSummary(AppLocalizations l10n, FeeTier t) {
  final fee = switch (t.mode) {
    FeeMode.fixed => Centavos.formatPeso(t.fixedCentavos!),
    FeeMode.percent => [
      formatBasisPoints(t.percentBps!),
      if (t.minFeeCentavos != null)
        l10n.feeMinShort(Centavos.formatPeso(t.minFeeCentavos!)),
      if (t.maxFeeCentavos != null)
        l10n.feeMaxShort(Centavos.formatPeso(t.maxFeeCentavos!)),
    ].join(' · '),
  };
  return l10n.tierSummary(
    Centavos.formatPeso(t.lowerCentavos),
    t.upperCentavos == null
        ? l10n.noLimit
        : Centavos.formatPeso(t.upperCentavos!),
    fee,
  );
}
