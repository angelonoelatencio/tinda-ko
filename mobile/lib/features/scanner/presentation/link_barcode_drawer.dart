import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../products/domain/product_errors.dart';
import '../../products/domain/product_models.dart';
import '../../products/presentation/product_error_text.dart';
import '../../products/presentation/product_providers.dart';

/// Picks an existing product size for a scanned, unknown barcode. Services
/// are not listed (they have no barcode). Returns true once linked.
class LinkBarcodeDrawer extends ConsumerStatefulWidget {
  const LinkBarcodeDrawer({required this.code, super.key});

  final String code;

  @override
  ConsumerState<LinkBarcodeDrawer> createState() => _LinkBarcodeDrawerState();
}

class _LinkBarcodeDrawerState extends ConsumerState<LinkBarcodeDrawer> {
  static const _eligible = {SellableKind.merchandise, SellableKind.charge};

  final _search = TextEditingController();
  late Stream<List<ProductPriceView>> _items = _watch('');
  String? _error;
  bool _saving = false;

  Stream<List<ProductPriceView>> _watch(String query) => ref
      .read(productRepositoryProvider)
      .watchPriceViews(query, kinds: _eligible);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _choose(ProductPriceView p, VariantPriceView v) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final item = '${p.name} · ${v.label}';
    final ok = await showConfirmDialog(
      context,
      title: l10n.linkTitle,
      body: [
        l10n.linkConfirmBody(widget.code, item),
        if (v.barcode case final old? when old.isNotEmpty)
          l10n.linkCurrentBarcode(old),
      ].join('\n\n'),
      confirmLabel: l10n.linkConfirm,
      cancelLabel: l10n.cancel,
    );
    if (!ok || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final repo = ref.read(productRepositoryProvider);
    try {
      final detail = await repo.getProduct(p.productId);
      if (detail == null) {
        throw const ProductException(ProductErrorCode.notFound);
      }
      await repo.linkBarcode(
        productId: p.productId,
        variantId: v.id,
        code: widget.code,
        expectedVersion: detail.version,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ProductException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = productErrorText(l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.linkTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.linkHint(widget.code),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('link-search'),
                controller: _search,
                textInputAction: TextInputAction.search,
                onChanged: (q) => setState(() => _items = _watch(q)),
                decoration: InputDecoration(
                  labelText: l10n.searchLabel,
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    key: const Key('link-error'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ProductPriceView>>(
            stream: _items,
            builder: (context, snapshot) {
              final items = snapshot.data;
              if (items == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (items.isEmpty) {
                return Center(
                  child: Text(l10n.linkEmpty, key: const Key('link-empty')),
                );
              }
              return ListView(
                key: const Key('link-list'),
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  for (final p in items)
                    for (final v in p.variants)
                      ListTile(
                        key: Key('link-${v.id}'),
                        minTileHeight: 64,
                        enabled: !_saving,
                        title: Text(
                          '${p.name} · ${v.label}',
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          (v.barcode?.isNotEmpty ?? false)
                              ? l10n.linkCurrentBarcode(v.barcode!)
                              : l10n.linkNoBarcode,
                        ),
                        trailing: Text(
                          Centavos.formatPeso(v.sellingPriceCentavos),
                          style: theme.textTheme.titleMedium,
                        ),
                        onTap: () => _choose(p, v),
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
