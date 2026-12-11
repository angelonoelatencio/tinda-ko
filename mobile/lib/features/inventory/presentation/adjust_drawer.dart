import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_form_state.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';

/// Pagwawasto ng Stock: damage, expiry, loss, supplier return, found stock
/// or other (note required). Removed stock leaves at its average cost;
/// found stock needs a cost or an explicit "unknown".
class AdjustDrawer extends ConsumerStatefulWidget {
  const AdjustDrawer({required this.item, super.key});
  final InventoryItem item;

  @override
  ConsumerState<AdjustDrawer> createState() => _AdjustDrawerState();
}

class _AdjustDrawerState extends InventoryFormState<AdjustDrawer> {
  static const _reasons = [
    AdjustmentReason.damage,
    AdjustmentReason.expiry,
    AdjustmentReason.loss,
    AdjustmentReason.supplierReturn,
    AdjustmentReason.found,
    AdjustmentReason.other,
  ];

  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();
  late List<QuantityUnit> _units;
  late QuantityUnit _unit;
  var _reason = AdjustmentReason.damage;
  var _otherAdds = false;
  var _costMode = CostMode.unknown;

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

  bool get _adds =>
      _reason.adds || (_reason == AdjustmentReason.other && _otherAdds);

  int? get _base {
    final v = readQuantity(_qty.text);
    if (v == null) return null;
    try {
      return toBaseUnits(v, _unit.factor);
    } on StockException {
      return null;
    }
  }

  EnteredCost? get _entered => _adds
      ? readCost(_costMode, _cost.text, readQuantity(_qty.text) ?? 0)
      : null;

  StockState? get _after {
    final q = _base;
    if (q == null) return null;
    final s = widget.item.balance;
    try {
      if (!_adds) return s.apply(issueDelta(s, q));
      final c = _entered;
      return c == null
          ? null
          : s.apply(receiveDelta(q, costCentavos: c.centavos));
    } on StockException {
      return null;
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final q = _base;
    if (q == null) return fail(l10n.invErrQuantity);
    if (_adds && _entered == null) return fail(l10n.invErrCost);
    if (_reason == AdjustmentReason.other && _note.text.trim().isEmpty) {
      return fail(l10n.invErrNoteRequired);
    }
    final item = widget.item;
    final signed = _adds ? q : -q;
    await submit(
      title: l10n.invAdjustTitle,
      body: l10n.invAdjustConfirm(
        reasonLabel(l10n, _reason),
        formatSigned(l10n, signed, item.dimension),
        item.displayName,
      ),
      destructive: !_adds,
      action: () => ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.adjust(
              operationId: operationId,
              itemId: item.id,
              quantity: signed,
              reason: _reason,
              cost: _entered,
              notes: _note.text,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return InventoryDrawerFrame(
      title: l10n.invAdjustTitle,
      saveLabel: l10n.invSaveAdjustment,
      saving: saving,
      error: error,
      onSave: _save,
      children: [
        ItemHeader(item: widget.item),
        Text(l10n.invReasonTitle, style: theme.textTheme.titleMedium),
        RadioGroup<AdjustmentReason>(
          groupValue: _reason,
          onChanged: (r) => setState(() => _reason = r ?? _reason),
          child: Column(
            children: [
              for (final r in _reasons)
                RadioListTile(
                  key: Key('reason-${r.code}'),
                  value: r,
                  title: Text(reasonLabel(l10n, r)),
                  subtitle: Text(
                    r.adds
                        ? l10n.invAdds
                        : r.removes
                        ? l10n.invRemoves
                        : l10n.invEitherWay,
                  ),
                ),
            ],
          ),
        ),
        if (_reason == AdjustmentReason.other)
          SwitchListTile(
            key: const Key('adjust-adds'),
            value: _otherAdds,
            onChanged: (v) => setState(() => _otherAdds = v),
            title: Text(_otherAdds ? l10n.invAdds : l10n.invRemoves),
          ),
        const SizedBox(height: 8),
        QuantityField(
          controller: _qty,
          units: _units,
          unit: _unit,
          label: _adds ? l10n.invQuantityToAdd : l10n.invQuantityToRemove,
          onUnit: (u) => setState(() => _unit = u),
          onChanged: () => setState(() {}),
        ),
        if (_adds) ...[
          const SizedBox(height: 8),
          CostEntry(
            mode: _costMode,
            controller: _cost,
            unitLabel: _unit.label,
            onMode: (m) => setState(() => _costMode = m),
            onChanged: () => setState(() {}),
          ),
        ],
        const SizedBox(height: 12),
        StockPreview(item: widget.item, after: _after),
        NoteField(
          controller: _note,
          label: _reason == AdjustmentReason.other
              ? l10n.invNoteRequired
              : null,
        ),
      ],
    );
  }
}
