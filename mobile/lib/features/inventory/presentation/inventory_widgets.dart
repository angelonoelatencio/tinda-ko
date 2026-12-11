import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';
import 'inventory_format.dart';

/// Drawer layout shared by the inventory forms: header, scrolling body and
/// a large primary button at the bottom. Saving disables the button and
/// shows a spinner, so a double tap cannot post twice.
class InventoryDrawerFrame extends StatelessWidget {
  const InventoryDrawerFrame({
    required this.title,
    required this.children,
    this.onSave,
    this.saveLabel,
    this.saving = false,
    this.error,
    this.saveKey = const Key('inv-save'),
    this.listKey,
    this.onClose,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onSave;
  final String? saveLabel;
  final bool saving;
  final String? error;
  final Key saveKey;
  final Key? listKey;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        DrawerHeaderBar(
          title: title,
          closeLabel: l10n.close,
          onClose: onClose ?? () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: ListView(
            key: listKey,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: children,
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error!,
                key: const Key('inv-error'),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        if (saveLabel != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: FilledButton.icon(
              key: saveKey,
              onPressed: saving ? null : onSave,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
              ),
              icon: saving
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : const Icon(Icons.check),
              label: Text(
                saveLabel!,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A whole-number field with a unit dropdown (e.g. "12" × "1 bote").
class QuantityField extends StatelessWidget {
  const QuantityField({
    required this.controller,
    required this.units,
    required this.unit,
    required this.onUnit,
    required this.label,
    this.onChanged,
    this.fieldKey = const Key('inv-qty'),
    super.key,
  });

  final TextEditingController controller;
  final List<QuantityUnit> units;
  final QuantityUnit unit;
  final ValueChanged<QuantityUnit> onUnit;
  final String label;
  final VoidCallback? onChanged;
  final Key fieldKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 160,
          child: TextField(
            key: fieldKey,
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => onChanged?.call(),
            style: Theme.of(context).textTheme.headlineSmall,
            decoration: InputDecoration(labelText: label),
          ),
        ),
        if (units.length > 1)
          DropdownButton<QuantityUnit>(
            key: const Key('inv-unit'),
            value: unit,
            iconSize: 32,
            items: [
              for (final u in units)
                DropdownMenuItem(
                  value: u,
                  child: Text(
                    u.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
            ],
            onChanged: (u) => u == null ? null : onUnit(u),
          )
        else
          Text(unit.label, style: Theme.of(context).textTheme.titleMedium),
        Semantics(label: l10n.invQuantityLabel),
      ],
    );
  }
}

/// How the cost of added stock is entered.
enum CostMode { total, perUnit, unknown }

/// Cost entry: total, per unit or explicitly unknown. Free stock is a
/// total of 0, typed on purpose.
class CostEntry extends StatelessWidget {
  const CostEntry({
    required this.mode,
    required this.controller,
    required this.onMode,
    this.onChanged,
    this.unitLabel,
    this.fieldKey = const Key('inv-cost'),
    super.key,
  });

  final CostMode mode;
  final TextEditingController controller;
  final ValueChanged<CostMode> onMode;
  final VoidCallback? onChanged;
  final String? unitLabel;

  /// Key of the amount field; each receipt line has its own.
  final Key fieldKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.invCostTitle, style: Theme.of(context).textTheme.titleMedium),
        RadioGroup<CostMode>(
          groupValue: mode,
          onChanged: (m) => m == null ? null : onMode(m),
          child: Column(
            children: [
              RadioListTile<CostMode>(
                key: const Key('inv-cost-total'),
                value: CostMode.total,
                title: Text(l10n.invCostTotal),
              ),
              RadioListTile<CostMode>(
                key: const Key('inv-cost-per-unit'),
                value: CostMode.perUnit,
                title: Text(
                  unitLabel == null
                      ? l10n.invCostPerUnit
                      : l10n.invCostPerUnitOf(unitLabel!),
                ),
              ),
              RadioListTile<CostMode>(
                key: const Key('inv-cost-unknown'),
                value: CostMode.unknown,
                title: Text(l10n.invCostUnknownOption),
                subtitle: Text(l10n.invCostUnknownHint),
              ),
            ],
          ),
        ),
        if (mode != CostMode.unknown)
          TextField(
            key: fieldKey,
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onChanged?.call(),
            decoration: InputDecoration(
              labelText: mode == CostMode.total
                  ? l10n.invCostTotal
                  : l10n.invCostPerUnit,
              prefixText: '₱ ',
              helperText: l10n.invCostFreeHint,
            ),
          ),
      ],
    );
  }
}

/// Reads [CostEntry] input for [units] sale units. Returns null while the
/// amount is missing or invalid.
EnteredCost? readCost(CostMode mode, String text, int units) {
  if (mode == CostMode.unknown) return const EnteredCost.unknown();
  final peso = Centavos.tryParsePeso(text.trim());
  if (peso == null || peso < 0) return null;
  if (mode == CostMode.total) return EnteredCost.known(peso);
  final total = BigInt.from(peso) * BigInt.from(units);
  if (total > BigInt.from(maxInventoryAmount)) return null;
  return EnteredCost.known(total.toInt());
}

/// Reads a positive whole number, or null.
int? readQuantity(String text) {
  final v = int.tryParse(text.trim());
  return v == null || v <= 0 || v > maxInventoryAmount ? null : v;
}

/// Before → after summary, with value lines only when [showValue].
class StockPreview extends StatelessWidget {
  const StockPreview({
    required this.item,
    required this.after,
    this.showValue = true,
    super.key,
  });

  final InventoryItem item;
  final StockState? after;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final a = after;
    String value(StockState s) => s.valueIncomplete
        ? l10n.invValueIncomplete(Centavos.formatPeso(s.value))
        : Centavos.formatPeso(s.value);
    return Card(
      key: const Key('inv-preview'),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.invPreviewTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              l10n.invPreviewNow(
                formatQuantity(l10n, item.balance.quantity, item.dimension),
              ),
              style: theme.textTheme.bodyLarge,
            ),
            Text(
              a == null
                  ? l10n.invPreviewAfterMissing
                  : l10n.invPreviewAfter(
                      formatQuantity(l10n, a.quantity, item.dimension),
                    ),
              key: const Key('inv-preview-after'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (showValue && a != null) ...[
              const SizedBox(height: 4),
              Text(l10n.invPreviewValue(value(item.balance), value(a))),
              if (a.known > 0)
                Text(
                  averageCostText(
                    l10n,
                    InventoryItem(
                      id: item.id,
                      kind: item.kind,
                      dimension: item.dimension,
                      threshold: item.threshold,
                      active: item.active,
                      initialized: true,
                      version: item.version,
                      balance: a,
                      balanceVersion: item.balanceVersion,
                      variants: item.variants,
                    ),
                  ),
                  key: const Key('inv-preview-average'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Item name, status and on-hand quantity, large.
class ItemHeader extends StatelessWidget {
  const ItemHeader({required this.item, super.key});
  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.displayName, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        StatusChip(status: item.status),
        const SizedBox(height: 4),
        if (item.initialized)
          Text(
            formatQuantity(l10n, item.balance.quantity, item.dimension),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        if (item.variants.length > 1 || item.variants.any((v) => v.perUnit > 1))
          Text(availabilityText(item), style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Status as icon plus text (never color alone).
class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});
  final StockStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final warn = status == StockStatus.low || status == StockStatus.out;
    return Chip(
      avatar: Icon(statusIcon(status), color: warn ? scheme.error : null),
      label: Text(
        statusLabel(l10n, status),
        style: TextStyle(fontWeight: warn ? FontWeight.w800 : FontWeight.w600),
      ),
      visualDensity: VisualDensity.standard,
    );
  }
}

/// Optional note field.
class NoteField extends StatelessWidget {
  const NoteField({
    required this.controller,
    this.label,
    this.fieldKey = const Key('inv-note'),
    super.key,
  });
  final TextEditingController controller;
  final String? label;
  final Key fieldKey;

  @override
  Widget build(BuildContext context) => TextField(
    key: fieldKey,
    controller: controller,
    maxLength: 500,
    minLines: 1,
    maxLines: 3,
    decoration: InputDecoration(
      labelText: label ?? AppLocalizations.of(context).invNoteOptional,
    ),
  );
}
