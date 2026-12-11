import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../products/domain/product_models.dart';
import '../../products/presentation/product_providers.dart';
import '../domain/inventory_models.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';

/// Which product sizes use this supply or these empty bottles. Supplies
/// are only previewed today; Day 4 checkout deducts them on a sale.
class LinksDrawer extends ConsumerStatefulWidget {
  const LinksDrawer({required this.item, super.key});
  final InventoryItem item;

  @override
  ConsumerState<LinksDrawer> createState() => _LinksDrawerState();
}

typedef _Row = ({String id, int version, String variantId, int perUnit});

class _LinksDrawerState extends ConsumerState<LinksDrawer> {
  late Future<List<(_Row, String)>> _rows = _load();
  String? _error;

  bool get _container => widget.item.kind == InventoryItemKind.container;

  Future<List<(_Row, String)>> _load() async {
    final repo = ref.read(inventoryRepositoryProvider);
    final rows = <_Row>[];
    if (_container) {
      for (final c in await repo.containerLinks()) {
        if (c.containerItemId != widget.item.id) continue;
        rows.add((
          id: c.id,
          version: c.version,
          variantId: c.variantId,
          perUnit: c.perUnit,
        ));
      }
    } else {
      for (final s in await repo.supplyLinks()) {
        if (s.itemId != widget.item.id) continue;
        rows.add((
          id: s.id,
          version: s.version,
          variantId: s.variantId,
          perUnit: s.perUnit,
        ));
      }
    }
    return [
      for (final r in rows)
        (r, await repo.variantName(r.variantId) ?? r.variantId),
    ];
  }

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showSideDrawer<(String, String)>(
      context,
      builder: (_) => _VariantPickerDrawer(includeServices: !_container),
    );
    if (picked == null || !mounted) return;
    final per = _container ? 1 : await _askPerUnit(picked.$2);
    if (per == null || !mounted) return;
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => _container
                ? l.linkContainer(
                    variantId: picked.$1,
                    containerItemId: widget.item.id,
                    perUnit: per,
                  )
                : l.linkSupply(
                    variantId: picked.$1,
                    itemId: widget.item.id,
                    perUnit: per,
                  ),
          );
      setState(() {
        _error = null;
        _rows = _load();
      });
    } on Object catch (e) {
      setState(() => _error = inventoryErrorText(l10n, e));
    }
  }

  Future<int?> _askPerUnit(String name) async {
    final l10n = AppLocalizations.of(context);
    final c = TextEditingController(text: '1');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.invSupplyPerUnitTitle(name)),
        content: TextField(
          key: const Key('links-per-unit'),
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            suffixText: baseUnitName(l10n, widget.item.dimension),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final v = int.tryParse(c.text);
    c.dispose();
    return ok == true && v != null && v > 0 ? v : null;
  }

  Future<void> _remove(_Row r, String name) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.invUnlinkTitle,
      body: l10n.invUnlinkBody(name),
      confirmLabel: l10n.invUnlink,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => _container
                ? l.unlinkContainer(r.id, expectedVersion: r.version)
                : l.unlinkSupply(r.id, expectedVersion: r.version),
          );
      setState(() {
        _rows = _load();
      });
    } on Object catch (e) {
      setState(() => _error = inventoryErrorText(l10n, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: _container
              ? l10n.invContainerLinksTitle
              : l10n.invSupplyLinksTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _container ? l10n.invContainerLinksHint : l10n.invSupplyLinksHint,
            style: theme.textTheme.bodyLarge,
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _error!,
              key: const Key('links-error'),
              style: TextStyle(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Expanded(
          child: FutureBuilder<List<(_Row, String)>>(
            future: _rows,
            builder: (context, snap) {
              final rows = snap.data;
              if (rows == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (rows.isEmpty) return Center(child: Text(l10n.invNoLinks));
              return ListView(
                key: const Key('links-list'),
                children: [
                  for (final (r, name) in rows)
                    ListTile(
                      minTileHeight: 64,
                      title: Text(name, style: theme.textTheme.titleMedium),
                      subtitle: Text(
                        l10n.invUsesPerUnit(
                          formatQuantity(
                            l10n,
                            r.perUnit,
                            widget.item.dimension,
                          ),
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: l10n.invUnlink,
                        icon: const Icon(Icons.link_off),
                        onPressed: () => _remove(r, name),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const Key('links-add'),
            onPressed: _add,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
            ),
            icon: const Icon(Icons.add_link),
            label: Text(l10n.invAddLink),
          ),
        ),
      ],
    );
  }
}

/// Picks a product size; returns (variantId, "Product · size").
class _VariantPickerDrawer extends ConsumerStatefulWidget {
  const _VariantPickerDrawer({required this.includeServices});
  final bool includeServices;

  @override
  ConsumerState<_VariantPickerDrawer> createState() =>
      _VariantPickerDrawerState();
}

class _VariantPickerDrawerState extends ConsumerState<_VariantPickerDrawer> {
  final _search = TextEditingController();
  late Stream<List<ProductPriceView>> _items = _watch('');

  Stream<List<ProductPriceView>> _watch(String q) => ref
      .read(productRepositoryProvider)
      .watchPriceViews(
        q,
        kinds: widget.includeServices
            ? const {SellableKind.merchandise, SellableKind.service}
            : const {SellableKind.merchandise},
      );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.invPickSize,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            key: const Key('variant-search'),
            controller: _search,
            onChanged: (q) => setState(() {
              _items = _watch(q);
            }),
            decoration: InputDecoration(
              labelText: l10n.searchLabel,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ProductPriceView>>(
            stream: _items,
            builder: (context, snap) {
              final items = snap.data;
              if (items == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                children: [
                  for (final p in items)
                    for (final v in p.variants)
                      ListTile(
                        key: Key('variant-${v.id}'),
                        minTileHeight: 64,
                        title: Text('${p.name} · ${v.label}'),
                        onTap: () =>
                            Navigator.of(context)
                                .pop((v.id, '${p.name} · ${v.label}')),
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
