import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../products/data/product_repository.dart';
import '../../products/presentation/product_form_drawer.dart';
import '../../scanner/domain/scan_feedback.dart';
import '../../scanner/presentation/barcode_scan_screen.dart';
import '../../scanner/presentation/link_barcode_drawer.dart';
import '../../scanner/presentation/scan_lookup.dart';
import '../data/inventory_ledger.dart';
import '../data/inventory_repository.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';
import 'pool_form_drawer.dart';

/// A code scanned for stock-in: the product lookup plus the stock item of
/// the scanned size, and what was saved for it in this scanner session.
class StockScanResult {
  const StockScanResult(this.lookup, {this.item, this.savedText});

  final ScanLookupResult lookup;
  final InventoryItem? item;

  /// "+12 × 1 bote" after a save; null before.
  final String? savedText;

  bool get tracked {
    final p = lookup.product;
    return p != null &&
        p.kind == SellableKind.merchandise &&
        InventoryLedger.trackedPolicies.contains(p.stockPolicy.code);
  }

  /// One beep only for a size whose stock can be received.
  ScanTone get tone =>
      lookup.variant != null && tracked ? ScanTone.found : ScanTone.unknown;
}

Future<StockScanResult> resolveStockScan(
  ProductRepository products,
  InventoryRepository inventory,
  String code, {
  String? savedText,
}) async {
  final lookup = await resolveScan(products, code);
  final variantId = lookup.variant?.id;
  final item = variantId == null
      ? null
      : await inventory.itemForVariant(variantId);
  return StockScanResult(lookup, item: item, savedText: savedText);
}

/// Dagdag Stock by barcode: scan → beep → enter quantity and cost → Save.
/// The scan itself never posts. Unknown codes can be registered or linked
/// and then stocked in without leaving the scanner.
Future<void> openStockInScanner(
  BuildContext context,
  ProductRepository products,
  InventoryRepository inventory,
) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => BarcodeScanScreen<StockScanResult>(
      resolver: ScanResolver<StockScanResult>(
        resolve: (code) => resolveStockScan(products, inventory, code),
        toneOf: (r) => r.tone,
        panel: (context, code, result, controls) => _StockScanPanel(
          key: ValueKey(
            '$code-${result.savedText}-${result.item?.balanceVersion}',
          ),
          code: code,
          result: result,
          controls: controls,
          reload: ({savedText}) =>
              resolveStockScan(products, inventory, code, savedText: savedText),
        ),
      ),
    ),
  ),
);

class _StockScanPanel extends ConsumerStatefulWidget {
  const _StockScanPanel({
    required this.code,
    required this.result,
    required this.controls,
    required this.reload,
    super.key,
  });

  final String code;
  final StockScanResult result;
  final ScanControls<StockScanResult> controls;
  final Future<StockScanResult> Function({String? savedText}) reload;

  @override
  ConsumerState<_StockScanPanel> createState() => _StockScanPanelState();
}

class _StockScanPanelState extends ConsumerState<_StockScanPanel> {
  final _operationId = newOperationId();
  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _reference = TextEditingController();
  var _costMode = CostMode.total;
  var _startAtZero = false;

  /// Entry unit; the scanned size until the owner picks another.
  QuantityUnit? _picked;

  QuantityUnit get _unit =>
      _picked ??
      QuantityUnit(_size!.label, _size!.perUnit, variantId: _size!.variantId);
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _qty.dispose();
    _cost.dispose();
    _reference.dispose();
    super.dispose();
  }

  PoolVariant? get _size {
    final item = widget.result.item;
    final id = widget.result.lookup.variantId;
    if (item == null) return null;
    for (final v in item.variants) {
      if (v.variantId == id) return v;
    }
    return null;
  }

  StockState? _after() {
    final item = widget.result.item!;
    final n = readQuantity(_qty.text);
    final c = readCost(_costMode, _cost.text, n ?? 0);
    if (n == null || c == null) return null;
    try {
      return item.balance.apply(
        receiveDelta(toBaseUnits(n, _unit.factor), costCentavos: c.centavos),
      );
    } on StockException {
      return null;
    }
  }

  Future<void> _register() async {
    final id = await showSideDrawer<String>(
      context,
      dismissible: false,
      builder: (_) => ProductFormDrawer(initialBarcode: widget.code),
    );
    if (id != null) widget.controls.replace(await widget.reload());
  }

  Future<void> _link() async {
    final ok = await showSideDrawer<bool>(
      context,
      builder: (_) => LinkBarcodeDrawer(code: widget.code),
    );
    if (ok == true) widget.controls.replace(await widget.reload());
  }

  Future<void> _setUpStock() async {
    final lookup = widget.result.lookup;
    final id = await showSideDrawer<String>(
      context,
      dismissible: false,
      builder: (_) => PoolFormDrawer(
        initialProductId: lookup.product!.id,
        initialVariantId: lookup.variantId,
      ),
    );
    if (id != null) widget.controls.replace(await widget.reload());
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final item = widget.result.item!;
    final unit = _unit;
    final n = readQuantity(_qty.text);
    final cost = readCost(_costMode, _cost.text, n ?? 0);
    if (n == null) return setState(() => _error = l10n.invErrQuantity);
    if (cost == null) return setState(() => _error = l10n.invErrCost);
    if (!item.initialized && !_startAtZero) {
      return setState(() => _error = l10n.invNeedsOpening);
    }
    final text = '+$n × ${unit.label}';
    final ok = await showConfirmDialog(
      context,
      title: l10n.invStockInTitle,
      body: l10n.invScanConfirm(text, item.displayName),
      confirmLabel: l10n.invConfirmPost,
      cancelLabel: l10n.cancel,
    );
    if (!ok || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.receive(
              operationId: _operationId,
              startAtZero: _startAtZero,
              reference: _reference.text,
              lines: [
                ReceiptLine(
                  itemId: item.id,
                  quantity: toBaseUnits(n, unit.factor),
                  cost: cost,
                  variantId: unit.variantId,
                ),
              ],
            ),
          );
      widget.controls.replace(await widget.reload(savedText: text));
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = inventoryErrorText(l10n, e);
        });
      }
    }
  }

  Widget _button(
    Key key,
    String label,
    VoidCallback? onPressed, {
    bool primary = false,
    IconData? icon,
  }) {
    final style = (primary ? FilledButton.styleFrom : OutlinedButton.styleFrom)(
      minimumSize: const Size.fromHeight(64),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: primary
          ? FilledButton.icon(
              key: key,
              onPressed: onPressed,
              style: style,
              icon: Icon(icon ?? Icons.check),
              label: Text(label),
            )
          : OutlinedButton.icon(
              key: key,
              onPressed: onPressed,
              style: style,
              icon: Icon(icon ?? Icons.chevron_right),
              label: Text(label),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = widget.result;
    final lookup = r.lookup;
    final c = widget.controls;
    final done = _button(
      const Key('scan-done'),
      l10n.scanDone,
      c.close,
      icon: Icons.home_outlined,
    );
    final again = _button(
      const Key('scan-again'),
      l10n.scanAgain,
      c.scanAgain,
      icon: Icons.qr_code_scanner,
    );
    final title = theme.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
    );

    if (lookup.match is DeletedBarcodeMatch) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        key: const Key('stock-scan-deleted'),
        children: [
          Text(l10n.invScanDeleted, style: theme.textTheme.titleLarge),
          again,
          done,
        ],
      );
    }
    if (lookup.variant == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        key: const Key('stock-scan-unknown'),
        children: [
          Text(
            l10n.invScanUnknown(widget.code),
            style: theme.textTheme.titleLarge,
          ),
          _button(
            const Key('scan-register'),
            l10n.scanRegister,
            _register,
            primary: true,
            icon: Icons.add,
          ),
          _button(
            const Key('scan-link'),
            l10n.scanLinkExisting,
            _link,
            icon: Icons.link,
          ),
          again,
          done,
        ],
      );
    }
    final name = '${lookup.product!.name} · ${lookup.variant!.label}';
    if (!r.tracked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        key: const Key('stock-scan-untracked'),
        children: [
          Text(name, style: title),
          Text(l10n.invScanNotTracked, style: theme.textTheme.titleMedium),
          again,
          done,
        ],
      );
    }
    final item = r.item;
    if (item == null || _size == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        key: const Key('stock-scan-no-pool'),
        children: [
          Text(name, style: title),
          Text(l10n.invScanNoPool, style: theme.textTheme.titleMedium),
          _button(
            const Key('stock-scan-setup'),
            l10n.invSetUpStock,
            _setUpStock,
            primary: true,
            icon: Icons.inventory_2_outlined,
          ),
          again,
          done,
        ],
      );
    }
    if (r.savedText != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        key: const Key('stock-scan-saved'),
        children: [
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.invScanSaved(r.savedText!),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
          Text(name, style: theme.textTheme.titleMedium),
          Text(
            l10n.invPreviewNow(
              formatQuantity(l10n, item.balance.quantity, item.dimension),
            ),
            key: const Key('stock-scan-now'),
            style: title,
          ),
          _button(
            const Key('scan-another'),
            l10n.scanAnotherProduct,
            c.scanAgain,
            primary: true,
            icon: Icons.qr_code_scanner,
          ),
          done,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      key: const Key('stock-scan-entry'),
      children: [
        Semantics(header: true, child: Text(name, style: title)),
        Text(
          item.initialized
              ? l10n.invPreviewNow(
                  formatQuantity(l10n, item.balance.quantity, item.dimension),
                )
              : l10n.invStatusUninitialized,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        QuantityField(
          controller: _qty,
          units: unitsFor(l10n, item),
          unit: _unit,
          label: l10n.invQuantityToAdd,
          onUnit: (u) => setState(() => _picked = u),
          onChanged: () => setState(() {}),
        ),
        CostEntry(
          mode: _costMode,
          controller: _cost,
          unitLabel: _unit.label,
          onMode: (m) => setState(() => _costMode = m),
          onChanged: () => setState(() {}),
        ),
        if (!item.initialized)
          CheckboxListTile(
            key: const Key('stock-in-start-zero'),
            value: _startAtZero,
            onChanged: (v) => setState(() => _startAtZero = v ?? false),
            title: Text(l10n.invStartAtZero),
            subtitle: Text(l10n.invStartAtZeroHint),
          ),
        TextField(
          controller: _reference,
          maxLength: 80,
          decoration: InputDecoration(labelText: l10n.invSupplierReference),
        ),
        StockPreview(item: item, after: _after()),
        if (_error != null)
          Text(
            _error!,
            key: const Key('inv-error'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        _button(
          const Key('stock-scan-save'),
          l10n.invSaveStockIn,
          _saving ? null : _save,
          primary: true,
        ),
        again,
        done,
      ],
    );
  }
}
