import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/data/product_repository.dart';
import '../../products/presentation/product_detail_drawer.dart';
import '../../products/presentation/product_form_drawer.dart';
import 'barcode_scan_screen.dart';
import 'link_barcode_drawer.dart';
import 'scan_lookup.dart';

/// The result shown under the camera after a dashboard scan.
class ScanLookupPanel extends StatelessWidget {
  const ScanLookupPanel({
    required this.code,
    required this.result,
    required this.controls,
    required this.repository,
    super.key,
  });

  final String code;
  final ScanLookupResult result;
  final ScanControls<ScanLookupResult> controls;
  final ProductRepository repository;

  Future<void> _register(BuildContext context) async {
    final id = await showSideDrawer<String>(
      context,
      dismissible: false,
      builder: (_) => ProductFormDrawer(initialBarcode: code),
    );
    if (id == null) return;
    controls.replace(
      await resolveScan(repository, code, saved: ScanSaved.registered),
    );
  }

  Future<void> _link(BuildContext context) async {
    final linked = await showSideDrawer<bool>(
      context,
      builder: (_) => LinkBarcodeDrawer(code: code),
    );
    if (linked != true) return;
    controls.replace(
      await resolveScan(repository, code, saved: ScanSaved.linked),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final product = result.product;
    final variant = result.variant;

    Widget done() => TextButton(
      key: const Key('scan-done'),
      onPressed: controls.close,
      child: Text(l10n.scanDone),
    );
    Widget scanAgain({bool primary = false}) => primary
        ? FilledButton.icon(
            key: const Key('scan-again'),
            onPressed: controls.scanAgain,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.scanAgain),
          )
        : OutlinedButton.icon(
            key: const Key('scan-again'),
            onPressed: controls.scanAgain,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.scanAgain),
          );
    const gap = SizedBox(height: 12);

    if (product != null && variant != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (result.saved != ScanSaved.none) ...[
            Semantics(
              liveRegion: true,
              child: Row(
                key: const Key('scan-saved'),
                children: [
                  Icon(Icons.check_circle, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.saved == ScanSaved.registered
                          ? l10n.scanRegistered
                          : l10n.scanLinked,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
            gap,
          ],
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  product.name,
                  key: const Key('scan-result-name'),
                  style: theme.textTheme.headlineSmall,
                ),
                Text(
                  '${l10n.scanResultSize}: ${variant.label}',
                  key: const Key('scan-result-size'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(l10n.scanResultPrice, style: theme.textTheme.bodyLarge),
                Text(
                  Centavos.formatPeso(variant.sellingPriceCentavos),
                  key: const Key('scan-result-price'),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  l10n.scanResultBarcode(variant.barcode ?? code),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          gap,
          if (result.saved != ScanSaved.none)
            FilledButton.icon(
              key: const Key('scan-another'),
              onPressed: controls.scanAgain,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(l10n.scanAnotherProduct),
            )
          else
            scanAgain(primary: true),
          gap,
          OutlinedButton.icon(
            key: const Key('scan-details'),
            onPressed: () => showSideDrawer<void>(
              context,
              builder: (_) => ProductDetailDrawer(productId: product.id),
            ),
            icon: const Icon(Icons.info_outline),
            label: Text(l10n.scanFullDetails),
          ),
          done(),
        ],
      );
    }

    if (result.match case DeletedBarcodeMatch(:final productName)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.lookupDeletedTitle,
              key: const Key('scan-deleted'),
              style: theme.textTheme.headlineSmall,
            ),
          ),
          Text(
            '${l10n.lookupDeletedBody(productName)} '
            '${l10n.scanDeletedNoRegister}',
            style: theme.textTheme.titleMedium,
          ),
          gap,
          scanAgain(primary: true),
          done(),
        ],
      );
    }

    // Unknown code.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.lookupUnknownTitle,
            key: const Key('scan-unknown'),
            style: theme.textTheme.headlineSmall,
          ),
        ),
        Text(l10n.lookupUnknownBody(code), style: theme.textTheme.titleMedium),
        gap,
        FilledButton.icon(
          key: const Key('scan-register'),
          onPressed: () => _register(context),
          icon: const Icon(Icons.add),
          label: Text(l10n.scanRegister),
        ),
        gap,
        OutlinedButton.icon(
          key: const Key('scan-link'),
          onPressed: () => _link(context),
          icon: const Icon(Icons.link),
          label: Text(l10n.scanLinkExisting),
        ),
        gap,
        scanAgain(),
        done(),
      ],
    );
  }
}
