import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import 'inventory_form_state.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';

/// Palit-bote sa supplier: full drinks received and empty bottles handed
/// back in one posting. No customer deposit is involved.
class ExchangeDrawer extends ConsumerStatefulWidget {
  const ExchangeDrawer({required this.container, super.key});
  final InventoryItem container;

  @override
  ConsumerState<ExchangeDrawer> createState() => _ExchangeDrawerState();
}

class _ExchangeDrawerState extends InventoryFormState<ExchangeDrawer> {
  final _full = TextEditingController();
  final _empties = TextEditingController();
  final _cost = TextEditingController();
  final _reference = TextEditingController();
  var _costMode = CostMode.total;
  late Future<List<(ContainerLink, InventoryItem)>> _drinks;
  (ContainerLink, InventoryItem)? _drink;

  @override
  void initState() {
    super.initState();
    _drinks = _load();
  }

  Future<List<(ContainerLink, InventoryItem)>> _load() async {
    final repo = ref.read(inventoryRepositoryProvider);
    final out = <(ContainerLink, InventoryItem)>[];
    for (final link in await repo.containerLinks()) {
      if (link.containerItemId != widget.container.id) continue;
      final item = await repo.itemForVariant(link.variantId);
      if (item != null && item.active) out.add((link, item));
    }
    return out;
  }

  @override
  void dispose() {
    _full.dispose();
    _empties.dispose();
    _cost.dispose();
    _reference.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final d = _drink;
    final full = readQuantity(_full.text);
    final empties = readQuantity(_empties.text);
    if (d == null) return fail(l10n.invExchangePickDrink);
    if (full == null || empties == null) return fail(l10n.invErrQuantity);
    final (link, item) = d;
    final size = item.variants.firstWhere((v) => v.variantId == link.variantId);
    final cost = readCost(_costMode, _cost.text, full);
    if (cost == null) return fail(l10n.invErrCost);
    await submit(
      title: l10n.invExchangeTitle,
      body: l10n.invExchangeConfirm(
        '$full ${size.label}',
        item.displayName,
        formatQuantity(l10n, empties, widget.container.dimension),
      ),
      action: () => ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.exchangeContainers(
              operationId: operationId,
              reference: _reference.text,
              fullReceived: [
                ReceiptLine(
                  itemId: item.id,
                  quantity: full * size.perUnit,
                  cost: cost,
                  variantId: link.variantId,
                ),
              ],
              emptiesReturned: [
                IssueLine(itemId: widget.container.id, quantity: empties),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return InventoryDrawerFrame(
      title: l10n.invExchangeTitle,
      saveLabel: l10n.invSaveExchange,
      saving: saving,
      error: error,
      onSave: _save,
      children: [
        ItemHeader(item: widget.container),
        FutureBuilder<List<(ContainerLink, InventoryItem)>>(
          future: _drinks,
          builder: (context, snap) {
            final list = snap.data;
            if (list == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (list.isEmpty) {
              return Text(
                l10n.invExchangeNoDrinks,
                style: theme.textTheme.bodyLarge,
              );
            }
            return RadioGroup<String>(
              groupValue: _drink?.$1.id,
              onChanged: (id) => setState(
                () => _drink = list.firstWhere((d) => d.$1.id == id),
              ),
              child: Column(
                children: [
                  for (final (link, item) in list)
                    RadioListTile<String>(
                      key: Key('exchange-drink-${link.variantId}'),
                      value: link.id,
                      title: Text(item.displayName),
                      subtitle: Text(
                        item.variants
                            .firstWhere((v) => v.variantId == link.variantId)
                            .label,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('exchange-full'),
          controller: _full,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (v) {
            final n = int.tryParse(v);
            if (n != null && _drink != null) {
              _empties.text = '${n * _drink!.$1.perUnit}';
            }
            setState(() {});
          },
          decoration: InputDecoration(labelText: l10n.invExchangeFull),
        ),
        TextField(
          key: const Key('exchange-empties'),
          controller: _empties,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l10n.invExchangeEmpties),
        ),
        const SizedBox(height: 8),
        CostEntry(
          mode: _costMode,
          controller: _cost,
          onMode: (m) => setState(() => _costMode = m),
          onChanged: () => setState(() {}),
        ),
        TextField(
          controller: _reference,
          maxLength: 80,
          decoration: InputDecoration(labelText: l10n.invSupplierReference),
        ),
      ],
    );
  }
}
