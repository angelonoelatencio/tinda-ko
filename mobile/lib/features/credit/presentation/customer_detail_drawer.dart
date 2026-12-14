import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../sales/domain/sale_records.dart';
import '../../sales/presentation/sales_format.dart';
import '../domain/credit_models.dart';
import '../domain/customer_records.dart';
import 'credit_providers.dart';
import 'customer_form_drawer.dart';
import 'debt_action_drawers.dart';

enum _Action { repay, edit, opening, correct }

/// A customer's balance, what is still unpaid (oldest first) and the
/// statement with the running balance. Owner mode adds opening debt,
/// corrections and undo.
class CustomerDetailDrawer extends ConsumerStatefulWidget {
  const CustomerDetailDrawer({required this.customerId, super.key});
  final String customerId;

  @override
  ConsumerState<CustomerDetailDrawer> createState() =>
      _CustomerDetailDrawerState();
}

class _CustomerDetailDrawerState extends ConsumerState<CustomerDetailDrawer> {
  /// Statement period: null = all history; otherwise the last 30 days.
  String? _from;

  Future<void> _open(_Action a, CustomerDetail c) => showSideDrawer<Object?>(
    context,
    dismissible: false,
    builder: (_) => switch (a) {
      _Action.repay => RepaymentDrawer(customerId: c.id),
      _Action.edit => CustomerFormDrawer(existing: c),
      _Action.opening => OpeningDebtDrawer(customer: c),
      _Action.correct => CorrectionDrawer(customerId: c.id),
    },
  );

  String _last30() {
    final today = DateTime.parse(ref.read(customerRepositoryProvider).today());
    final d = today.subtract(const Duration(days: 29));
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner = ref.watch(ownerModeProvider);
    final c = ref.watch(customerDetailProvider(widget.customerId)).value;
    final st = ref.watch(statementProvider((widget.customerId, _from))).value;
    final today = ref.read(customerRepositoryProvider).today();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: c?.name ?? '',
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: c == null || st == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  key: const Key('customer-detail'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (c.alias != null)
                      Text(c.alias!, style: theme.textTheme.titleMedium),
                    if (c.phone != null)
                      Text(c.phone!, style: theme.textTheme.titleMedium),
                    if (owner && c.notes != null)
                      Text(c.notes!, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    Text(l10n.custBalance, style: theme.textTheme.titleMedium),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        peso(c.balanceCentavos),
                        key: const Key('customer-balance'),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (c.overLimit)
                      Text(
                        l10n.custOverLimit,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    if (owner)
                      Text(
                        c.creditLimitCentavos == null
                            ? l10n.custNoLimit
                            : l10n.custLimitShown(peso(c.creditLimitCentavos!)),
                        key: const Key('customer-limit-shown'),
                      ),
                    if (c.termDays != null)
                      Text(l10n.custTermShown(c.termDays!)),
                    const SizedBox(height: 12),
                    if (!c.archived) ...[
                      if (c.balanceCentavos > 0)
                        FilledButton.icon(
                          key: const Key('customer-repay'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(64),
                          ),
                          onPressed: () => _open(_Action.repay, c),
                          icon: const Icon(Icons.payments),
                          label: Text(l10n.custActionRepay),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _chip(
                            'customer-edit',
                            Icons.edit,
                            l10n.custActionEdit,
                            () => _open(_Action.edit, c),
                          ),
                          if (owner && !c.hasOpening)
                            _chip(
                              'customer-opening',
                              Icons.menu_book,
                              l10n.custActionOpening,
                              () => _open(_Action.opening, c),
                            ),
                          if (owner)
                            _chip(
                              'customer-correct',
                              Icons.tune,
                              l10n.custActionCorrect,
                              () => _open(_Action.correct, c),
                            ),
                        ],
                      ),
                    ],
                    if (st.obligations.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.custOpenItems,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      for (final o in st.obligations)
                        ListTile(
                          key: Key('customer-obligation-${o.id}'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(obligationLabel(l10n, o)),
                          subtitle: Text(
                            [
                              l10n.oblRemaining(
                                peso(o.outstandingCentavos),
                                peso(o.amountCentavos),
                              ),
                              if (o.dueDate != null) l10n.custDue(o.dueDate!),
                              if (o.overdueOn(today)) l10n.custOverdue,
                            ].join(' · '),
                            style: o.overdueOn(today)
                                ? TextStyle(color: theme.colorScheme.error)
                                : null,
                          ),
                        ),
                    ],
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.custHistory,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          key: const Key('statement-all'),
                          padding: const EdgeInsets.all(10),
                          label: Text(l10n.custPeriodAll),
                          selected: _from == null,
                          onSelected: (_) => setState(() => _from = null),
                        ),
                        ChoiceChip(
                          key: const Key('statement-30'),
                          padding: const EdgeInsets.all(10),
                          label: Text(l10n.custPeriod30),
                          selected: _from != null,
                          onSelected: (_) => setState(() => _from = _last30()),
                        ),
                      ],
                    ),
                    if (_from != null)
                      Text(
                        l10n.custBalanceBefore(peso(st.balanceBeforeCentavos)),
                        style: theme.textTheme.titleMedium,
                      ),
                    for (final line in st.lines.reversed)
                      _StatementRow(line: line, owner: owner),
                    const SizedBox(height: 16),
                    _Totals(st.totals),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _chip(String key, IconData icon, String label, VoidCallback onTap) =>
      ActionChip(
        key: Key(key),
        padding: const EdgeInsets.all(10),
        avatar: Icon(icon),
        label: Text(label),
        onPressed: onTap,
      );
}

String eventLabel(AppLocalizations l10n, StatementLine l) => switch (l.kind) {
  DebtEventKind.saleCredit => l10n.evtSaleCredit(
    receiptLabel(l.receiptNumber ?? 0),
  ),
  DebtEventKind.opening => l10n.evtOpening,
  DebtEventKind.correctionUp => l10n.evtCorrectionUp,
  DebtEventKind.correctionDown => l10n.evtCorrectionDown,
  DebtEventKind.correctionUndo => l10n.evtCorrectionUndo,
  DebtEventKind.repayment => l10n.evtRepayment(methodLabel(l10n, l.method)),
  DebtEventKind.repaymentUndo => l10n.evtRepaymentUndo,
  DebtEventKind.saleCancel => l10n.evtSaleCancel(
    receiptLabel(l.receiptNumber ?? 0),
  ),
};

class _StatementRow extends StatelessWidget {
  const _StatementRow({required this.line, required this.owner});
  final StatementLine line;
  final bool owner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final l = line;
    final sign = l.amountCentavos > 0 ? '+' : '−';
    return Card(
      key: Key('statement-line-${l.eventId}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    eventLabel(l10n, l),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '$sign${peso(l.amountCentavos.abs())}',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            Text(
              [
                l.originalDate == null
                    ? l.businessDate
                    : l10n.custOriginalDate(l.originalDate!),
                l10n.custRunning(peso(l.balanceAfterCentavos)),
                if (l.undone) l10n.evtUndone,
              ].join(' · '),
            ),
            if (l.reason != null && l.reason!.isNotEmpty)
              Text(l.reason!, style: theme.textTheme.bodyMedium),
            if (owner && l.undoable)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: Key('statement-undo-${l.eventId}'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => showSideDrawer<Object?>(
                    context,
                    dismissible: false,
                    builder: (_) => UndoDebtDrawer(line: l),
                  ),
                  icon: const Icon(Icons.undo),
                  label: Text(
                    l.kind == DebtEventKind.repayment
                        ? l10n.evtUndoRepayment
                        : l10n.evtUndoCorrection,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.t);
  final StatementTotals t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      (l10n.custTotalCredit, t.creditCentavos),
      (l10n.custTotalOpening, t.openingCentavos),
      (l10n.custTotalRepaid, t.repaidCentavos),
      (l10n.custTotalRefunded, t.refundedCentavos),
      (l10n.custTotalCorrections, t.correctionsCentavos),
      (l10n.custTotalCancelled, t.cancelledCentavos),
    ];
    return Column(
      key: const Key('statement-totals'),
      children: [
        for (final (label, v) in rows)
          if (v != 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text(label)),
                  Text(
                    v < 0 ? '−${peso(-v)}' : peso(v),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
