import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/data/product_repository.dart';
import '../../products/presentation/product_providers.dart';
import '../../scanner/presentation/barcode_scan_screen.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_form_state.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';
import 'item_picker_drawer.dart';

/// One draft line of a receipt.
class _Line {
  _Line(this.item, this.unit);
  final InventoryItem item;
  QuantityUnit unit;
  final qty = TextEditingController();
  final cost = TextEditingController();
  var costMode = CostMode.total;

  void dispose() {
    qty.dispose();
    cost.dispose();
  }

  int? get units => readQuantity(qty.text);

  int? get base {
    final u = units;
    if (u == null) return null;
    try {
      return toBaseUnits(u, unit.factor);
    } on StockException {
      return null;
    }
  }

  EnteredCost? get entered => readCost(costMode, cost.text, units ?? 0);
}

/// Dagdag Stock (multi-line): add items by search or by scanning, enter
/// quantity and cost per line, then post them together. Lines stay while
/// the scanner is open; closing with lines asks before discarding.
class StockInDrawer extends ConsumerStatefulWidget {
  const StockInDrawer({this.initial, super.key});
  final InventoryItem? initial;

  @override
  ConsumerState<StockInDrawer> createState() => _StockInDrawerState();
}

class _StockInDrawerState extends InventoryFormState<StockInDrawer> {
  final _lines = <_Line>[];
  final _reference = TextEditingController();
  final _note = TextEditingController();
  var _startAtZero = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lines.isEmpty && widget.initial != null) {
      _add(widget.initial!);
    }
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.dispose();
    }
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  void _add(InventoryItem item, {String? variantId}) {
    final units = unitsFor(AppLocalizations.of(context), item);
    final unit = units.firstWhere(
      (u) => u.variantId == variantId,
      orElse: () => units.first,
    );
    setState(() => _lines.add(_Line(item, unit)));
  }

  Future<void> _pick() async {
    final item = await showSideDrawer<InventoryItem>(
      context,
      builder: (_) => const ItemPickerDrawer(),
    );
    if (item != null && mounted) _add(item);
  }

  Future<void> _scan() async {
    final l10n = AppLocalizations.of(context);
    final code = await scanBarcode(context);
    if (code == null || !mounted) return;
    final match = await ref.read(productRepositoryProvider).findByBarcode(code);
    if (!mounted) return;
    if (match case ActiveBarcodeMatch(:final variantId)) {
      final item = await ref
          .read(inventoryRepositoryProvider)
          .itemForVariant(variantId);
      if (!mounted) return;
      if (item != null) return _add(item, variantId: variantId);
      return fail(l10n.invScanNoPool);
    }
    fail(
      match is DeletedBarcodeMatch
          ? l10n.invScanDeleted
          : l10n.invScanUnknownUseScanner,
    );
  }

  Future<bool> _confirmDiscard() async {
    if (_lines.isEmpty || saving) return true;
    final l10n = AppLocalizations.of(context);
    return showConfirmDialog(
      context,
      title: l10n.invDiscardTitle,
      body: l10n.invDiscardBody,
      confirmLabel: l10n.invDiscard,
      cancelLabel: l10n.invKeepEditing,
      destructive: true,
    );
  }

  Future<void> _close() async {
    if (await _confirmDiscard() && mounted) Navigator.of(context).pop();
  }

  bool get _needsStart => _lines.any((l) => !l.item.initialized);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_lines.isEmpty) return fail(l10n.invAddLineFirst);
    final receipt = <ReceiptLine>[];
    for (final l in _lines) {
      final q = l.base;
      final c = l.entered;
      if (q == null) {
        return fail(l10n.invLineError(l.item.displayName, l10n.invErrQuantity));
      }
      if (c == null) {
        return fail(l10n.invLineError(l.item.displayName, l10n.invErrCost));
      }
      receipt.add(
        ReceiptLine(
          itemId: l.item.id,
          quantity: q,
          cost: c,
          variantId: l.unit.variantId,
        ),
      );
    }
    if (_needsStart && !_startAtZero) return fail(l10n.invNeedsOpening);
    final total = receipt.fold<int>(0, (s, r) => s + (r.cost.centavos ?? 0));
    await submit(
      title: l10n.invStockInTitle,
      body: [
        for (final l in _lines)
          '${l.item.displayName}: +${l.qty.text.trim()} ${l.unit.label}',
        l10n.invKnownCostTotal(Centavos.formatPeso(total)),
        if (receipt.any((r) => !r.cost.isKnown)) l10n.invSomeCostUnknown,
      ].join('\n'),
      action: () => ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.receive(
              operationId: operationId,
              lines: receipt,
              reference: _reference.text,
              notes: _note.text,
              startAtZero: _startAtZero,
            ),
          ),
    );
  }

  StockState? _afterOf(_Line l) {
    final q = l.base;
    final c = l.entered;
    if (q == null || c == null) return null;
    try {
      var s = l.item.balance;
      // Earlier lines for the same item count too.
      for (final o in _lines.takeWhile((o) => o != l)) {
        if (o.item.id == l.item.id && o.base != null && o.entered != null) {
          s = s.apply(receiveDelta(o.base!, costCentavos: o.entered!.centavos));
        }
      }
      return s.apply(receiveDelta(q, costCentavos: c.centavos));
    } on StockException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return PopScope(
      canPop: _lines.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: InventoryDrawerFrame(
        title: l10n.invStockInTitle,
        listKey: const Key('stock-in-list'),
        saveLabel: l10n.invSaveStockIn,
        saveKey: const Key('stock-in-save'),
        saving: saving,
        error: error,
        onSave: _save,
        onClose: _close,
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  key: const Key('stock-in-scan'),
                  onPressed: saving ? null : _scan,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                  ),
                  icon: const Icon(Icons.qr_code_scanner, size: 32),
                  label: Text(l10n.homeScanBarcode),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('stock-in-add'),
                  onPressed: saving ? null : _pick,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                  ),
                  icon: const Icon(Icons.search),
                  label: Text(l10n.invAddItem),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_lines.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.invNoLines, style: theme.textTheme.bodyLarge),
            ),
          for (final (i, l) in _lines.indexed)
            Card(
              key: Key('stock-in-line-$i'),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.item.displayName,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.invRemoveLine,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() {
                            _lines.removeAt(i).dispose();
                          }),
                        ),
                      ],
                    ),
                    QuantityField(
                      fieldKey: Key('stock-in-qty-$i'),
                      controller: l.qty,
                      units: unitsFor(l10n, l.item),
                      unit: l.unit,
                      label: l10n.invQuantityToAdd,
                      onUnit: (u) => setState(() => l.unit = u),
                      onChanged: () => setState(() {}),
                    ),
                    CostEntry(
                      fieldKey: Key('stock-in-cost-$i'),
                      mode: l.costMode,
                      controller: l.cost,
                      unitLabel: l.unit.label,
                      onMode: (m) => setState(() => l.costMode = m),
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    StockPreview(item: l.item, after: _afterOf(l)),
                  ],
                ),
              ),
            ),
          if (_needsStart)
            CheckboxListTile(
              key: const Key('stock-in-start-zero'),
              value: _startAtZero,
              onChanged: (v) => setState(() => _startAtZero = v ?? false),
              title: Text(l10n.invStartAtZero),
              subtitle: Text(l10n.invStartAtZeroHint),
            ),
          TextField(
            key: const Key('stock-in-reference'),
            controller: _reference,
            maxLength: 80,
            decoration: InputDecoration(labelText: l10n.invSupplierReference),
          ),
          NoteField(controller: _note),
        ],
      ),
    );
  }
}
