import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../store/presentation/store_providers.dart';
import '../domain/sale_records.dart';
import 'sale_reversal_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// One sale from its stored snapshots: lines, add-ons, deposits, payment,
/// refunds and any reversal. Costs only in Owner mode.
class SaleDetailDrawer extends ConsumerWidget {
  const SaleDetailDrawer({required this.saleId, super.key});
  final String saleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sale = ref.watch(saleDetailProvider(saleId)).value;
    final owner =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;
    if (sale == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final row = theme.textTheme.titleMedium;
    Widget amount(
      String label,
      String value, {
      Key? key,
      bool strong = false,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Text(label, style: row),
          Text(
            value,
            key: key,
            style: strong
                ? theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  )
                : row,
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: l10n.saleReceipt(receiptLabel(sale.receiptNumber)),
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            key: const Key('sale-detail'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                ref.watch(currentStoreInfoProvider).name,
                key: const Key('sale-detail-store'),
                style: theme.textTheme.titleLarge,
              ),
              Text(manilaTime(sale.postedAtUtc), style: row),
              if (sale.reversed)
                Text(
                  l10n.salesReversalReason(sale.reversal!.reason),
                  key: const Key('sale-detail-reversed'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              if (sale.saleReturn case final x?) ...[
                Text(
                  l10n.returnDetail(
                    peso(x.totalCentavos),
                    methodLabel(l10n, x.method),
                    x.reason,
                  ),
                  key: const Key('sale-detail-returned'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                if (owner)
                  Text(
                    l10n.returnCostLine(
                      peso(x.recoveredCostCentavos),
                      peso(x.unrecoveredCostCentavos),
                    ),
                    key: const Key('sale-detail-return-cost'),
                    style: row,
                  ),
              ],
              const Divider(),
              for (final l in sale.lines) ...[
                amount(
                  l.isAddon
                      ? '  + ${l.name} × ${l.quantity}'
                      : '${l.name} × ${l.quantity}',
                  peso(l.amountCentavos),
                ),
                if (l.emptiesAccepted > 0)
                  Text(
                    l10n.posEmptiesLine(l.emptiesAccepted),
                    style: theme.textTheme.bodyLarge,
                  ),
                if (l.depositCentavos > 0)
                  amount(
                    l10n.posDepositLine(
                      l.containersCharged,
                      peso(l.depositRateCentavos),
                    ),
                    peso(l.depositCentavos),
                  ),
              ],
              const Divider(),
              amount(
                l10n.posTotal,
                peso(sale.totalCentavos),
                key: const Key('sale-detail-total'),
                strong: true,
              ),
              for (final p in sale.payments.where((p) => p.kind == 'sale')) ...[
                amount(paymentLabel(l10n, p.method), peso(p.netCentavos)),
                if (p.tenderedCentavos != null)
                  amount(l10n.payCashReceived, peso(p.tenderedCentavos!)),
                if (p.changeCentavos != null)
                  amount(l10n.payChange, peso(p.changeCentavos!)),
                if (p.reference != null)
                  Text(l10n.salesReference(p.reference!), style: row),
              ],
              if (sale.credit case final c?) ...[
                Text(
                  l10n.saleDetailCustomer(c.customerName),
                  key: const Key('sale-detail-customer'),
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  l10n.saleDetailCredit(
                    peso(c.creditCentavos),
                    peso(c.outstandingCentavos),
                  ),
                  key: const Key('sale-detail-credit'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (settlementLabel(l10n, sale.settlement) case final s?)
                  Text(s, key: const Key('sale-detail-settlement'), style: row),
                if (c.dueDate != null)
                  Text(l10n.custDue(c.dueDate!), style: row),
              ],
              if (owner) ...[
                const Divider(),
                amount(l10n.salesKnownCost, peso(sale.costKnownCentavos)),
                if (sale.costIncomplete)
                  Text(l10n.salesCostIncomplete, style: row),
              ],
              if (sale.refunds.isNotEmpty) ...[
                const Divider(),
                for (final r in sale.refunds)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.salesRefundRow(
                              r.containers,
                              peso(r.amountCentavos),
                            ),
                            style: row?.copyWith(
                              decoration: r.reversed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            '${manilaTime(r.postedAtUtc)} · '
                            '${paymentLabel(l10n, r.method)}'
                            '${r.reversed ? ' · ${l10n.salesReversed}' : ''}',
                          ),
                          if (!r.reversed && !sale.cancelled)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                key: Key('refund-undo-${r.id}'),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 56),
                                ),
                                onPressed: () => showSideDrawer<bool>(
                                  context,
                                  dismissible: false,
                                  builder: (_) => SaleReversalDrawer(
                                    saleId: sale.id,
                                    refundId: r.id,
                                    title: l10n.salesUndoRefund,
                                  ),
                                ),
                                icon: const Icon(Icons.undo),
                                label: Text(l10n.salesUndoRefund),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              Text(l10n.saleNotOfficial, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
