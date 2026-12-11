import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/centavos.dart';
import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/product_models.dart';
import '../../domain/addons.dart';
import '../../domain/catalog_kinds.dart';
import '../../domain/deposits.dart';
import '../../domain/line_preview.dart';
import '../../domain/service_pricing.dart';
import '../../domain/units.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';

/// "What would the customer pay?" for one item with its add-ons and bottle
/// deposit. A calculator only: nothing is sold or saved (POS is Day 4).
class LinePreviewDrawer extends ConsumerStatefulWidget {
  const LinePreviewDrawer({required this.product, super.key});

  final ProductDetail product;

  @override
  ConsumerState<LinePreviewDrawer> createState() => _LinePreviewDrawerState();
}

class _LinePreviewDrawerState extends ConsumerState<LinePreviewDrawer> {
  late String _variantId = widget.product.variants.first.id;
  final _qty = TextEditingController(text: '1');
  final _returned = TextEditingController(text: '0');
  final _amount = TextEditingController();
  final Map<String, TextEditingController> _addonQty = {};

  @override
  void dispose() {
    for (final c in [_qty, _returned, ..._addonQty.values]) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(AddonRule r) => _addonQty.putIfAbsent(
    r.addonVariantId,
    () => TextEditingController(text: '${r.defaultQuantity}'),
  );

  Widget _intField(TextEditingController c, String label, Key key) => TextField(
    key: key,
    controller: c,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(labelText: label),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = widget.product;
    final variant = p.variants.firstWhere(
      (v) => v.id == _variantId,
      orElse: () => p.variants.first,
    );
    final links = ref.watch(addonLinksProvider(p.id)).value ?? const [];
    final deposits =
        ref
            .watch(depositRulesProvider(p.variants.map((v) => v.id).join(',')))
            .value ??
        const <String, DepositRule>{};
    final deposit = deposits[variant.id];
    final rules = AddonResolver.effective(
      links.map((l) => l.rule),
      productId: p.id,
      variantId: variant.id,
    );
    final targets = {for (final l in links) l.rule.addonVariantId: l.target};

    // A service priced per unit, per duration or by a typed amount is quoted
    // first; the quote becomes one line (add-ons then count once).
    final pricing = variant.pricing;
    final quoted = pricing != null && pricing.mode != ServicePricingMode.fixed;
    final units = ref.watch(unitsProvider).value ?? const <UnitDef>[];
    final pricingUnit = pricing?.unitId == null
        ? null
        : units.where((u) => u.id == pricing!.unitId).firstOrNull;
    final qtyLabel = switch (pricing?.mode) {
      ServicePricingMode.perDuration =>
        '${l10n.previewQty} (${l10n.unitMinute})',
      ServicePricingMode.perQuantity when pricingUnit != null =>
        '${l10n.previewQty} (${unitName(l10n, pricingUnit)})',
      _ => l10n.previewQty,
    };

    LinePreview? preview;
    String? problem;
    final qty = int.tryParse(_qty.text) ?? 0;
    try {
      var linePrice = variant.sellingPriceCentavos;
      var lineQty = qty;
      if (quoted) {
        final manual = pricing.mode == ServicePricingMode.manual;
        final quote = ServiceQuote.compute(
          config: pricing,
          rateCentavos: variant.sellingPriceCentavos,
          quantity: manual ? 1 : qty,
          unit: pricingUnit,
          manualAmountCentavos: manual
              ? Centavos.tryParsePeso(_amount.text)
              : null,
        );
        linePrice = quote.totalCentavos;
        lineQty = 1;
      }
      preview = LinePreview.build(
        label: '${p.name} · ${variant.label}',
        kind: p.kind,
        priceCentavos: linePrice,
        quantity: lineQty,
        rules: rules,
        addons: [
          for (final r in rules)
            if (targets[r.addonVariantId] case final t?)
              AddonChoice(
                rule: r,
                label: t.displayName,
                kind: t.kind,
                chargeClass: t.chargeClass,
                priceCentavos: t.priceCentavos,
                quantity: int.tryParse(_controllerFor(r).text) ?? -1,
              ),
        ],
        deposit: deposit,
        depositLabel: deposit?.containerLabel ?? '',
        returnedContainers: deposit == null
            ? 0
            : int.tryParse(_returned.text) ?? -1,
      );
    } on AddonException catch (e) {
      problem = e.code == AddonError.quantityOutOfRange && qty > 0
          ? l10n.previewRequiredMissing
          : l10n.previewInvalid;
    } on Object {
      problem = l10n.previewInvalid;
    }

    Widget amountRow(
      String label,
      int centavos, {
      Key? key,
      bool bold = false,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: MergeSemantics(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            Text(
              label,
              style: bold
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyLarge,
            ),
            Text(
              Centavos.formatPeso(centavos),
              key: key,
              style: bold
                  ? theme.textTheme.headlineSmall
                  : theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );

    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.previewTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            key: const Key('line-preview'),
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              16 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            children: [
              Text(p.name, style: theme.textTheme.titleLarge),
              Text(l10n.previewNote, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              if (p.variants.length > 1)
                DropdownButtonFormField<String>(
                  key: const Key('preview-variant'),
                  initialValue: variant.id,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.previewSize),
                  items: [
                    for (final v in p.variants)
                      DropdownMenuItem(
                        value: v.id,
                        child: Text(
                          '${v.label} · '
                          '${Centavos.formatPeso(v.sellingPriceCentavos)}',
                        ),
                      ),
                  ],
                  onChanged: (id) => setState(() => _variantId = id!),
                ),
              const SizedBox(height: 8),
              if (pricing?.mode == ServicePricingMode.manual)
                TextField(
                  key: const Key('preview-amount'),
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.fieldPrincipal,
                    prefixText: '₱ ',
                    helperText: [
                      if (pricing!.manualMinCentavos case final lo?)
                        Centavos.formatPeso(lo),
                      if (pricing.manualMaxCentavos case final hi?)
                        Centavos.formatPeso(hi),
                    ].join(' – '),
                  ),
                )
              else
                _intField(_qty, qtyLabel, const Key('preview-qty')),
              for (final r in rules)
                if (targets[r.addonVariantId] case final t?)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _intField(
                      _controllerFor(r),
                      '${t.displayName} '
                      '(${Centavos.formatPeso(t.priceCentavos)}, '
                      '${r.required ? l10n.addonRequired : l10n.addonOptional}'
                      ', ${r.minQuantity}–${r.maxQuantity})',
                      Key('preview-addon-${t.variantId}'),
                    ),
                  ),
              if (deposit != null) ...[
                const SizedBox(height: 8),
                _intField(
                  _returned,
                  l10n.previewReturned,
                  const Key('preview-returned'),
                ),
              ],
              const Divider(height: 32),
              if (problem != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    problem,
                    key: const Key('preview-problem'),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                )
              else if (preview != null) ...[
                for (final line in preview.lines)
                  amountRow(
                    line.category == AccountingCategory.depositLiability
                        ? l10n.previewDepositLine(
                            line.quantity,
                            Centavos.formatPeso(line.unitPriceCentavos),
                          )
                        : '${line.label} × ${line.quantity}',
                    line.amountCentavos,
                  ),
                const Divider(),
                Semantics(
                  liveRegion: true,
                  child: amountRow(
                    l10n.previewTotal,
                    preview.totalCentavos,
                    key: const Key('preview-total'),
                    bold: true,
                  ),
                ),
                amountRow(
                  l10n.previewSales,
                  preview.revenueCentavos,
                  key: const Key('preview-sales'),
                ),
                if (preview.depositCentavos > 0)
                  amountRow(
                    l10n.previewDepositsHeld,
                    preview.depositCentavos,
                    key: const Key('preview-deposits'),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
