import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../sales/presentation/sales_format.dart';
import '../domain/customer_records.dart';
import 'credit_providers.dart';
import 'customer_detail_drawer.dart';
import 'customer_form_drawer.dart';
import 'debt_action_drawers.dart';

enum _RowAction { details, repay, edit, archive, reactivate }

/// Palista (Day 5): the customer list is the landing page. Search, four
/// filters, one row per customer with the balance, and a three-dot menu
/// for every action; create/edit and details open as drawers.
class PalistaScreen extends ConsumerStatefulWidget {
  const PalistaScreen({super.key});

  @override
  ConsumerState<PalistaScreen> createState() => _PalistaScreenState();
}

class _PalistaScreenState extends ConsumerState<PalistaScreen> {
  final _search = TextEditingController();
  // "Lahat" first, so a newly added customer is visible at once.
  var _filter = CustomerFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _act(_RowAction a, CustomerSummary c) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(customerRepositoryProvider);
    switch (a) {
      case _RowAction.details:
        await showSideDrawer<void>(
          context,
          builder: (_) => CustomerDetailDrawer(customerId: c.id),
        );
      case _RowAction.repay:
        await showSideDrawer<Object?>(
          context,
          dismissible: false,
          builder: (_) => RepaymentDrawer(customerId: c.id),
        );
      case _RowAction.edit:
        final detail = await repo.getCustomer(c.id);
        if (detail == null || !mounted) return;
        await showSideDrawer<String>(
          context,
          dismissible: false,
          builder: (_) => CustomerFormDrawer(existing: detail),
        );
      case _RowAction.archive:
        final ok = await showConfirmDialog(
          context,
          title: l10n.custActionArchive,
          body: l10n.custArchiveConfirm(c.name),
          confirmLabel: l10n.custActionArchive,
          cancelLabel: l10n.cancel,
        );
        if (!ok) return;
        try {
          await repo.archive(c.id);
        } on Object catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(saleErrorText(l10n, e))));
          }
        }
      case _RowAction.reactivate:
        await repo.reactivate(c.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(customersProvider((_filter, _search.text))).value;
    final filters = {
      CustomerFilter.owing: l10n.custFilterOwing,
      CustomerFilter.paidUp: l10n.custFilterPaid,
      CustomerFilter.all: l10n.custFilterAll,
      CustomerFilter.archived: l10n.custFilterArchived,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.palistaTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('palista-add'),
        onPressed: () => showSideDrawer<String>(
          context,
          dismissible: false,
          builder: (_) => const CustomerFormDrawer(),
        ),
        icon: const Icon(Icons.person_add),
        label: Text(l10n.custAdd),
      ),
      body: SafeArea(
        child: CustomScrollView(
          key: const Key('palista-list'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverList.list(
                children: [
                  TextField(
                    key: const Key('palista-search'),
                    controller: _search,
                    style: theme.textTheme.titleMedium,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: l10n.custSearch,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in filters.entries)
                        ChoiceChip(
                          key: Key('palista-filter-${e.key.name}'),
                          padding: const EdgeInsets.all(10),
                          label: Text(e.value),
                          selected: _filter == e.key,
                          onSelected: (_) => setState(() => _filter = e.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (list == null)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (list.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.custEmpty,
                    key: const Key('palista-empty'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                sliver: SliverList.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) =>
                      _CustomerRow(customer: list[i], onAction: _act),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.customer, required this.onAction});

  final CustomerSummary customer;
  final Future<void> Function(_RowAction, CustomerSummary) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = customer;
    final owes = c.balanceCentavos > 0;
    // Status in words, never by colour alone.
    final status = [
      if (owes) l10n.custOwes(peso(c.balanceCentavos)) else l10n.custPaidUp,
      if (c.overdue) l10n.custOverdue,
      if (c.overLimit) l10n.custOverLimit,
      if (c.archived) l10n.custFilterArchived,
    ].join(' · ');
    return Card(
      key: Key('palista-row-${c.id}'),
      child: ListTile(
        minTileHeight: 72,
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        title: Text(
          c.alias == null ? c.name : '${c.name} (${c.alias})',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          status,
          key: Key('palista-status-${c.id}'),
          style: theme.textTheme.titleMedium?.copyWith(
            color: c.overdue || c.overLimit ? theme.colorScheme.error : null,
            fontWeight: owes ? FontWeight.w700 : null,
          ),
        ),
        onTap: () => onAction(_RowAction.details, c),
        trailing: PopupMenuButton<_RowAction>(
          key: Key('palista-menu-${c.id}'),
          tooltip: l10n.custMoreActions,
          iconSize: 32,
          onSelected: (a) => onAction(a, c),
          itemBuilder: (_) => [
            _item(_RowAction.details, Icons.receipt_long, l10n.custActionView),
            if (owes && !c.archived)
              _item(_RowAction.repay, Icons.payments, l10n.custActionRepay),
            if (!c.archived)
              _item(_RowAction.edit, Icons.edit, l10n.custActionEdit),
            if (!c.archived && !owes)
              _item(_RowAction.archive, Icons.archive, l10n.custActionArchive),
            if (c.archived)
              _item(
                _RowAction.reactivate,
                Icons.unarchive,
                l10n.custActionReactivate,
              ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<_RowAction> _item(_RowAction a, IconData icon, String text) =>
      PopupMenuItem(
        key: Key('palista-action-${a.name}'),
        value: a,
        height: 56,
        child: ListTile(leading: Icon(icon), title: Text(text)),
      );
}
