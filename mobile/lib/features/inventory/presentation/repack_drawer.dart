import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_form_state.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';
import 'item_picker_drawer.dart';

class _Output {
  _Output(this.item, this.unit);
  final InventoryItem item;
  QuantityUnit unit;
  final count = TextEditingController();

  /// Source base units per output base unit, when dimensions differ.
  final per = TextEditingController();

  void dispose() {
    count.dispose();
    per.dispose();
  }
}

/// Paghahati at Pagbabalot: turns bulk stock into smaller packs (e.g. 5 L
/// oil → 20 × 250 mL bottles), optionally using tracked packaging. Source
/// = outputs + explicit waste; no unexplained loss or extra output.
class RepackDrawer extends ConsumerStatefulWidget {
  const RepackDrawer({required this.source, super.key});
  final InventoryItem source;

  @override
  ConsumerState<RepackDrawer> createState() => _RepackDrawerState();
}

class _RepackDrawerState extends InventoryFormState<RepackDrawer> {
  final _qty = TextEditingController();
  final _waste = TextEditingController(text: '0');
  final _packQty = TextEditingController();
  final _note = TextEditingController();
  late List<QuantityUnit> _units;
  late QuantityUnit _unit;
  final _outputs = <_Output>[];
  InventoryItem? _packaging;

  InventoryItem get _src => widget.source;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _units = unitsFor(AppLocalizations.of(context), _src);
    _unit = _units.first;
  }

  @override
  void dispose() {
    for (final o in _outputs) {
      o.dispose();
    }
    _qty.dispose();
    _waste.dispose();
    _packQty.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _addOutput() async {
    final item = await showSideDrawer<InventoryItem>(
      context,
      builder: (_) => ItemPickerDrawer(
        productId: _src.productId,
        kinds: const {
          InventoryItemKind.product,
          InventoryItemKind.finished,
          InventoryItemKind.supply,
        },
        exclude: {_src.id, ..._outputs.map((o) => o.item.id)},
      ),
    );
    if (item == null || !mounted) return;
    final units = unitsFor(AppLocalizations.of(context), item);
    setState(() => _outputs.add(_Output(item, units.first)));
  }

  Future<void> _pickPackaging() async {
    final item = await showSideDrawer<InventoryItem>(
      context,
      builder: (_) => ItemPickerDrawer(
        kinds: const {InventoryItemKind.supply},
        exclude: {_src.id, ..._outputs.map((o) => o.item.id)},
      ),
    );
    if (item != null && mounted) setState(() => _packaging = item);
  }

  int? get _sourceBase {
    final v = readQuantity(_qty.text);
    if (v == null) return null;
    try {
      return toBaseUnits(v, _unit.factor);
    } on StockException {
      return null;
    }
  }

  RepackLine? _line(_Output o) {
    final c = readQuantity(o.count.text);
    if (c == null) return null;
    final same = o.item.dimension == _src.dimension;
    final per = same ? 1 : readQuantity(o.per.text);
    if (per == null) return null;
    try {
      return RepackLine(
        itemId: o.item.id,
        quantity: toBaseUnits(c, o.unit.factor),
        sourcePerUnit: per,
        variantId: o.unit.variantId,
      );
    } on StockException {
      return null;
    }
  }

  int? get _wasteBase {
    final v = int.tryParse(_waste.text.trim());
    return v == null || v < 0 ? null : v;
  }

  ({RepackPlan? plan, String? problem}) _plan(AppLocalizations l10n) {
    final q = _sourceBase;
    final w = _wasteBase;
    final lines = _outputs.map(_line).toList();
    if (q == null || w == null || _outputs.isEmpty || lines.contains(null)) {
      return (plan: null, problem: null);
    }
    final packQ = _packaging == null ? null : readQuantity(_packQty.text);
    if (_packaging != null && packQ == null) return (plan: null, problem: null);
    try {
      final plan = planRepack(
        source: _src.balance,
        sourceQuantity: q,
        waste: w,
        outputs: [
          for (final l in lines)
            RepackOutput(quantity: l!.quantity, sourcePerUnit: l.sourcePerUnit),
        ],
        inputs: [if (_packaging != null) (_packaging!.balance, packQ!)],
      );
      return (plan: plan, problem: null);
    } on StockException catch (e) {
      if (e.code == StockError.notConserved) {
        final used = lines.fold<int>(
          0,
          (s, l) => s + l!.quantity * l.sourcePerUnit,
        );
        return (
          plan: null,
          problem: l10n.invRepackNotConserved(
            formatQuantity(l10n, q, _src.dimension),
            formatQuantity(l10n, used + w, _src.dimension),
          ),
        );
      }
      return (
        plan: null,
        problem: inventoryErrorText(l10n, InventoryException.fromStock(e)),
      );
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final (:plan, :problem) = _plan(l10n);
    if (problem != null) return fail(problem);
    if (plan == null) return fail(l10n.invRepackIncomplete);
    final lines = [for (final o in _outputs) _line(o)!];
    await submit(
      title: l10n.invRepackTitle,
      body: [
        l10n.invRepackUses(
          formatQuantity(l10n, _sourceBase!, _src.dimension),
          _src.displayName,
        ),
        for (final (i, o) in _outputs.indexed)
          '+ ${formatQuantity(l10n, lines[i].quantity, o.item.dimension)} ${o.item.displayName}',
        if (_wasteBase! > 0)
          l10n.invRepackWaste(
            formatQuantity(l10n, _wasteBase!, _src.dimension),
          ),
      ].join('\n'),
      action: () => ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.repack(
              operationId: operationId,
              sourceItemId: _src.id,
              sourceQuantity: _sourceBase!,
              waste: _wasteBase!,
              outputs: lines,
              inputs: [
                if (_packaging != null)
                  IssueLine(
                    itemId: _packaging!.id,
                    quantity: readQuantity(_packQty.text)!,
                  ),
              ],
              notes: _note.text,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (:plan, :problem) = _plan(l10n);
    return InventoryDrawerFrame(
      title: l10n.invRepackTitle,
      listKey: const Key('repack-list'),
      saveLabel: l10n.invSaveRepack,
      saving: saving,
      error: error,
      onSave: _save,
      children: [
        ItemHeader(item: _src),
        QuantityField(
          fieldKey: const Key('repack-source-qty'),
          controller: _qty,
          units: _units,
          unit: _unit,
          label: l10n.invRepackSourceQty,
          onUnit: (u) => setState(() => _unit = u),
          onChanged: () => setState(() {}),
        ),
        const Divider(height: 32),
        Text(l10n.invRepackOutputs, style: theme.textTheme.titleMedium),
        for (final (i, o) in _outputs.indexed)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          o.item.displayName,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.invRemoveLine,
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            setState(() => _outputs.removeAt(i).dispose()),
                      ),
                    ],
                  ),
                  QuantityField(
                    fieldKey: Key('repack-out-qty-$i'),
                    controller: o.count,
                    units: unitsFor(l10n, o.item),
                    unit: o.unit,
                    label: l10n.invRepackMade,
                    onUnit: (u) => setState(() => o.unit = u),
                    onChanged: () => setState(() {}),
                  ),
                  if (o.item.dimension != _src.dimension)
                    TextField(
                      key: Key('repack-out-per-$i'),
                      controller: o.per,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.invRepackPerPiece,
                        suffixText: baseUnitName(l10n, _src.dimension),
                      ),
                    ),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          key: const Key('repack-add-output'),
          onPressed: _addOutput,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
          ),
          icon: const Icon(Icons.add),
          label: Text(l10n.invRepackAddOutput),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('repack-waste'),
          controller: _waste,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.invRepackWasteLabel,
            helperText: l10n.invRepackWasteHint,
            helperMaxLines: 3,
            suffixText: baseUnitName(l10n, _src.dimension),
          ),
        ),
        const SizedBox(height: 12),
        ListTile(
          key: const Key('repack-packaging'),
          contentPadding: EdgeInsets.zero,
          title: Text(_packaging?.displayName ?? l10n.invRepackPackagingNone),
          subtitle: Text(l10n.invRepackPackagingHint),
          trailing: TextButton(
            onPressed: _pickPackaging,
            child: Text(l10n.invChange),
          ),
        ),
        if (_packaging != null)
          TextField(
            key: const Key('repack-packaging-qty'),
            controller: _packQty,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l10n.invRepackPackagingQty),
          ),
        const SizedBox(height: 12),
        if (problem != null)
          Text(
            problem,
            key: const Key('repack-problem'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          )
        else if (plan != null)
          Card(
            key: const Key('repack-preview'),
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.invPreviewTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  for (final (i, o) in _outputs.indexed)
                    Text(
                      '${o.item.displayName}: ${Centavos.formatPeso(plan.outputs[i].value)}'
                      '${plan.outputs[i].unknown > 0 ? ' · ${l10n.invCostUnknown}' : ''}',
                      style: theme.textTheme.bodyLarge,
                    ),
                  if (plan.wasteValue > 0)
                    Text(
                      l10n.invRepackWasteValue(
                        Centavos.formatPeso(plan.wasteValue),
                      ),
                    ),
                ],
              ),
            ),
          ),
        NoteField(controller: _note),
      ],
    );
  }
}
