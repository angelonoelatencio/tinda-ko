import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_form_state.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';

/// Bilang ng Stock: enter what is on the shelf; the difference is posted.
/// The count is tied to the balance shown, so a stale count is refused.
class CountDrawer extends ConsumerStatefulWidget {
  const CountDrawer({required this.item, super.key});
  final InventoryItem item;

  @override
  ConsumerState<CountDrawer> createState() => _CountDrawerState();
}

class _CountDrawerState extends InventoryFormState<CountDrawer> {
  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();
  late List<QuantityUnit> _units;
  late QuantityUnit _unit;
  var _costMode = CostMode.unknown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _units = unitsFor(AppLocalizations.of(context), widget.item);
    _unit = _units.last;
  }

  @override
  void dispose() {
    _qty.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _counted {
    final v = int.tryParse(_qty.text.trim());
    if (v == null || v < 0) return null;
    try {
      return toBaseUnits(v, _unit.factor);
    } on StockException {
      return null;
    }
  }

  int? get _diff =>
      _counted == null ? null : _counted! - widget.item.balance.quantity;

  EnteredCost? get _surplusCost {
    final d = _diff;
    if (d == null || d <= 0) return null;
    return readCost(_costMode, _cost.text, d ~/ _unit.factor);
  }

  StockState? get _after {
    final d = _diff;
    if (d == null) return null;
    final s = widget.item.balance;
    try {
      if (d == 0) return s;
      if (d < 0) return s.apply(issueDelta(s, -d));
      final c = _surplusCost;
      return c == null
          ? null
          : s.apply(receiveDelta(d, costCentavos: c.centavos));
    } on StockException {
      return null;
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final counted = _counted;
    if (counted == null) return fail(l10n.invErrQuantity);
    final d = _diff!;
    if (d > 0 && _surplusCost == null) return fail(l10n.invErrCost);
    final item = widget.item;
    await submit(
      title: l10n.invCountTitle,
      body: l10n.invCountConfirm(
        formatQuantity(l10n, counted, item.dimension),
        formatSigned(l10n, d, item.dimension),
      ),
      action: () => ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.count(
              operationId: operationId,
              itemId: item.id,
              counted: counted,
              expectedBalanceVersion: item.balanceVersion,
              surplusCost: _surplusCost,
              notes: _note.text,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final d = _diff;
    return InventoryDrawerFrame(
      title: l10n.invCountTitle,
      saveLabel: l10n.invSaveCount,
      saving: saving,
      error: error,
      onSave: _save,
      children: [
        ItemHeader(item: widget.item),
        QuantityField(
          controller: _qty,
          units: _units,
          unit: _unit,
          label: l10n.invCountedNow,
          onUnit: (u) => setState(() => _unit = u),
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (d != null)
          Text(
            d == 0
                ? l10n.invCountMatches
                : l10n.invCountDifference(
                    formatSigned(l10n, d, widget.item.dimension),
                  ),
            key: const Key('count-diff'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        if (d != null && d > 0) ...[
          const SizedBox(height: 8),
          Text(l10n.invSurplusCostHint),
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
        NoteField(controller: _note),
      ],
    );
  }
}
