import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import 'inventory_detail_drawer.dart';
import 'inventory_providers.dart';
import 'opening_drawer.dart';
import 'pool_form_drawer.dart';
import 'stock_in_drawer.dart';

String setupReasonText(AppLocalizations l10n, StockSetupReason r) =>
    switch (r) {
      StockSetupReason.noPool => l10n.invSetupNoPool,
      StockSetupReason.notCounted => l10n.invSetupNotCounted,
      StockSetupReason.inactive => l10n.invSetupInactive,
      StockSetupReason.zeroStock => l10n.invSetupZero,
    };

IconData _reasonIcon(StockSetupReason r) => switch (r) {
  StockSetupReason.noPool => Icons.add_box_outlined,
  StockSetupReason.notCounted => Icons.fact_check_outlined,
  StockSetupReason.inactive => Icons.block,
  StockSetupReason.zeroStock => Icons.remove_shopping_cart_outlined,
};

/// Runs the next setup step for [entry] with the existing Day 3 drawers:
/// a new pool (own or shared stock, chosen explicitly) and then its first
/// count, a first count, switching a pool back on, or a stock in. Nothing
/// is posted without the seller saving each drawer; nothing is sold.
Future<void> runStockSetup(
  BuildContext context,
  WidgetRef ref,
  StockSetupEntry entry,
) async {
  final repo = ref.read(inventoryRepositoryProvider);
  Future<Object?> drawer(Widget child) =>
      showSideDrawer<Object?>(context, builder: (_) => child);
  switch (entry.reason) {
    case StockSetupReason.noPool:
      final created = await drawer(
        PoolFormDrawer(
          initialProductId: entry.productId,
          initialVariantId: entry.variantIds.length == 1
              ? entry.variantIds.single
              : null,
        ),
      );
      if (created is! String || !context.mounted) return;
      final item = await repo.getItem(created);
      if (item != null && !item.initialized && context.mounted) {
        await drawer(OpeningDrawer(item: item));
      }
    case StockSetupReason.notCounted:
      final item = await repo.getItem(entry.itemId!);
      if (item != null && context.mounted) {
        await drawer(OpeningDrawer(item: item));
      }
    case StockSetupReason.inactive:
      final item = await repo.getItem(entry.itemId!);
      if (item != null && context.mounted) {
        await drawer(PoolFormDrawer(existing: item));
      }
    case StockSetupReason.zeroStock:
      final item = await repo.getItem(entry.itemId!);
      if (item != null && context.mounted) {
        await drawer(StockInDrawer(initial: item));
      }
  }
}

/// "I-set ang Stock": tracked products that cannot be sold yet, with the
/// reason and the next step. Reached from Imbentaryo and from the POS.
class StockSetupScreen extends ConsumerStatefulWidget {
  const StockSetupScreen({this.initialQuery = '', super.key});

  final String initialQuery;

  @override
  ConsumerState<StockSetupScreen> createState() => _StockSetupScreenState();
}

class _StockSetupScreenState extends ConsumerState<StockSetupScreen> {
  late final _search = TextEditingController(text: widget.initialQuery);
  late Future<List<StockSetupEntry>> _entries = _load();

  Future<List<StockSetupEntry>> _load() =>
      ref.read(inventoryRepositoryProvider).setupQueue(query: _search.text);

  void _reload() => setState(() => _entries = _load());

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _run(StockSetupEntry e) async {
    await runStockSetup(context, ref, e);
    if (mounted) _reload();
  }

  Future<void> _details(StockSetupEntry e) async {
    await showSideDrawer<void>(
      context,
      dismissible: true,
      builder: (_) => InventoryDetailDrawer(itemId: e.itemId!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.invSetupTitle)),
      body: SafeArea(
        child: CustomScrollView(
          key: const Key('setup-list'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  key: const Key('setup-search'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: l10n.searchLabel,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (_) => _reload(),
                ),
              ),
            ),
            FutureBuilder<List<StockSetupEntry>>(
              future: _entries,
              builder: (context, snap) {
                final list = snap.data;
                if (list == null) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }
                if (list.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.invSetupEmpty,
                        key: const Key('setup-empty'),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList.list(
                    children: [
                      for (final (i, e) in list.indexed)
                        Card(
                          key: Key('setup-row-$i'),
                          child: ListTile(
                            minTileHeight: 72,
                            leading: Icon(_reasonIcon(e.reason), size: 32),
                            title: Text(
                              e.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${setupReasonText(l10n, e.reason)}\n'
                              '${e.sizes.join(' · ')}',
                              key: Key('setup-reason-$i'),
                            ),
                            isThreeLine: true,
                            onTap: () => _run(e),
                            trailing: PopupMenuButton<String>(
                              key: Key('setup-menu-$i'),
                              tooltip: l10n.posMoreActions,
                              onSelected: (a) =>
                                  a == 'details' ? _details(e) : _run(e),
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  key: const Key('setup-action-run'),
                                  value: 'run',
                                  child: Text(switch (e.reason) {
                                    StockSetupReason.noPool =>
                                      l10n.invSetupAction,
                                    StockSetupReason.notCounted =>
                                      l10n.invOpeningTitle,
                                    StockSetupReason.inactive =>
                                      l10n.invSetupTurnOn,
                                    StockSetupReason.zeroStock =>
                                      l10n.invStockInTitle,
                                  }),
                                ),
                                if (e.itemId != null)
                                  PopupMenuItem(
                                    key: const Key('setup-action-details'),
                                    value: 'details',
                                    child: Text(l10n.viewDetails),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
