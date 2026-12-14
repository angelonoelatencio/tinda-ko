import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/sale_models.dart';
import '../domain/sale_records.dart';
import 'deposit_refund_drawer.dart';
import 'sale_detail_drawer.dart';
import 'sale_return_drawer.dart';
import 'sale_reversal_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Mga Benta: the sales list (landing page) with today's totals; every
/// action is in each row's ⋮ menu and opens a drawer.
class SalesHistoryScreen extends ConsumerStatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  ConsumerState<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

enum _RowAction { details, refund, reverse, returnSale }

class _SalesHistoryScreenState extends ConsumerState<SalesHistoryScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  SaleFilter get _f => ref.read(saleFilterProvider);

  void _set({
    String? query,
    String? Function()? date,
    PaymentMethod? Function()? method,
    bool? creditOnly,
  }) => ref
      .read(saleFilterProvider.notifier)
      .set(
        SaleFilter(
          query: query ?? _f.query,
          date: date == null ? _f.date : date(),
          method: method == null ? _f.method : method(),
          creditOnly: creditOnly ?? _f.creditOnly,
        ),
      );

  Future<void> _pickDate(String today) async {
    final t = DateTime.parse(today);
    final picked = await showDatePicker(
      context: context,
      initialDate: t,
      firstDate: DateTime(2020),
      lastDate: t,
    );
    if (picked == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    _set(date: () => '${picked.year}-${two(picked.month)}-${two(picked.day)}');
  }

  Future<void> _action(_RowAction a, SaleSummary s) async {
    final l10n = AppLocalizations.of(context);
    switch (a) {
      case _RowAction.details:
        await showSideDrawer<void>(
          context,
          builder: (_) => SaleDetailDrawer(saleId: s.id),
        );
      case _RowAction.refund:
        final sale = await ref.read(salesRepositoryProvider).getSale(s.id);
        if (sale == null || !mounted) return;
        await showSideDrawer<bool>(
          context,
          dismissible: false,
          builder: (_) => DepositRefundDrawer(sale: sale),
        );
      case _RowAction.reverse:
        await showSideDrawer<bool>(
          context,
          dismissible: false,
          builder: (_) =>
              SaleReversalDrawer(saleId: s.id, title: l10n.salesReverse),
        );
      case _RowAction.returnSale:
        await showSideDrawer<bool>(
          context,
          dismissible: false,
          builder: (_) => SaleReturnDrawer(saleId: s.id),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final f = ref.watch(saleFilterProvider);
    final today = ref.watch(salesTodayProvider);
    final sales = ref.watch(salesListProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.moduleSales),
        actions: [
          IconButton(
            key: const Key('sales-review'),
            tooltip: l10n.reviewTitle,
            icon: const Icon(Icons.fact_check_outlined),
            onPressed: () => context.push(AppRoutes.salesReview),
          ),
          if (ref.watch(currentPreferencesProvider).mode == DisplayMode.owner)
            IconButton(
              key: const Key('sales-opening-deposits'),
              tooltip: l10n.openingTitle,
              icon: const Icon(Icons.inventory_outlined),
              onPressed: () => context.push(AppRoutes.openingDeposits),
            ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          key: const Key('sales-list'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverList.list(
                children: [
                  _DailyTotalsCard(date: today),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('sales-search'),
                    controller: _search,
                    decoration: InputDecoration(
                      labelText: l10n.salesSearch,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (t) {
                      _debounce?.cancel();
                      _debounce = Timer(
                        const Duration(milliseconds: 250),
                        () => _set(query: t.trim()),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        key: const Key('sales-filter-today'),
                        label: Text(l10n.salesToday),
                        selected: f.date == today,
                        onSelected: (_) => _set(date: () => today),
                      ),
                      ChoiceChip(
                        key: const Key('sales-filter-pick-date'),
                        avatar: const Icon(Icons.calendar_today, size: 20),
                        label: Text(
                          f.date != null && f.date != today
                              ? f.date!
                              : l10n.salesPickDate,
                        ),
                        selected: f.date != null && f.date != today,
                        onSelected: (_) => _pickDate(today),
                      ),
                      ChoiceChip(
                        key: const Key('sales-filter-all-dates'),
                        label: Text(l10n.salesAllDates),
                        selected: f.date == null,
                        onSelected: (_) => _set(date: () => null),
                      ),
                      ChoiceChip(
                        key: const Key('sales-filter-all-methods'),
                        label: Text(l10n.salesAll),
                        selected: f.method == null && !f.creditOnly,
                        onSelected: (_) =>
                            _set(method: () => null, creditOnly: false),
                      ),
                      for (final m in PaymentMethod.values)
                        ChoiceChip(
                          key: Key('sales-filter-${m.code}'),
                          label: Text(paymentLabel(l10n, m)),
                          selected: f.method == m && !f.creditOnly,
                          onSelected: (_) =>
                              _set(method: () => m, creditOnly: false),
                        ),
                      ChoiceChip(
                        key: const Key('sales-filter-credit'),
                        label: Text(l10n.salesFilterCredit),
                        selected: f.creditOnly,
                        onSelected: (_) =>
                            _set(method: () => null, creditOnly: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            switch (sales) {
              AsyncData(:final value) when value.isEmpty => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    l10n.salesEmpty,
                    key: const Key('sales-empty'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              AsyncData(:final value) => SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.builder(
                  itemCount: value.length,
                  itemBuilder: (context, i) => _SaleRow(
                    sale: value[i],
                    onAction: (a) => _action(a, value[i]),
                  ),
                ),
              ),
              _ => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _SaleRow extends StatelessWidget {
  const _SaleRow({required this.sale, required this.onAction});
  final SaleSummary sale;
  final ValueChanged<_RowAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: Key('sale-row-${sale.receiptNumber}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        minTileHeight: 72,
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        title: Text(
          '${receiptLabel(sale.receiptNumber)} · ${peso(sale.totalCentavos)}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            decoration: sale.reversed || sale.returned
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: Text(
          '${manilaTime(sale.postedAtUtc)} · '
          '${settlementLabel(l10n, sale.settlement) ?? methodLabel(l10n, sale.method)}'
          '${sale.customerName == null ? '' : ' · ${sale.customerName}'}'
          ' · ${sale.firstItem}'
          '${sale.lineCount > 1 ? ' +${sale.lineCount - 1}' : ''}'
          '${sale.reversed ? ' · ${l10n.salesReversed}' : ''}'
          '${sale.returned ? ' · ${l10n.salesReturned}' : ''}',
        ),
        onTap: () => onAction(_RowAction.details),
        trailing: PopupMenuButton<_RowAction>(
          key: Key('sale-row-menu-${sale.receiptNumber}'),
          tooltip: l10n.posMoreActions,
          iconSize: 32,
          onSelected: onAction,
          itemBuilder: (_) => [
            PopupMenuItem(
              key: const Key('sale-action-details'),
              value: _RowAction.details,
              height: 56,
              child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text(l10n.salesViewDetails),
              ),
            ),
            if (!sale.reversed && !sale.returned) ...[
              PopupMenuItem(
                key: const Key('sale-action-refund'),
                value: _RowAction.refund,
                height: 56,
                child: ListTile(
                  leading: const Icon(Icons.recycling),
                  title: Text(l10n.salesRefundDeposit),
                ),
              ),
              PopupMenuItem(
                key: const Key('sale-action-reverse'),
                value: _RowAction.reverse,
                height: 56,
                child: ListTile(
                  leading: const Icon(Icons.undo),
                  title: Text(l10n.salesReverse),
                ),
              ),
              PopupMenuItem(
                key: const Key('sale-action-return'),
                value: _RowAction.returnSale,
                height: 56,
                child: ListTile(
                  leading: const Icon(Icons.assignment_return),
                  title: Text(l10n.returnTitle),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DailyTotalsCard extends ConsumerWidget {
  const _DailyTotalsCard({required this.date});
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = ref.watch(dailyTotalsProvider(date)).value;
    if (t == null) return const SizedBox.shrink();
    Widget line(String label, int value, {Key? key, bool strong = false}) =>
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(label, style: theme.textTheme.titleMedium),
            Text(
              peso(value),
              key: key,
              style:
                  (strong
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.titleMedium)
                      ?.copyWith(fontWeight: strong ? FontWeight.w800 : null),
            ),
          ],
        );
    return Card(
      key: const Key('sales-daily'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                '${l10n.salesDailyTitle} · ${l10n.salesCount(t.saleCount)}',
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            line(
              l10n.salesNet,
              t.netRevenueCentavos,
              key: const Key('sales-daily-net'),
              strong: true,
            ),
            if (t.reversedRevenueCentavos > 0 || t.returnedRevenueCentavos > 0)
              line(l10n.salesGross, t.grossRevenueCentavos),
            if (t.reversedRevenueCentavos > 0)
              line(l10n.salesReversals, -t.reversedRevenueCentavos),
            if (t.returnedRevenueCentavos > 0)
              line(
                l10n.salesReturns,
                -t.returnedRevenueCentavos,
                key: const Key('sales-daily-returns'),
              ),
            line(
              l10n.salesCashNet,
              t.cashNetCentavos,
              key: const Key('sales-daily-cash'),
            ),
            line(
              l10n.salesGcashNet,
              t.gcashNetCentavos,
              key: const Key('sales-daily-gcash'),
            ),
            if (t.netDepositLiabilityCentavos != 0)
              line(
                l10n.salesDepositsHeld,
                t.netDepositLiabilityCentavos,
                key: const Key('sales-daily-deposits'),
              ),
          ],
        ),
      ),
    );
  }
}
