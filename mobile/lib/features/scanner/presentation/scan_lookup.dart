import 'package:material_ui/material_ui.dart';

import '../../products/data/product_repository.dart';
import '../../products/domain/product_models.dart';
import '../domain/scan_feedback.dart';
import 'barcode_scan_screen.dart';
import 'scan_lookup_panel.dart';

/// What happened to the scanned code in this scanner session.
enum ScanSaved { none, registered, linked }

/// A looked-up code: an active item (with its product), a deleted item, or
/// an unknown code.
class ScanLookupResult {
  const ScanLookupResult(
    this.match, {
    this.product,
    this.variantId,
    this.saved = ScanSaved.none,
  });

  final BarcodeMatch match;
  final ProductDetail? product;
  final String? variantId;
  final ScanSaved saved;

  /// The scanned size, when the code belongs to an active item.
  VariantDetail? get variant {
    final p = product;
    if (p == null) return null;
    for (final v in p.variants) {
      if (v.id == variantId) return v;
    }
    return null;
  }

  ScanTone get tone => variant != null ? ScanTone.found : ScanTone.unknown;
}

/// Looks [code] up offline (all equivalent forms; leading zeros kept).
Future<ScanLookupResult> resolveScan(
  ProductRepository repo,
  String code, {
  ScanSaved saved = ScanSaved.none,
}) async {
  final match = await repo.findByBarcode(code);
  if (match case ActiveBarcodeMatch(:final productId, :final variantId)) {
    return ScanLookupResult(
      match,
      product: await repo.getProduct(productId),
      variantId: variantId,
      saved: saved,
    );
  }
  return ScanLookupResult(match);
}

/// Opens the scanner straight from the dashboard: scan → beep → item and
/// price, or options for an unknown code. Closing returns to the caller.
Future<void> openScanLookup(BuildContext context, ProductRepository repo) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => BarcodeScanScreen<ScanLookupResult>(
          resolver: ScanResolver<ScanLookupResult>(
            resolve: (code) => resolveScan(repo, code),
            toneOf: (r) => r.tone,
            panel: (context, code, result, controls) => ScanLookupPanel(
              code: code,
              result: result,
              controls: controls,
              repository: repo,
            ),
          ),
        ),
      ),
    );
