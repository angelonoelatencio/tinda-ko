import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../l10n/app_localizations.dart';
import '../../sales/domain/payment.dart';
import '../../sales/domain/sale_models.dart';
import '../../sales/presentation/sales_format.dart';

/// One tender (cash with change, or a manually confirmed GCash transfer)
/// for an amount applied to a debt. Local widget state only: a GCash
/// confirmation is never saved, so it must be given again after reopening.
class Tender {
  var method = PaymentMethod.cash;
  final cash = TextEditingController();
  final reference = TextEditingController();
  var gcashConfirmed = false;

  void dispose() {
    cash.dispose();
    reference.dispose();
  }

  /// Cash received; blank means exactly [amount].
  int received(int amount) {
    final t = cash.text.trim();
    return t.isEmpty ? amount : (Centavos.tryParsePeso(t) ?? -1);
  }

  PaymentInput input(int amount) => switch (method) {
    PaymentMethod.cash => CashInput(received(amount)),
    PaymentMethod.gcash => GcashInput(
      confirmed: gcashConfirmed,
      reference: reference.text,
    ),
  };
}

class TenderFields extends StatelessWidget {
  const TenderFields({
    required this.tender,
    required this.amountCentavos,
    required this.onChanged,
    required this.keyPrefix,
    this.enabled = true,
    super.key,
  });

  final Tender tender;
  final int amountCentavos;
  final VoidCallback onChanged;
  final String keyPrefix;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final received = tender.received(amountCentavos);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PaymentMethod>(
          key: Key('$keyPrefix-method'),
          style: SegmentedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
          ),
          segments: [
            ButtonSegment(
              value: PaymentMethod.cash,
              icon: const Icon(Icons.payments_outlined),
              label: Text(l10n.payCash),
            ),
            ButtonSegment(
              value: PaymentMethod.gcash,
              icon: const Icon(Icons.phone_android),
              label: Text(l10n.payGcash),
            ),
          ],
          selected: {tender.method},
          onSelectionChanged: enabled
              ? (s) {
                  tender.method = s.single;
                  onChanged();
                }
              : null,
        ),
        const SizedBox(height: 12),
        if (tender.method == PaymentMethod.cash) ...[
          TextField(
            key: Key('$keyPrefix-cash'),
            controller: tender.cash,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: theme.textTheme.titleLarge,
            decoration: InputDecoration(
              labelText: l10n.repayCashReceived,
              hintText: peso(amountCentavos),
              prefixText: '₱ ',
            ),
            onChanged: (_) => onChanged(),
          ),
          if (received > amountCentavos)
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.repayChange(peso(received - amountCentavos)),
                key: Key('$keyPrefix-change'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else if (received >= 0 && received < amountCentavos)
            Text(
              l10n.payShort(peso(amountCentavos - received)),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ] else ...[
          Text(l10n.payGcashNote, style: theme.textTheme.bodyLarge),
          CheckboxListTile(
            key: Key('$keyPrefix-gcash-confirm'),
            value: tender.gcashConfirmed,
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.payGcashConfirm(peso(amountCentavos)),
              style: theme.textTheme.titleMedium,
            ),
            onChanged: enabled
                ? (v) {
                    tender.gcashConfirmed = v ?? false;
                    onChanged();
                  }
                : null,
          ),
          TextField(
            key: Key('$keyPrefix-reference'),
            controller: tender.reference,
            enabled: enabled,
            maxLength: SettledPayment.maxReferenceLength,
            decoration: InputDecoration(labelText: l10n.payReference),
          ),
        ],
      ],
    );
  }
}

/// A peso amount field (large text).
class PesoField extends StatelessWidget {
  const PesoField({
    required this.controller,
    required this.label,
    required this.onChanged,
    super.key,
    this.helper,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: Theme.of(context).textTheme.headlineSmall,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 3,
      prefixText: '₱ ',
    ),
    onChanged: (_) => onChanged(),
  );
}
