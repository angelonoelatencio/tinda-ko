import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../inventory/domain/stock_math.dart';
import '../../products/domain/product_models.dart';
import '../../products/presentation/product_providers.dart';
import '../data/sales_catalog.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// One size the attendant can pick.
class _Pick {
  const _Pick(this.variantId, this.name, this.priceCentavos);
  final String variantId;
  final String name;
  final int priceCentavos;
}

/// Manual search with favorites first (empty search). Returns the picked
/// size's ID; picking never adds by itself — the POS decides whether the
/// item needs choices.
Future<String?> showProductSearchDrawer(BuildContext context) =>
    showSideDrawer<String>(
      context,
      builder: (_) => const ProductSearchDrawer(),
    );

class ProductSearchDrawer extends ConsumerStatefulWidget {
  const ProductSearchDrawer({super.key});

  @override
  ConsumerState<ProductSearchDrawer> createState() =>
      _ProductSearchDrawerState();
}

class _ProductSearchDrawerState extends ConsumerState<ProductSearchDrawer> {
  final _search = TextEditingController();
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChanged(String t) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 200),
      () => setState(() => _query = t.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: l10n.posSearch,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            key: const Key('pos-search-field'),
            controller: _search,
            autofocus: true,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: l10n.posSearch,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Expanded(child: _query.isEmpty ? const _Favorites() : _Results(_query)),
      ],
    );
  }
}

class _Favorites extends ConsumerWidget {
  const _Favorites();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final favs = ref.watch(favoritesProvider).value ?? const [];
    final picks = [
      for (final f in favs)
        _Pick(f.target.variantId, f.target.displayName, f.target.priceCentavos),
    ];
    return _PickList(
      picks: picks,
      header: picks.isEmpty ? null : l10n.moduleFavorites,
      empty: null,
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results(this.query);
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<ProductPriceView>>(
      stream: ref.watch(productRepositoryProvider).watchPriceViews(query),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final picks = [
          for (final p in snap.data!.take(50))
            for (final v in p.variants)
              _Pick(v.id, '${p.name} · ${v.label}', v.sellingPriceCentavos),
        ];
        return _PickList(picks: picks, empty: l10n.posNoResults);
      },
    );
  }
}

class _PickList extends ConsumerWidget {
  const _PickList({required this.picks, this.header, this.empty});
  final List<_Pick> picks;
  final String? header;
  final String? empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    if (picks.isEmpty) {
      return empty == null
          ? const SizedBox.shrink()
          : Center(child: Text(empty!, style: theme.textTheme.titleMedium));
    }
    final hints =
        ref
            .watch(stockHintsProvider(picks.map((p) => p.variantId).join(',')))
            .value ??
        const <String, StockHint>{};
    return ListView(
      key: const Key('pos-search-results'),
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Semantics(
              header: true,
              child: Text(header!, style: theme.textTheme.titleMedium),
            ),
          ),
        for (final p in picks)
          ListTile(
            key: Key('pos-pick-${p.variantId}'),
            minTileHeight: 64,
            title: Text(p.name, style: theme.textTheme.titleMedium),
            subtitle: _hintText(context, hints[p.variantId]),
            trailing: Text(
              peso(p.priceCentavos),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () => Navigator.of(context).pop(p.variantId),
          ),
      ],
    );
  }

  Widget? _hintText(BuildContext context, StockHint? h) {
    final l10n = AppLocalizations.of(context);
    if (h == null || h.status == null) return null;
    final text = switch (h.status!) {
      StockStatus.uninitialized => l10n.posNoStockSetup,
      StockStatus.out => l10n.invStatusOut,
      _ =>
        h.availableUnits == null ? null : l10n.posStockLeft(h.availableUnits!),
    };
    return text == null ? null : Text(text);
  }
}
