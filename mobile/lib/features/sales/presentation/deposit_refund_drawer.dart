import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../data/sales_repository.dart';
import '../domain/sale_models.dart';
import '../domain/sale_records.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Isauli ang Deposito: bottles of one deposit line of [sale], at the
/// line's original rate, never more than are still refundable.
class DepositRefundDrawer extends ConsumerStatefulWidget {
  const DepositRefundDrawer({required this.sale, super.key});
  final SaleDetail sale;

  @override
  ConsumerState<DepositRefundDrawer> createState() =>
      _DepositRefundDrawerState();
}

class _DepositRefundDrawerState extends ConsumerState<DepositRefundDrawer> {
  final _operationId = newOperationId();
  late final List<SaleLineView> _lines = [
    for (final l in widget.sale.lines)
      if (l.refundableContainers > 0) l,
  ];
  late SaleLineView? _line = _lines.isEmpty ? null : _lines.first;
  var _count = 1;
  var _method = PaymentMethod.cash;
  var _bottles = false;
  var _money = false;
  var _saving = false;
  String? _error;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(salesRepositoryProvider)
          .refundDeposit(
            RefundCommand(
              operationId: _operationId,
              saleLineId: _line!.id,
              containers: _count,
              method: _method,
              bottlesReceived: _bottles,
              moneyGiven: _money,
            ),
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = saleErrorText(l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final line = _line;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: l10n.salesRefundDeposit,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            key: const Key('refund-form'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.saleReceipt(receiptLabel(widget.sale.receiptNumber)),
                style: theme.textTheme.titleMedium,
              ),
              if (line == null)
                SaleErrorText(l10n.saleErrNothingToRefund)
              else ...[
                if (_lines.length > 1)
                  RadioGroup<SaleLineView>(
                    groupValue: line,
                    onChanged: (v) => setState(() {
                      _line = v;
                      _count = 1;
                    }),
                    child: Column(
                      children: [
                        for (final l in _lines)
                          RadioListTile<SaleLineView>(
                            value: l,
                            title: Text(l.name),
                          ),
                      ],
                    ),
                  )
                else
                  Text(line.name, style: theme.textTheme.titleLarge),
                Text(
                  l10n.refundRemaining(line.refundableContainers),
                  style: theme.textTheme.titleMedium,
                ),
                CountStepper(
                  keyPrefix: 'refund-count',
                  label: l10n.refundBottles,
                  value: _count,
                  min: 1,
                  max: line.refundableContainers,
                  onChanged: (v) => setState(() => _count = v),
                ),
                Text(
                  l10n.refundAmount(peso(_count * line.depositRateCentavos)),
                  key: const Key('refund-amount'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(l10n.refundMethod, style: theme.textTheme.titleMedium),
                SegmentedButton<PaymentMethod>(
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  segments: [
                    ButtonSegment(
                      value: PaymentMethod.cash,
                      label: Text(l10n.payCash),
                    ),
                    ButtonSegment(
                      value: PaymentMethod.gcash,
                      label: Text(l10n.payGcash),
                    ),
                  ],
                  selected: {_method},
                  onSelectionChanged: (s) => setState(() => _method = s.single),
                ),
                CheckboxListTile(
                  key: const Key('refund-bottles'),
                  value: _bottles,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.refundBottlesReceived),
                  onChanged: (v) => setState(() => _bottles = v ?? false),
                ),
                CheckboxListTile(
                  key: const Key('refund-money'),
                  value: _money,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.refundMoneyGiven),
                  onChanged: (v) => setState(() => _money = v ?? false),
                ),
              ],
              if (_error != null) SaleErrorText(_error!),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const Key('refund-save'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
            ),
            onPressed: line == null || _saving || !_bottles || !_money
                ? null
                : _save,
            icon: const Icon(Icons.check),
            label: Text(l10n.refundConfirm),
          ),
        ),
      ],
    );
  }
}
