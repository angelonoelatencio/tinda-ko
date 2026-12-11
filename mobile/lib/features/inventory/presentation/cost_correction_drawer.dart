import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_form_state.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';

/// Pagwawasto ng Halaga (owner): gives stock with unknown cost a cost, or
/// corrects the carrying value. Quantities never change; a note is
/// required and the correction is its own document in the history.
class CostCorrectionDrawer extends ConsumerStatefulWidget {
  const CostCorrectionDrawer({required this.item, super.key});
  final InventoryItem item;

  @override
  ConsumerState<CostCorrectionDrawer> createState() =>
      _CostCorrectionDrawerState();
}

class _CostCorrectionDrawerState
    extends InventoryFormState<CostCorrectionDrawer> {
  late final _resolve = TextEditingController(
    text: widget.item.balance.unknown > 0
        ? '${widget.item.balance.unknown}'
        : '0',
  );
  final _value = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _resolve.dispose();
    _value.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _resolveQty {
    final v = int.tryParse(_resolve.text.trim());
    return v == null || v < 0 || v > widget.item.balance.unknown ? null : v;
  }

  /// New total value of the known-cost stock after the correction.
  int? get _newValue {
    final v = Centavos.tryParsePeso(_value.text.trim());
    return v == null || v < 0 ? null : v;
  }

  StockState? get _after {
    final r = _resolveQty;
    final v = _newValue;
    if (r == null || v == null) return null;
    final s = widget.item.balance;
    try {
      return s.apply(StockDelta(quantity: 0, unknown: -r, value: v - s.value));
    } on StockException {
      return null;
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final r = _resolveQty;
    final v = _newValue;
    if (r == null) return fail(l10n.invErrQuantity);
    if (v == null) return fail(l10n.invErrCost);
    if (_note.text.trim().isEmpty) return fail(l10n.invErrNoteRequired);
    final s = widget.item.balance;
    await submit(
      title: l10n.invCostCorrectionTitle,
      body: l10n.invCostCorrectionConfirm(
        Centavos.formatPeso(s.value),
        Centavos.formatPeso(v),
      ),
      action: () => ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.correctCost(
              operationId: operationId,
              itemId: widget.item.id,
              resolveUnknown: r,
              valueDelta: v - s.value,
              notes: _note.text,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = widget.item.balance;
    return InventoryDrawerFrame(
      title: l10n.invCostCorrectionTitle,
      saveLabel: l10n.invSaveCorrection,
      saving: saving,
      error: error,
      onSave: _save,
      children: [
        ItemHeader(item: widget.item),
        Text(l10n.invCostCorrectionHint),
        const SizedBox(height: 8),
        if (s.unknown > 0)
          TextField(
            key: const Key('correction-resolve'),
            controller: _resolve,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.invCostResolveQty(
                formatQuantity(l10n, s.unknown, widget.item.dimension),
              ),
              helperMaxLines: 2,
            ),
          ),
        TextField(
          key: const Key('correction-value'),
          controller: _value,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.invCostNewTotal,
            helperText: l10n.invCostCurrentTotal(Centavos.formatPeso(s.value)),
            prefixText: '₱ ',
          ),
        ),
        const SizedBox(height: 12),
        StockPreview(item: widget.item, after: _after),
        NoteField(controller: _note, label: l10n.invNoteRequired),
      ],
    );
  }
}
