import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/pricing.dart';
import '../domain/product_models.dart';
import '../domain/quantity.dart';

/// What the owner chose to apply: the cost basis and the selling price.
class CalculatorResult {
  const CalculatorResult({required this.cost, required this.priceCentavos});
  final VariantCost cost;
  final int priceCentavos;
}

/// Opens the calculator for one size. Returns null unless "Use this price"
/// is pressed; nothing is written to the product until the form is saved.
Future<CalculatorResult?> showPricingCalculator(
  BuildContext context, {
  required String label,
  required BaseUnit baseUnit,
  required int portionQuantity,
  required int? currentPriceCentavos,
  VariantCost? initialCost,
}) => showSideDrawer<CalculatorResult>(
  context,
  builder: (_) => PricingCalculatorDrawer(
    label: label,
    baseUnit: baseUnit,
    portionQuantity: portionQuantity,
    currentPriceCentavos: currentPriceCentavos,
    initialCost: initialCost,
  ),
);

enum _Target { markup, margin }

class PricingCalculatorDrawer extends StatefulWidget {
  const PricingCalculatorDrawer({
    required this.label,
    required this.baseUnit,
    required this.portionQuantity,
    required this.currentPriceCentavos,
    this.initialCost,
    super.key,
  });

  final String label;
  final BaseUnit baseUnit;
  final int portionQuantity;
  final int? currentPriceCentavos;
  final VariantCost? initialCost;

  @override
  State<PricingCalculatorDrawer> createState() =>
      _PricingCalculatorDrawerState();
}

class _PricingCalculatorDrawerState extends State<PricingCalculatorDrawer> {
  late CostMode _mode = widget.initialCost?.mode ?? CostMode.bulk;
  _Target _target = _Target.markup;
  PriceRounding _rounding = PriceRounding.centavo;
  late QuantityUnit _bulkUnit = QuantityUnit.bestFor(
    widget.baseUnit,
    widget.initialCost?.bulkQuantity ?? widget.portionQuantity,
  );

  late final _unitCost = TextEditingController(
    text: _money(widget.initialCost?.unitCostCentavos),
  );
  late final _bulkCost = TextEditingController(
    text: _money(widget.initialCost?.bulkCostCentavos),
  );
  late final _bulkQty = TextEditingController(
    text: widget.initialCost?.bulkQuantity == null
        ? ''
        : _bulkUnit.format(widget.initialCost!.bulkQuantity!),
  );
  late final _packaging = TextEditingController(
    text: _money(widget.initialCost?.packagingCostCentavos),
  );
  final _percent = TextEditingController(text: '20');

  static String _money(int? c) =>
      c == null || c == 0 ? '' : Centavos.toInputText(c);

  @override
  void dispose() {
    for (final c in [_unitCost, _bulkCost, _bulkQty, _packaging, _percent]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Builds the cost from the fields, or explains why it cannot.
  ({VariantCost? cost, String? error}) _cost(AppLocalizations l10n) {
    final packaging = _packaging.text.trim().isEmpty
        ? 0
        : Centavos.tryParsePeso(_packaging.text);
    if (packaging == null) return (cost: null, error: l10n.errInvalidAmount);
    switch (_mode) {
      case CostMode.unit:
        final unit = Centavos.tryParsePeso(_unitCost.text);
        if (unit == null) return (cost: null, error: l10n.calcNeedInputs);
        return (
          cost: VariantCost.unit(
            unitCostCentavos: unit,
            packagingCostCentavos: packaging,
          ),
          error: null,
        );
      case CostMode.bulk:
        final bulk = Centavos.tryParsePeso(_bulkCost.text);
        final qty = _bulkUnit.parse(_bulkQty.text);
        if (bulk == null || qty == null) {
          return (cost: null, error: l10n.calcNeedInputs);
        }
        if (qty < widget.portionQuantity) {
          return (cost: null, error: l10n.errPortionExceedsBulk);
        }
        return (
          cost: VariantCost.bulk(
            bulkCostCentavos: bulk,
            bulkQuantity: qty,
            packagingCostCentavos: packaging,
          ),
          error: null,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (:cost, :error) = _cost(l10n);
    String? problem = error;
    Rational? exact;
    int? suggested;
    if (cost != null) {
      try {
        exact = cost.exactCost(widget.portionQuantity);
        final bps = parsePercentToBps(_percent.text);
        if (bps == null) {
          problem = l10n.calcNeedInputs;
        } else {
          suggested = _target == _Target.markup
              ? PriceSuggestion.fromMarkup(exact, bps, rounding: _rounding)
              : PriceSuggestion.fromMargin(exact, bps, rounding: _rounding);
        }
      } on PricingException catch (e) {
        problem = switch (e.code) {
          PricingError.marginTooHigh => l10n.calcMarginTooHigh,
          PricingError.portionExceedsBulk => l10n.errPortionExceedsBulk,
          PricingError.amountTooLarge ||
          PricingError.quantityTooLarge ||
          PricingError.percentTooLarge => l10n.errAmountTooLarge,
          _ => l10n.errInvalidAmount,
        };
      }
    }

    final money = <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,₱]')),
    ];
    Widget moneyField(TextEditingController c, String label, Key key) =>
        TextField(
          key: key,
          controller: c,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: money,
          decoration: InputDecoration(labelText: label, prefixText: '₱ '),
        );

    final current = widget.currentPriceCentavos;
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.calcTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            key: const Key('calculator-list'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.calcFor(widget.label),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SegmentedButton<CostMode>(
                segments: [
                  ButtonSegment(
                    value: CostMode.unit,
                    label: Text(l10n.costModeUnit),
                  ),
                  ButtonSegment(
                    value: CostMode.bulk,
                    label: Text(l10n.costModeBulk),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.single),
              ),
              const SizedBox(height: 16),
              if (_mode == CostMode.unit)
                moneyField(
                  _unitCost,
                  l10n.fieldUnitCost,
                  const Key('calc-unit-cost'),
                )
              else ...[
                moneyField(
                  _bulkCost,
                  l10n.fieldBulkCost,
                  const Key('calc-bulk-cost'),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('calc-bulk-qty'),
                        controller: _bulkQty,
                        onChanged: (_) => setState(() {}),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.fieldBulkQuantity,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<QuantityUnit>(
                      value: _bulkUnit,
                      onChanged: (u) => setState(() => _bulkUnit = u!),
                      items: [
                        for (final u in QuantityUnit.forBase(widget.baseUnit))
                          DropdownMenuItem(value: u, child: Text(u.symbol)),
                      ],
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              moneyField(
                _packaging,
                l10n.fieldPackagingCost,
                const Key('calc-packaging'),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.packagingNote,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const Divider(height: 32),
              SegmentedButton<_Target>(
                segments: [
                  ButtonSegment(
                    value: _Target.markup,
                    label: Text(l10n.fieldMarkup),
                  ),
                  ButtonSegment(
                    value: _Target.margin,
                    label: Text(l10n.fieldMargin),
                  ),
                ],
                selected: {_target},
                onSelectionChanged: (s) => setState(() => _target = s.single),
              ),
              const SizedBox(height: 8),
              Text(
                _target == _Target.markup
                    ? l10n.calcMarkupHelp
                    : l10n.calcMarginHelp,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('calc-percent'),
                controller: _percent,
                onChanged: (_) => setState(() {}),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.calcPercentLabel,
                  suffixText: '%',
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.calcRounding, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<PriceRounding>(
                segments: [
                  ButtonSegment(
                    value: PriceRounding.centavo,
                    label: Text(l10n.roundCentavo),
                  ),
                  ButtonSegment(
                    value: PriceRounding.peso,
                    label: Text(l10n.roundPeso),
                  ),
                  const ButtonSegment(
                    value: PriceRounding.fivePesos,
                    label: Text('₱5'),
                  ),
                ],
                selected: {_rounding},
                onSelectionChanged: (s) => setState(() => _rounding = s.single),
              ),
              const Divider(height: 32),
              if (problem != null)
                Semantics(
                  liveRegion: true,
                  child: Text(problem, style: theme.textTheme.bodyLarge),
                )
              else ...[
                _Result(
                  label: l10n.calcPortionCost,
                  value: Centavos.formatPeso(
                    exact!.roundHalfAwayFromZero().toInt(),
                  ),
                ),
                _Result(
                  key: const Key('calc-suggested'),
                  label: l10n.calcSuggested,
                  value: Centavos.formatPeso(suggested!),
                  big: true,
                ),
                _ProfitRows(
                  priceCentavos: suggested,
                  exact: exact,
                  heading: l10n.calcAtPrice(Centavos.formatPeso(suggested)),
                ),
                if (current != null)
                  _ProfitRows(
                    priceCentavos: current,
                    exact: exact,
                    heading: l10n.calcAtCurrent(Centavos.formatPeso(current)),
                  ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const Key('calc-apply'),
            onPressed: problem != null || cost == null || suggested == null
                ? null
                : () => Navigator.of(context).pop(
                    CalculatorResult(cost: cost, priceCentavos: suggested!),
                  ),
            icon: const Icon(Icons.check),
            label: Text(l10n.calcApply),
          ),
        ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.label,
    required this.value,
    this.big = false,
    super.key,
  });

  final String label;
  final String value;
  final bool big;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(
            value,
            style: big
                ? AppTheme.priceStyle(context)
                : Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    ),
  );
}

class _ProfitRows extends StatelessWidget {
  const _ProfitRows({
    required this.priceCentavos,
    required this.exact,
    required this.heading,
  });

  final int priceCentavos;
  final Rational exact;
  final String heading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final e = ProfitEstimate.of(
      sellingPriceCentavos: priceCentavos,
      exactCost: exact,
    );
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: theme.textTheme.titleSmall),
          _Result(
            label: l10n.fieldProfit,
            value: Centavos.formatPeso(e.profitCentavos!),
          ),
          _Result(
            label: l10n.fieldMargin,
            value: e.marginBasisPoints == null
                ? '—'
                : formatBasisPoints(e.marginBasisPoints!),
          ),
          _Result(
            label: l10n.fieldMarkup,
            value: e.markupBasisPoints == null
                ? '—'
                : formatBasisPoints(e.markupBasisPoints!),
          ),
          if (e.belowCost)
            Row(
              children: [
                Icon(Icons.warning_amber, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.belowCostWarning,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
