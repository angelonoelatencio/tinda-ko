import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/presentation/addons/addon_section.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../catalog/presentation/deposits/deposit_section.dart';
import '../../catalog/presentation/preview/line_preview_drawer.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/pricing.dart';
import '../domain/product_models.dart';
import 'product_photo.dart';
import 'product_providers.dart';

/// Product detail view. Read-only from the price lookup; from the product
/// list it also offers labeled Edit and Delete actions.
///
/// Works both as a Scaffold end drawer and inside `showSideDrawer`.
class ProductDetailDrawer extends ConsumerWidget {
  const ProductDetailDrawer({
    required this.productId,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final String productId;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final owner =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;
    final detail = ref.watch(productDetailProvider(productId));
    final favorites =
        ref.watch(favoriteVariantIdsProvider).value ?? const <String>{};
    final editable = onEdit != null;

    Widget body(ProductDetail p) => ListView(
      key: const Key('product-detail-list'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        if (p.photo != null) ...[
          Center(
            child: ProductPhoto(
              relativePath: p.photo!.relativePath,
              size: 160,
              semanticLabel: l10n.photoLabel,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(p.name, style: theme.textTheme.headlineSmall),
        const Divider(height: 32),
        _Field(
          label: l10n.fieldKind,
          value: [
            kindLabel(l10n, p.kind),
            if (p.chargeClass != null) chargeClassLabel(l10n, p.chargeClass!),
          ].join(' · '),
        ),
        _Field(label: l10n.fieldAlias, value: p.alias ?? '—'),
        // Automatic product code: owner details only, read-only.
        if (owner)
          KeyedSubtree(
            key: const Key('product-code'),
            child: _Field(label: l10n.fieldProductCode, value: p.sku),
          ),
        _Field(
          label: l10n.fieldCategory,
          value: p.categoryName ?? l10n.uncategorized,
        ),
        if (p.legacyCategory != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              l10n.legacyCategoryNote(p.legacyCategory!),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        _Field(label: l10n.fieldBaseUnit, value: unitLabel(l10n, p.baseUnit)),
        const Divider(height: 32),
        Semantics(
          header: true,
          child: Text(l10n.fieldPrices, style: theme.textTheme.titleMedium),
        ),
        for (final (i, v) in p.variants.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 16,
                          children: [
                            Text(v.label, style: theme.textTheme.titleMedium),
                            Text(
                              Centavos.formatPeso(v.sellingPriceCentavos),
                              style: AppTheme.priceStyle(context),
                            ),
                          ],
                        ),
                        if (v.pricing != null)
                          Text(
                            pricingModeLabel(l10n, v.pricing!.mode),
                            style: theme.textTheme.bodyMedium,
                          ),
                        if (p.kind != SellableKind.service)
                          Text(
                            '${l10n.fieldBarcode}: '
                            '${v.barcode ?? l10n.noBarcode}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        if (owner)
                          Text(
                            profitLine(l10n, v),
                            style: theme.textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  key: Key('favorite-$i'),
                  iconSize: 32,
                  tooltip: favorites.contains(v.id)
                      ? l10n.removeFavorite
                      : l10n.addFavorite,
                  isSelected: favorites.contains(v.id),
                  icon: const Icon(Icons.star_border),
                  selectedIcon: const Icon(Icons.star),
                  onPressed: () =>
                      ref.read(favoritesRepositoryProvider).toggle(v.id),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('detail-preview'),
          onPressed: () => showSideDrawer<void>(
            context,
            builder: (_) => LinePreviewDrawer(product: p),
          ),
          icon: const Icon(Icons.calculate_outlined),
          label: Text(l10n.previewAction),
        ),
        const Divider(height: 32),
        AddonSection(product: p, editable: editable),
        if (p.kind == SellableKind.merchandise) ...[
          const Divider(height: 32),
          DepositSection(product: p, editable: editable),
        ],
        const Divider(height: 32),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(child: Icon(Icons.info_outline)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.stockNotAvailable,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
        if (onEdit != null) ...[
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('detail-edit'),
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.editAction),
          ),
        ],
        if (onDelete != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('detail-delete'),
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.deleteAction),
          ),
        ],
      ],
    );

    return Drawer(
      width: width < 600 ? width : 420,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.detailsTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: detail.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(child: Text(l10n.loadError)),
                data: (p) =>
                    p == null ? Center(child: Text(l10n.errNotFound)) : body(p),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String unitLabel(AppLocalizations l10n, BaseUnit unit) => switch (unit) {
  BaseUnit.piece => l10n.unitPiece,
  BaseUnit.gram => l10n.unitGram,
  BaseUnit.milliliter => l10n.unitMilliliter,
};

/// "Cost ₱19.50 · Profit ₱3.50 · Margin 15.22%", or "profit unknown".
String profitLine(AppLocalizations l10n, VariantDetail v) {
  final cost = v.cost;
  if (cost == null) return l10n.profitUnknown;
  final e = ProfitEstimate.of(
    sellingPriceCentavos: v.sellingPriceCentavos,
    exactCost: cost.exactCost(v.baseQuantity),
  );
  final margin = e.marginBasisPoints;
  return l10n.profitSummary(
    Centavos.formatPeso(e.costCentavos!),
    Centavos.formatPeso(e.profitCentavos!),
    margin == null ? '—' : formatBasisPoints(margin),
  );
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(value, style: theme.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
