import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../inventory/domain/inventory_models.dart';
import '../../inventory/presentation/inventory_format.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../data/sales_repository.dart';
import '../domain/sale_models.dart';
import '../domain/sale_records.dart';
import 'sale_reversal_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Ibalik ang Binili (Day 4.1): a compensating return of the whole sale.
///
/// When the exact reversal (Bawiin) is still safe it is offered first. For
/// every stock pool the seller chooses explicitly whether it goes back to
/// stock; deposits and empties are shown for review. The whole total goes
/// back with the original payment method. Returns true when posted.
class SaleReturnDrawer extends ConsumerStatefulWidget {
  const SaleReturnDrawer({required this.saleId, super.key});

  final String saleId;

  @override
  ConsumerState<SaleReturnDrawer> createState() => _SaleReturnDrawerState();
}

class _SaleReturnDrawerState extends ConsumerState<SaleReturnDrawer> {
  final _operationId = newOperationId();
  final _reason = TextEditingController();
  late final Future<ReturnPlan> _plan = _load();
  final _choices = <String, ReturnDisposition>{};
  var _goods = false;
  var _money = false;
  var _deposits = false;
  var _saving = false;
  String? _error;

  Future<ReturnPlan> _load() =>
      ref.read(salesRepositoryProvider).returnPlan(widget.saleId);

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool _ready(ReturnPlan p) =>
      p.block == null &&
      _reason.text.trim().isNotEmpty &&
      _goods &&
      _money &&
      (!p.hasDeposits || _deposits) &&
      p.stock.every((s) => _choices.containsKey(s.itemId));

  Future<void> _reverseInstead() async {
    final l10n = AppLocalizations.of(context);
    final done = await showSideDrawer<bool>(
      context,
      dismissible: false,
      builder: (_) =>
          SaleReversalDrawer(saleId: widget.saleId, title: l10n.salesReverse),
    );
    if (done == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(salesRepositoryProvider)
          .returnSale(
            ReturnCommand(
              operationId: _operationId,
              saleId: widget.saleId,
              reason: _reason.text,
              dispositions: Map.of(_choices),
              goodsHandled: _goods,
              moneyReturned: _money,
              depositsReviewed: _deposits,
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

  String _blockText(AppLocalizations l10n, ReturnPlan p) => switch (p.block!) {
    ReturnBlock.cancelled => l10n.saleErrAlreadyReturned,
    ReturnBlock.activeRefunds => l10n.returnBlockedRefunds,
    ReturnBlock.missingStock => l10n.saleErrReturnUnsupported,
    ReturnBlock.notEnoughEmpties => l10n.returnBlockedEmpties(
      p.blockItem ?? '',
    ),
    ReturnBlock.noncashCredit => l10n.returnBlockedNoncash,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: l10n.returnTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: FutureBuilder<ReturnPlan>(
            future: _plan,
            builder: (context, snap) {
              final p = snap.data;
              if (p == null) {
                return snap.hasError
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: SaleErrorText(saleErrorText(l10n, snap.error!)),
                      )
                    : const Center(child: CircularProgressIndicator());
              }
              final credit = p.credit;
              return ListView(
                key: const Key('return-form'),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    '${receiptLabel(p.receiptNumber)} · ${peso(p.totalCentavos)}',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (p.exactReversalPossible) ...[
                    Text(
                      l10n.returnTryReverse,
                      key: const Key('return-reverse-hint'),
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const Key('return-reverse-instead'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: _reverseInstead,
                      icon: const Icon(Icons.undo),
                      label: Text(l10n.salesReverse),
                    ),
                    const Divider(height: 32),
                  ],
                  if (p.block != null) ...[
                    SaleErrorText(_blockText(l10n, p)),
                  ] else ...[
                    if (credit == null)
                      Text(
                        l10n.returnMoneyBack(
                          peso(p.totalCentavos),
                          paymentLabel(
                            l10n,
                            PaymentMethod.fromCode(p.paymentMethod),
                          ),
                        ),
                        key: const Key('return-money-text'),
                        style: theme.textTheme.titleMedium,
                      )
                    else ...[
                      // A credit sale: money back by each method it came
                      // in, the unpaid part cancelled (never refunded).
                      for (final m in PaymentMethod.values)
                        if (credit.refundFor(m, p.paymentMethod) > 0)
                          Text(
                            l10n.returnCreditRefund(
                              peso(credit.refundFor(m, p.paymentMethod)),
                              paymentLabel(l10n, m),
                            ),
                            key: Key('return-credit-refund-${m.code}'),
                            style: theme.textTheme.titleMedium,
                          ),
                      if (credit.outstandingCentavos > 0)
                        Text(
                          l10n.returnCreditCancel(
                            peso(credit.outstandingCentavos),
                          ),
                          key: const Key('return-credit-cancel'),
                          style: theme.textTheme.titleMedium,
                        ),
                    ],
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('return-reason'),
                      controller: _reason,
                      maxLength: 200,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l10n.returnReason),
                    ),
                    for (final s in p.stock) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${s.name} · ${formatQuantity(l10n, s.quantity, StockDimension.fromCode(s.dimension))}',
                        style: theme.textTheme.titleMedium,
                      ),
                      RadioGroup<ReturnDisposition>(
                        groupValue: _choices[s.itemId],
                        onChanged: (v) => setState(() {
                          if (v != null) _choices[s.itemId] = v;
                        }),
                        child: Column(
                          children: [
                            RadioListTile<ReturnDisposition>(
                              key: Key('return-restock-${s.itemId}'),
                              value: ReturnDisposition.restock,
                              enabled: s.canRestock,
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.returnRestock),
                            ),
                            RadioListTile<ReturnDisposition>(
                              key: Key('return-lost-${s.itemId}'),
                              value: ReturnDisposition.notRecoverable,
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.returnNotRecoverable),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (p.hasDeposits) ...[
                      const Divider(height: 24),
                      for (final e in p.empties)
                        Text(
                          l10n.returnEmptiesBack(e.quantity, e.name),
                          style: theme.textTheme.bodyLarge,
                        ),
                      if (p.depositCentavos > 0)
                        Text(
                          l10n.returnDepositIncluded(peso(p.depositCentavos)),
                          style: theme.textTheme.bodyLarge,
                        ),
                      CheckboxListTile(
                        key: const Key('return-deposits'),
                        value: _deposits,
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.returnDepositsReviewed),
                        onChanged: (v) =>
                            setState(() => _deposits = v ?? false),
                      ),
                    ],
                    CheckboxListTile(
                      key: const Key('return-goods'),
                      value: _goods,
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.returnGoodsHandled),
                      onChanged: (v) => setState(() => _goods = v ?? false),
                    ),
                    CheckboxListTile(
                      key: const Key('return-money'),
                      value: _money,
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.returnMoneyGiven),
                      onChanged: (v) => setState(() => _money = v ?? false),
                    ),
                  ],
                  if (_error != null) SaleErrorText(_error!),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const Key('return-save'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                      backgroundColor: theme.colorScheme.error,
                      foregroundColor: theme.colorScheme.onError,
                    ),
                    onPressed: _saving || !_ready(p) ? null : _save,
                    icon: const Icon(Icons.assignment_return),
                    label: Text(l10n.returnTitle),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
