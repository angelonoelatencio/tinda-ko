import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/service_pricing.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../domain/sale_models.dart';
import '../domain/sale_quote.dart';
import 'sales_format.dart';

/// Opens the choices of one cart line (new or existing). Returns the
/// configured line, or null when cancelled.
Future<CartLine?> showCartLineDrawer(
  BuildContext context, {
  required CartLine line,
  required CatalogSnapshot snapshot,
  bool isNew = false,
}) => showSideDrawer<CartLine>(
  context,
  builder: (_) => CartLineDrawer(line: line, snapshot: snapshot, isNew: isNew),
);

/// Quantity, service amount, add-ons and empty bottles of one line, with
/// its live price (computed by the same quote the checkout uses).
class CartLineDrawer extends StatefulWidget {
  const CartLineDrawer({
    required this.line,
    required this.snapshot,
    this.isNew = false,
    super.key,
  });

  final CartLine line;
  final CatalogSnapshot snapshot;
  final bool isNew;

  @override
  State<CartLineDrawer> createState() => _CartLineDrawerState();
}

class _CartLineDrawerState extends State<CartLineDrawer> {
  late CartLine _line = widget.line;
  late final _service = TextEditingController(
    text: widget.line.serviceQuantity?.toString() ?? '',
  );
  late final _manual = TextEditingController(
    text: widget.line.manualCentavos == null
        ? ''
        : Centavos.toInputText(widget.line.manualCentavos!),
  );

  SellableInfo? get _info => widget.snapshot.sellables[_line.variantId];

  @override
  void dispose() {
    _service.dispose();
    _manual.dispose();
    super.dispose();
  }

  (QuotedLine?, SaleException?) _quote() {
    try {
      return (SaleQuote.build([_line], widget.snapshot).lines.single, null);
    } on SaleException catch (e) {
      return (null, e);
    }
  }

  void _set(CartLine l) => setState(() => _line = l);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final info = _info;
    if (info == null) {
      return Column(
        children: [
          DrawerHeaderBar(
            title: l10n.posEditLine,
            closeLabel: l10n.close,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SaleErrorText(l10n.saleErrUnavailable('')),
          ),
        ],
      );
    }
    final (quoted, error) = _quote();
    final pricing = info.pricing;
    final deposit = info.hasDeposit ? info.deposit! : null;
    final maxEmpties = deposit == null
        ? 0
        : _line.quantity * deposit.containersPerUnit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: info.displayName,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            key: const Key('cart-line-form'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(peso(info.priceCentavos), style: theme.textTheme.titleLarge),
              if (!info.quoted)
                CountStepper(
                  keyPrefix: 'line-qty',
                  label: l10n.posQuantity,
                  value: _line.quantity,
                  min: 1,
                  onChanged: (v) {
                    final empties = _line.emptiesReturned.clamp(
                      0,
                      deposit == null ? 0 : v * deposit.containersPerUnit,
                    );
                    _set(_line.copyWith(quantity: v, emptiesReturned: empties));
                  },
                ),
              if (info.mode == ServicePricingMode.perQuantity ||
                  info.mode == ServicePricingMode.perDuration)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextField(
                    key: const Key('line-service-qty'),
                    controller: _service,
                    keyboardType: TextInputType.number,
                    style: theme.textTheme.headlineSmall,
                    decoration: InputDecoration(
                      labelText: info.mode == ServicePricingMode.perDuration
                          ? l10n.posMinutes
                          : l10n.posServiceQuantity(
                              info.pricingUnit == null
                                  ? ''
                                  : unitName(l10n, info.pricingUnit!),
                            ),
                    ),
                    onChanged: (t) {
                      final n = int.tryParse(t.trim());
                      _set(_line.copyWith(serviceQuantity: () => n));
                    },
                  ),
                ),
              if (info.mode == ServicePricingMode.manual) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextField(
                    key: const Key('line-manual'),
                    controller: _manual,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: theme.textTheme.headlineSmall,
                    decoration: InputDecoration(
                      labelText: l10n.posManualAmount,
                      helperText:
                          pricing?.manualMinCentavos != null &&
                              pricing?.manualMaxCentavos != null
                          ? l10n.posManualRange(
                              peso(pricing!.manualMinCentavos!),
                              peso(pricing.manualMaxCentavos!),
                            )
                          : null,
                    ),
                    onChanged: (t) => _set(
                      _line.copyWith(
                        manualCentavos: () => Centavos.tryParsePeso(t),
                      ),
                    ),
                  ),
                ),
              ],
              if (info.addons.any((a) => a.target != null)) ...[
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.posAddons,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                for (final a in info.addons)
                  if (a.target != null)
                    CountStepper(
                      keyPrefix: 'addon-${a.rule.addonVariantId}',
                      label:
                          '${a.target!.displayName} '
                          '(${peso(a.target!.priceCentavos)})'
                          '${a.rule.required ? ' · ${l10n.posRequired}' : ''}',
                      value: _line.addons[a.rule.addonVariantId] ?? 0,
                      min: a.rule.minQuantity,
                      max: a.rule.maxQuantity,
                      onChanged: (v) => _set(
                        _line.copyWith(
                          addons: {..._line.addons, a.rule.addonVariantId: v},
                        ),
                      ),
                    ),
              ],
              if (deposit != null) ...[
                const SizedBox(height: 12),
                CountStepper(
                  keyPrefix: 'line-empties',
                  label: l10n.posEmptiesReturned,
                  value: _line.emptiesReturned,
                  max: maxEmpties,
                  onChanged: (v) => _set(_line.copyWith(emptiesReturned: v)),
                ),
                Text(
                  l10n.posDepositHint(peso(deposit.depositCentavos)),
                  style: theme.textTheme.bodyLarge,
                ),
              ],
              const SizedBox(height: 16),
              if (quoted != null) ...[
                Text(
                  l10n.posLineTotal(peso(quoted.totalCentavos)),
                  key: const Key('line-total'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (quoted.depositCentavos > 0)
                  Text(
                    l10n.posDepositLine(
                      quoted.containersCharged,
                      peso(quoted.depositRateCentavos),
                    ),
                    style: theme.textTheme.titleMedium,
                  ),
              ],
              if (error != null) SaleErrorText(saleErrorText(l10n, error)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const Key('line-save'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
            ),
            onPressed: quoted == null
                ? null
                : () => Navigator.of(context).pop(_line),
            icon: Icon(widget.isNew ? Icons.add_shopping_cart : Icons.check),
            label: Text(widget.isNew ? l10n.posAddToCart : l10n.save),
          ),
        ),
      ],
    );
  }
}
