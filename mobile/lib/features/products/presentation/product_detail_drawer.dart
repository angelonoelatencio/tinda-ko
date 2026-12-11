import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product_models.dart';

/// Read-only product detail view, shown as an end drawer from the price list.
class ProductDetailDrawer extends StatelessWidget {
  const ProductDetailDrawer({super.key, required this.product});

  final ProductPriceView product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;

    return Drawer(
      width: width < 400 ? width * 0.9 : 360,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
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
            const SizedBox(height: 8),
            Text(product.name, style: theme.textTheme.headlineSmall),
            const Divider(height: 32),
            _Field(label: l10n.fieldAlias, value: product.alias ?? '—'),
            _Field(label: l10n.fieldSku, value: product.sku),
            _Field(label: l10n.fieldCategory, value: product.category ?? '—'),
            _Field(
              label: l10n.fieldBaseUnit,
              value: _unitLabel(l10n, product.baseUnit),
            ),
            const Divider(height: 32),
            Semantics(
              header: true,
              child: Text(l10n.fieldPrices, style: theme.textTheme.titleMedium),
            ),
            for (final v in product.variants)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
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
                      Text(
                        '${l10n.fieldBarcode}: ${v.barcode ?? l10n.noBarcode}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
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
          ],
        ),
      ),
    );
  }

  static String _unitLabel(AppLocalizations l10n, BaseUnit unit) =>
      switch (unit) {
        BaseUnit.piece => l10n.unitPiece,
        BaseUnit.gram => l10n.unitGram,
        BaseUnit.milliliter => l10n.unitMilliliter,
      };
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
