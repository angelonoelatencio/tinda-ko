import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_form_state.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';

/// Panimulang Stock: the first count of an item (may be zero). Once only;
/// later changes are receipts, counts or adjustments.
class OpeningDrawer extends ConsumerStatefulWidget {
  const OpeningDrawer({required this.item, super.key});
  final InventoryItem item;

  @override
  ConsumerState<OpeningDrawer> createState() => _OpeningDrawerState();
}

class _OpeningDrawerState extends InventoryFormState<OpeningDrawer> {
  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();
  late List<QuantityUnit> _units;
  late QuantityUnit _unit;
  var _costMode = CostMode.total;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _units = unitsFor(AppLocalizations.of(context), widget.item);
    _unit = _units.first;
  }

  @override
  void dispose() {
    _qty.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _count {
    final v = int.tryParse(_qty.text.trim());
    return v == null || v < 0 ? null : v;
  }

  int? get _base {
    final c = _count;
    if (c == null) return null;
    try {
      return toBaseUnits(c, _unit.factor);
    } on StockException {
      return null;
    }
  }

  EnteredCost? get _entered => _base == 0
      ? const EnteredCost.known(0)
      : readCost(_costMode, _cost.text, _count ?? 0);

  StockState? get _after {
    final q = _base;
    final c = _entered;
    if (q == null || c == null) return null;
    if (q == 0) return StockState.empty;
    try {
      return StockState.empty.apply(receiveDelta(q, costCentavos: c.centavos));
    } on StockException {
      return null;
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final q = _base;
    final cost = _entered;
    if (q == null) return fail(l10n.invErrQuantity);
    if (cost == null) return fail(l10n.invErrCost);
    final item = widget.item;
    await submit(
      title: l10n.invOpeningTitle,
      body: l10n.invOpeningConfirm(
        item.displayName,
        formatQuantity(l10n, q, item.dimension),
      ),
      action: () => ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.postOpening(
              operationId: operationId,
              notes: _note.text,
              lines: [OpeningLine(itemId: item.id, quantity: q, cost: cost)],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InventoryDrawerFrame(
      title: l10n.invOpeningTitle,
      saveLabel: l10n.invSaveOpening,
      saving: saving,
      error: error,
      onSave: _save,
      children: [
        ItemHeader(item: widget.item),
        Text(l10n.invOpeningHint, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 12),
        QuantityField(
          controller: _qty,
          units: _units,
          unit: _unit,
          label: l10n.invCountedNow,
          onUnit: (u) => setState(() => _unit = u),
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_base != 0)
          CostEntry(
            mode: _costMode,
            controller: _cost,
            unitLabel: _unit.label,
            onMode: (m) => setState(() => _costMode = m),
            onChanged: () => setState(() {}),
          ),
        const SizedBox(height: 12),
        StockPreview(item: widget.item, after: _after),
        NoteField(controller: _note),
      ],
    );
  }
}
