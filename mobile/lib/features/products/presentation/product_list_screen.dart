import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../data/product_repository.dart';
import '../domain/product_models.dart';
import 'product_delete_dialog.dart';
import 'product_detail_drawer.dart';
import 'product_form_drawer.dart';
import 'product_photo.dart';
import 'product_providers.dart';

/// Paninda: the product list. Landing page of product management.
class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openDetails(String productId) => showSideDrawer<void>(
    context,
    builder: (context) => ProductDetailDrawer(
      productId: productId,
      onEdit: () {
        Navigator.of(context).pop();
        _openEdit(productId);
      },
      onDelete: () async {
        final detail = await ref
            .read(productRepositoryProvider)
            .getProduct(productId);
        if (detail == null || !context.mounted) return;
        Navigator.of(context).pop();
        if (mounted) await confirmDeleteProduct(this.context, ref, detail);
      },
    ),
  );

  Future<void> _openCreate() => showSideDrawer<void>(
    context,
    dismissible: false,
    builder: (_) => const ProductFormDrawer(),
  );

  Future<void> _openEdit(String productId) async {
    final detail = await ref
        .read(productRepositoryProvider)
        .getProduct(productId);
    if (detail == null || !mounted) return;
    await showSideDrawer<void>(
      context,
      dismissible: false,
      builder: (_) => ProductFormDrawer(existing: detail),
    );
  }

  Future<void> _delete(String productId) async {
    final detail = await ref
        .read(productRepositoryProvider)
        .getProduct(productId);
    if (detail == null || !mounted) return;
    await confirmDeleteProduct(context, ref, detail);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(productListQueryProvider);
    final notifier = ref.read(productListQueryProvider.notifier);
    final results = ref.watch(productListProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productsTitle),
        actions: [
          IconButton(
            key: const Key('open-categories'),
            tooltip: l10n.categoriesTitle,
            icon: const Icon(Icons.category_outlined),
            onPressed: () => context.push(AppRoutes.categories),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-product'),
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: Text(l10n.addProduct),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                key: const Key('product-search'),
                controller: _search,
                onChanged: notifier.setText,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: l10n.searchLabel,
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clearSearch,
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _search.clear();
                            notifier.setText('');
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 56,
              child: ListView(
                key: const Key('kind-filter'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final (label, kind) in [
                    (l10n.allKinds, null),
                    for (final k in SellableKind.values)
                      (
                        k == SellableKind.service
                            ? l10n.servicesTitle
                            : kindLabel(l10n, k),
                        k,
                      ),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        key: Key('kind-${kind?.code ?? 'all'}'),
                        label: Text(label),
                        selected: query.kind == kind,
                        onSelected: (_) => notifier.setKind(kind),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 56,
              child: ListView(
                key: const Key('category-filter'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final (label, filter) in [
                    (l10n.allCategories, CategoryFilter.all),
                    (l10n.uncategorized, CategoryFilter.uncategorized),
                    for (final c in categories)
                      (c.name, CategoryFilter.only(c.id)),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(label),
                        selected: query.filter == filter,
                        onSelected: (_) => notifier.setFilter(filter),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: results.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => _Message(l10n.loadError),
                data: (products) {
                  if (products.isEmpty) {
                    return _Message(
                      query.text.trim().isEmpty && query.isUnfiltered
                          ? l10n.productsEmpty
                          : l10n.noResults(query.text.trim()),
                    );
                  }
                  return ListView.separated(
                    key: const Key('product-list'),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => _ProductCard(
                      product: products[i],
                      onOpen: () => _openDetails(products[i].productId),
                      onEdit: () => _openEdit(products[i].productId),
                      onDelete: () => _delete(products[i].productId),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Action { view, edit, delete }

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductPriceView product;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = product.variants.take(2).toList();
    final more = product.variants.length - shown.length;
    final prices = [
      for (final v in shown)
        '${v.label} ${Centavos.formatPeso(v.sellingPriceCentavos)}',
    ].join(' · ');
    final category =
        product.categoryName ?? product.legacyCategory ?? l10n.uncategorized;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductPhoto(relativePath: product.photoPath, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: theme.textTheme.titleMedium),
                    Text(
                      category,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      more > 0 ? '$prices  ${l10n.moreVariants(more)}' : prices,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_Action>(
                tooltip: l10n.productActions(product.name),
                iconSize: 28,
                onSelected: (a) => switch (a) {
                  _Action.view => onOpen(),
                  _Action.edit => onEdit(),
                  _Action.delete => onDelete(),
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _Action.view,
                    child: ListTile(
                      leading: const Icon(Icons.visibility_outlined),
                      title: Text(l10n.viewDetails),
                    ),
                  ),
                  PopupMenuItem(
                    value: _Action.edit,
                    child: ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(l10n.editAction),
                    ),
                  ),
                  PopupMenuItem(
                    value: _Action.delete,
                    child: ListTile(
                      leading: const Icon(Icons.delete_outline),
                      title: Text(l10n.deleteAction),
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

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
  );
}
