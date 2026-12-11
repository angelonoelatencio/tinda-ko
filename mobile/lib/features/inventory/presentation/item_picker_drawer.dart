import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';

/// Picks an active stock item by name, alias or barcode.
class ItemPickerDrawer extends ConsumerStatefulWidget {
  const ItemPickerDrawer({
    this.kinds,
    this.exclude = const {},
    this.productId,
    super.key,
  });

  final Set<InventoryItemKind>? kinds;
  final Set<String> exclude;

  /// Only items of this product (repack outputs).
  final String? productId;

  @override
  ConsumerState<ItemPickerDrawer> createState() => _ItemPickerDrawerState();
}

class _ItemPickerDrawerState extends ConsumerState<ItemPickerDrawer> {
  final _search = TextEditingController();
  late Future<List<InventoryItem>> _items = _load('');

  Future<List<InventoryItem>> _load(String q) async {
    final all = await ref
        .read(inventoryRepositoryProvider)
        .items(InventoryFilter(query: q, kinds: widget.kinds));
    return [
      for (final i in all)
        if (!widget.exclude.contains(i.id) &&
            (widget.productId == null || i.productId == widget.productId))
          i,
    ];
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.invPickItem,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            key: const Key('picker-search'),
            controller: _search,
            onChanged: (q) => setState(() {
              _items = _load(q);
            }),
            decoration: InputDecoration(
              labelText: l10n.searchLabel,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<InventoryItem>>(
            future: _items,
            builder: (context, snap) {
              final items = snap.data;
              if (items == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (items.isEmpty) {
                return Center(child: Text(l10n.invEmptySearch));
              }
              return ListView(
                key: const Key('picker-list'),
                children: [
                  for (final i in items)
                    ListTile(
                      key: Key('pick-${i.id}'),
                      minTileHeight: 64,
                      title: Text(
                        i.displayName,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        i.initialized
                            ? formatQuantity(
                                l10n,
                                i.balance.quantity,
                                i.dimension,
                              )
                            : statusLabel(l10n, i.status),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).pop(i),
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
