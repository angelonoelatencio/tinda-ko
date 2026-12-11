import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/centavos.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/presentation/product_detail_drawer.dart';
import '../../data/favorites_repository.dart';
import '../catalog_providers.dart';

enum _FavoriteAction { view, up, down, remove }

/// Paborito: the store's quick list, in the owner's order. Items that were
/// deleted are not shown.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final favorites = ref.watch(favoritesProvider);
    final repo = ref.read(favoritesRepositoryProvider);

    void onAction(_FavoriteAction a, FavoriteView f) => switch (a) {
      _FavoriteAction.view => showSideDrawer<void>(
        context,
        builder: (_) => ProductDetailDrawer(productId: f.target.productId),
      ),
      _FavoriteAction.up => repo.move(f.id, -1),
      _FavoriteAction.down => repo.move(f.id, 1),
      _FavoriteAction.remove => repo.toggle(f.target.variantId),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTitle)),
      body: SafeArea(
        child: favorites.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.loadError)),
          data: (list) => list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.favoritesEmpty,
                      key: const Key('favorites-empty'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                )
              : ListView.separated(
                  key: const Key('favorites-list'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final f = list[i];
                    return Card(
                      child: ListTile(
                        key: Key('favorite-row-$i'),
                        minVerticalPadding: 12,
                        title: Text(
                          f.target.productName,
                          style: theme.textTheme.titleLarge,
                        ),
                        subtitle: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 16,
                          children: [
                            Text(
                              f.target.variantLabel,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              Centavos.formatPeso(f.target.priceCentavos),
                              style: AppTheme.priceStyle(context),
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton<_FavoriteAction>(
                          key: Key('favorite-menu-$i'),
                          tooltip: l10n.productActions(f.target.productName),
                          iconSize: 28,
                          onSelected: (a) => onAction(a, f),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: _FavoriteAction.view,
                              child: ListTile(
                                leading: const Icon(Icons.info_outline),
                                title: Text(l10n.viewDetails),
                              ),
                            ),
                            if (i > 0)
                              PopupMenuItem(
                                value: _FavoriteAction.up,
                                child: ListTile(
                                  leading: const Icon(Icons.arrow_upward),
                                  title: Text(l10n.moveUp),
                                ),
                              ),
                            if (i < list.length - 1)
                              PopupMenuItem(
                                value: _FavoriteAction.down,
                                child: ListTile(
                                  leading: const Icon(Icons.arrow_downward),
                                  title: Text(l10n.moveDown),
                                ),
                              ),
                            PopupMenuItem(
                              value: _FavoriteAction.remove,
                              child: ListTile(
                                leading: const Icon(Icons.star_outline),
                                title: Text(l10n.removeFavorite),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
