import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../scanner/presentation/barcode_scan_screen.dart';
import '../../settings/domain/app_preferences.dart';
import '../data/product_repository.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/product_models.dart';
import 'price_providers.dart';
import 'product_detail_drawer.dart';
import 'product_form_drawer.dart';

/// Price lookup (list view). Read-only: search, prices, and a per-product
/// actions menu. Details open in [ProductDetailDrawer].
class PriceListScreen extends ConsumerStatefulWidget {
  const PriceListScreen({super.key});

  @override
  ConsumerState<PriceListScreen> createState() => _PriceListScreenState();
}

class _PriceListScreenState extends ConsumerState<PriceListScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openDetails(String productId) {
    setState(() => _selectedId = productId);
    // The end drawer only exists after this rebuild, so open it next frame.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scaffoldKey.currentState?.openEndDrawer(),
    );
  }

  /// Scan → known code shows its item; unknown offers search or a new
  /// product with the code filled in; a deleted item's code cannot be sold.
  Future<void> _scanLookup() async {
    final code = await scanBarcode(context);
    if (code == null || !mounted) return;
    final match = await ref.read(productRepositoryProvider).findByBarcode(code);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (match) {
      case ActiveBarcodeMatch(:final productId):
        _openDetails(productId);
      case DeletedBarcodeMatch(:final productName):
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            key: const Key('lookup-deleted'),
            title: Text(l10n.lookupDeletedTitle),
            content: Text(l10n.lookupDeletedBody(productName)),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.close),
              ),
            ],
          ),
        );
      case UnknownBarcode():
        final choice = await showDialog<_UnknownChoice>(
          context: context,
          builder: (context) => AlertDialog(
            key: const Key('lookup-unknown'),
            title: Text(l10n.lookupUnknownTitle),
            content: Text(l10n.lookupUnknownBody(code)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              OutlinedButton(
                key: const Key('lookup-search'),
                onPressed: () =>
                    Navigator.of(context).pop(_UnknownChoice.search),
                child: Text(l10n.lookupSearch),
              ),
              FilledButton(
                key: const Key('lookup-new'),
                onPressed: () =>
                    Navigator.of(context).pop(_UnknownChoice.create),
                child: Text(l10n.lookupNewProduct),
              ),
            ],
          ),
        );
        if (!mounted) return;
        switch (choice) {
          case _UnknownChoice.search:
            _clearSearch();
            _searchFocus.requestFocus();
          case _UnknownChoice.create:
            await showSideDrawer<void>(
              context,
              dismissible: false,
              builder: (_) => ProductFormDrawer(initialBarcode: code),
            );
          case null:
            break;
        }
    }
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(priceSearchQueryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(priceSearchQueryProvider);
    final results = ref.watch(priceResultsProvider);
    final showOwnerDetails =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(l10n.modulePrices),
        actions: [
          IconButton(
            key: const Key('price-scan'),
            tooltip: l10n.scanTitle,
            iconSize: 32,
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _scanLookup,
          ),
        ],
      ),
      endDrawer: _selectedId == null
          ? null
          : ProductDetailDrawer(
              key: ValueKey(_selectedId),
              productId: _selectedId!,
            ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: Theme.of(context).textTheme.titleMedium,
                onChanged: ref.read(priceSearchQueryProvider.notifier).update,
                decoration: InputDecoration(
                  labelText: l10n.searchLabel,
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search, size: 28),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clearSearch,
                          icon: const Icon(Icons.clear),
                          onPressed: _clearSearch,
                        ),
                ),
              ),
            ),
            Expanded(
              child: results.when(
                data: (products) => products.isEmpty
                    ? _EmptyState(
                        message: query.trim().isEmpty
                            ? l10n.emptyCatalog
                            : l10n.noResults(query.trim()),
                      )
                    : ListView.separated(
                        key: const Key('price-results'),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: products.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => _ProductPriceCard(
                          product: products[i],
                          showOwnerDetails: showOwnerDetails,
                          onViewDetails: () =>
                              _openDetails(products[i].productId),
                        ),
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => _EmptyState(message: l10n.loadError),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _UnknownChoice { search, create }

class _ProductPriceCard extends StatelessWidget {
  const _ProductPriceCard({
    required this.product,
    required this.showOwnerDetails,
    required this.onViewDetails,
  });

  final ProductPriceView product;
  final bool showOwnerDetails;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final subtitle = [
      ?product.alias,
      if (showOwnerDetails) product.sku,
    ].join(' • ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: theme.textTheme.titleLarge),
                        if (subtitle.isNotEmpty)
                          Text(subtitle, style: theme.textTheme.bodyLarge),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<void>(
                  tooltip: l10n.productActions(product.name),
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (context) => [
                    PopupMenuItem<void>(
                      onTap: onViewDetails,
                      child: ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: Text(l10n.viewDetails),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final variant in product.variants)
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 4),
                child: VariantPriceRow(variant: variant),
              ),
          ],
        ),
      ),
    );
  }
}

/// One size and its price. Wraps onto two lines when space is short.
class VariantPriceRow extends StatelessWidget {
  const VariantPriceRow({super.key, required this.variant});

  final VariantPriceView variant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final price = Centavos.formatPeso(variant.sellingPriceCentavos);

    return MergeSemantics(
      child: Semantics(
        label: l10n.variantPriceSemantics(variant.label, price),
        excludeSemantics: true,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          children: [
            Text(variant.label, style: Theme.of(context).textTheme.titleMedium),
            Text(price, style: AppTheme.priceStyle(context)),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.search_off,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
