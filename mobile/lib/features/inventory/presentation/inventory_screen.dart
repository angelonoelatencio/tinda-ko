import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/presentation/product_providers.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_actions.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';
import 'pool_form_drawer.dart';
import 'stock_in_drawer.dart';
import 'stock_in_scan.dart';
import 'valuation_drawer.dart';

/// Imbentaryo: the stock list (landing page) with the main stock actions.
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setFilter(InventoryFilter f) =>
      ref.read(inventoryFilterProvider.notifier).set(f);

  Future<void> _scanStockIn() => openStockInScanner(
    context,
    ref.read(productRepositoryProvider),
    ref.read(inventoryRepositoryProvider),
  );

  Future<void> _stockInList() => showSideDrawer<Object?>(
    context,
    dismissible: false,
    builder: (_) => const StockInDrawer(),
  );

  Future<void> _create() => showSideDrawer<String>(
    context,
    dismissible: false,
    builder: (_) => const PoolFormDrawer(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final f = ref.watch(inventoryFilterProvider);
    final items = ref.watch(inventoryListProvider);
    final owner =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;

    InventoryFilter copy({
      String? query,
      StockStatus? status,
      Set<InventoryItemKind>? kinds,
      bool clearStatus = false,
      bool clearKinds = false,
    }) => InventoryFilter(
      query: query ?? f.query,
      status: clearStatus ? null : status ?? f.status,
      kinds: clearKinds ? null : kinds ?? f.kinds,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.moduleInventory),
        actions: [
          IconButton(
            key: const Key('inv-setup'),
            tooltip: l10n.invSetupTitle,
            icon: const Icon(Icons.playlist_add_check),
            onPressed: () => context.push(AppRoutes.inventorySetup),
          ),
          IconButton(
            key: const Key('inv-history'),
            tooltip: l10n.invHistoryTitle,
            icon: const Icon(Icons.history),
            onPressed: () => context.push(AppRoutes.inventoryHistory(null)),
          ),
          if (owner)
            IconButton(
              key: const Key('inv-valuation'),
              tooltip: l10n.invValuationTitle,
              icon: const Icon(Icons.account_balance_wallet_outlined),
              onPressed: () => showSideDrawer<void>(
                context,
                builder: (_) => const ValuationDrawer(),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('inv-new'),
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: Text(l10n.invNewItem),
      ),
      body: SafeArea(
        child: CustomScrollView(
          key: const Key('inventory-list'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverList.list(
                children: [
                  FilledButton.icon(
                    key: const Key('inv-stock-in-scan'),
                    onPressed: _scanStockIn,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(80),
                    ),
                    icon: const Icon(Icons.qr_code_scanner, size: 40),
                    label: Text(
                      l10n.invStockInScan,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('inv-stock-in-list'),
                          onPressed: _stockInList,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(64),
                          ),
                          icon: const Icon(Icons.playlist_add),
                          label: Text(l10n.invStockInTitle),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('inv-low'),
                          onPressed: () => _setFilter(
                            f.status == StockStatus.low
                                ? copy(clearStatus: true)
                                : copy(status: StockStatus.low),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(64),
                          ),
                          icon: const Icon(Icons.warning_amber),
                          label: Text(l10n.invStatusLow),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('inv-search'),
                    controller: _search,
                    onChanged: (q) => _setFilter(copy(query: q)),
                    decoration: InputDecoration(
                      labelText: l10n.searchLabel,
                      hintText: l10n.searchHint,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 56,
                child: ListView(
                  key: const Key('inv-status-filter'),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final s in <StockStatus?>[null, ...StockStatus.values])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          key: Key('inv-status-${s?.name ?? 'all'}'),
                          label: Text(
                            s == null ? l10n.allKinds : statusLabel(l10n, s),
                          ),
                          selected: f.status == s,
                          onSelected: (_) => _setFilter(
                            s == null
                                ? copy(clearStatus: true)
                                : copy(status: s),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 56,
                child: ListView(
                  key: const Key('inv-kind-filter'),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final k in <InventoryItemKind?>[
                      null,
                      ...InventoryItemKind.values,
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          key: Key('inv-kind-${k?.code ?? 'all'}'),
                          label: Text(
                            k == null ? l10n.allKinds : kindLabel(l10n, k),
                          ),
                          selected: k == null
                              ? f.kinds == null
                              : f.kinds?.contains(k) == true,
                          onSelected: (_) => _setFilter(
                            k == null
                                ? copy(clearKinds: true)
                                : copy(kinds: {k}),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ...items.when(
              loading: () => [
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (_, _) => [
                SliverFillRemaining(child: Center(child: Text(l10n.loadError))),
              ],
              data: (list) => list.isEmpty
                  ? [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              f.query.isEmpty &&
                                      f.status == null &&
                                      f.kinds == null
                                  ? l10n.invEmpty
                                  : l10n.invEmptySearch,
                              key: const Key('inv-empty'),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ),
                      ),
                    ]
                  : [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        sliver: SliverList.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) =>
                              _ItemCard(item: list[i], owner: owner),
                        ),
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.owner});
  final InventoryItem item;
  final bool owner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizes =
        item.variants.length > 1 || item.variants.any((v) => v.perUnit > 1);
    return Card(
      key: Key('inv-item-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => runInventoryAction(context, item, InventoryAction.details),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.displayName, style: theme.textTheme.titleMedium),
                    if (item.kind != InventoryItemKind.product)
                      Text(
                        kindLabel(l10n, item.kind),
                        style: theme.textTheme.bodyMedium,
                      ),
                    if (item.initialized)
                      Text(
                        formatQuantity(
                          l10n,
                          item.balance.quantity,
                          item.dimension,
                        ),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    if (sizes && item.initialized)
                      Text(
                        availabilityText(item),
                        style: theme.textTheme.bodyLarge,
                      ),
                    StatusChip(status: item.status),
                    if (!item.active) Text(l10n.invInactive),
                  ],
                ),
              ),
              PopupMenuButton<InventoryAction>(
                key: Key('inv-menu-${item.id}'),
                tooltip: l10n.invItemActions(item.displayName),
                iconSize: 28,
                onSelected: (a) => runInventoryAction(context, item, a),
                itemBuilder: (_) => [
                  for (final a in InventoryAction.forItem(item, owner: owner))
                    PopupMenuItem(
                      key: Key('inv-action-${a.name}'),
                      value: a,
                      child: ListTile(
                        leading: Icon(a.icon),
                        title: Text(a.label(l10n)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
