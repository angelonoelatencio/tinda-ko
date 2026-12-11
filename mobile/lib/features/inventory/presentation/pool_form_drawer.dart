import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';

/// Creates a stock item (a product's stock, a supply or empty bottles), or
/// edits one ([existing]): name, low-stock level, active.
///
/// For a product the owner chooses explicitly whether the chosen sizes
/// share one stock (bulk, e.g. oil by mL) or each size has its own.
/// Returns the first created item ID.
class PoolFormDrawer extends ConsumerStatefulWidget {
  const PoolFormDrawer({
    this.existing,
    this.initialProductId,
    this.initialVariantId,
    super.key,
  });

  final InventoryItem? existing;

  /// Opens directly on this product/size (from the stock-in scanner).
  final String? initialProductId;
  final String? initialVariantId;

  @override
  ConsumerState<PoolFormDrawer> createState() => _PoolFormDrawerState();
}

enum _Type { product, supply, container }

class _PoolFormDrawerState extends ConsumerState<PoolFormDrawer> {
  var _type = _Type.product;
  final _search = TextEditingController();
  final _label = TextEditingController();
  final _threshold = TextEditingController(text: '0');
  late Future<List<PoolCandidate>> _candidates;
  PoolCandidate? _product;
  final _selected = <String>{};
  var _shared = false;
  var _finished = false;
  var _countPieces = false;
  var _dimension = StockDimension.count;
  var _active = true;
  var _saving = false;
  String? _error;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _label.text = e.label ?? '';
      _threshold.text = '${e.threshold}';
      _active = e.active;
    }
    _candidates = _load('');
    if (widget.initialProductId != null) {
      _candidates.then((list) {
        for (final c in list) {
          if (c.productId == widget.initialProductId && mounted) {
            _pick(c, only: widget.initialVariantId);
          }
        }
      });
    }
  }

  Future<List<PoolCandidate>> _load(String q) => ref
      .read(inventoryRepositoryProvider)
      .poolCandidates(q, productId: q.isEmpty ? widget.initialProductId : null);

  void _pick(PoolCandidate c, {String? only}) => setState(() {
    _product = c;
    _selected
      ..clear()
      ..addAll([
        for (final s in c.sizes)
          if (!s.mapped && (only == null || s.variantId == only)) s.variantId,
      ]);
    _shared = c.stockPolicy == 'bulk_shared';
    _finished = false;
    _countPieces = false;
  });

  @override
  void dispose() {
    _search.dispose();
    _label.dispose();
    _threshold.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final threshold = int.tryParse(_threshold.text.trim());
    if (threshold == null || threshold < 0) {
      setState(() => _error = l10n.invErrQuantity);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final repo = ref.read(inventoryRepositoryProvider);
    try {
      String? first;
      final e = widget.existing;
      if (e != null) {
        await repo.post(
          (l) => l.updateItem(
            e.id,
            expectedVersion: e.version,
            threshold: threshold,
            label: _label.text,
            active: _active,
          ),
        );
        first = e.id;
      } else if (_type == _Type.product) {
        final p = _product;
        if (p == null || _selected.isEmpty) {
          setState(() {
            _saving = false;
            _error = l10n.invPickSizes;
          });
          return;
        }
        final sizes = [
          for (final s in p.sizes)
            if (_selected.contains(s.variantId))
              (
                variantId: s.variantId,
                perUnit: _countPieces ? 1 : s.baseQuantity,
              ),
        ];
        first = await repo.post((l) async {
          String? id;
          final groups = _shared
              ? [sizes]
              : [
                  for (final s in sizes) [s],
                ];
          for (final g in groups) {
            final created = await l.createProductPool(
              productId: p.productId,
              sizes: g,
              kind: _finished
                  ? InventoryItemKind.finished
                  : InventoryItemKind.product,
              dimension: _countPieces ? StockDimension.count : null,
              label: _label.text,
              threshold: threshold,
            );
            id ??= created;
          }
          return id;
        });
      } else {
        first = await repo.post(
          (l) => l.createSupplyItem(
            kind: _type == _Type.supply
                ? InventoryItemKind.supply
                : InventoryItemKind.container,
            label: _label.text,
            dimension: _dimension,
            threshold: threshold,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(first);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = inventoryErrorText(l10n, e);
        });
      }
    }
  }

  String _baseUnitName(AppLocalizations l10n, StockDimension d) => switch (d) {
    StockDimension.count => l10n.invBasePiece,
    StockDimension.mass => 'g',
    StockDimension.volume => 'mL',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dim = _editing
        ? widget.existing!.dimension
        : _type == _Type.product
        ? (_countPieces
              ? StockDimension.count
              : _product?.dimension ?? StockDimension.count)
        : _dimension;
    return InventoryDrawerFrame(
      title: _editing ? l10n.invEditItem : l10n.invNewItem,
      listKey: const Key('pool-form'),
      saveLabel: l10n.save,
      saving: _saving,
      error: _error,
      onSave: _save,
      children: [
        if (_editing)
          Text(widget.existing!.displayName, style: theme.textTheme.titleLarge)
        else ...[
          Text(l10n.invItemType, style: theme.textTheme.titleMedium),
          RadioGroup<_Type>(
            groupValue: _type,
            onChanged: (t) => setState(() => _type = t ?? _type),
            child: Column(
              children: [
                RadioListTile(
                  key: const Key('pool-type-product'),
                  value: _Type.product,
                  title: Text(l10n.invKindProduct),
                ),
                RadioListTile(
                  key: const Key('pool-type-supply'),
                  value: _Type.supply,
                  title: Text(l10n.invKindSupply),
                  subtitle: Text(l10n.invSupplyHint),
                ),
                RadioListTile(
                  key: const Key('pool-type-container'),
                  value: _Type.container,
                  title: Text(l10n.invKindContainer),
                  subtitle: Text(l10n.invContainerHint),
                ),
              ],
            ),
          ),
          const Divider(),
        ],
        if (!_editing && _type == _Type.product) ...[
          if (_product == null) ...[
            TextField(
              key: const Key('pool-search'),
              controller: _search,
              onChanged: (q) => setState(() {
                _candidates = _load(q);
              }),
              decoration: InputDecoration(
                labelText: l10n.searchLabel,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            FutureBuilder<List<PoolCandidate>>(
              future: _candidates,
              builder: (context, snap) {
                final list = snap.data;
                if (list == null) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (list.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.invNoCandidates),
                  );
                }
                return Column(
                  children: [
                    for (final c in list)
                      ListTile(
                        key: Key('pool-product-${c.productId}'),
                        minTileHeight: 64,
                        title: Text(c.name, style: theme.textTheme.titleMedium),
                        subtitle: Text(c.sizes.map((s) => s.label).join(' · ')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: c.sizes.every((s) => s.mapped)
                            ? null
                            : () => _pick(c),
                      ),
                  ],
                );
              },
            ),
          ] else ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_product!.name, style: theme.textTheme.titleLarge),
              trailing: TextButton(
                onPressed: () => setState(() => _product = null),
                child: Text(l10n.invChange),
              ),
            ),
            Text(l10n.invPickSizes, style: theme.textTheme.titleMedium),
            for (final s in _product!.sizes)
              CheckboxListTile(
                key: Key('pool-size-${s.variantId}'),
                value: s.mapped || _selected.contains(s.variantId),
                onChanged: s.mapped
                    ? null
                    : (v) => setState(
                        () => v == true
                            ? _selected.add(s.variantId)
                            : _selected.remove(s.variantId),
                      ),
                title: Text(s.label),
                subtitle: Text(
                  s.mapped
                      ? l10n.invSizeHasStock
                      : l10n.invSizeUses(
                          formatQuantity(
                            l10n,
                            s.baseQuantity,
                            _product!.dimension,
                          ),
                        ),
                ),
              ),
            if (_selected.length > 1)
              SwitchListTile(
                key: const Key('pool-shared'),
                value: _shared,
                onChanged: (v) => setState(() => _shared = v),
                title: Text(l10n.invShared),
                subtitle: Text(_shared ? l10n.invSharedOn : l10n.invSharedOff),
              ),
            SwitchListTile(
              key: const Key('pool-finished'),
              value: _finished,
              onChanged: (v) => setState(() {
                _finished = v;
                if (!v) _countPieces = false;
              }),
              title: Text(l10n.invFinished),
              subtitle: Text(l10n.invFinishedHint),
            ),
            if (_finished && _product!.dimension != StockDimension.count)
              SwitchListTile(
                key: const Key('pool-count-pieces'),
                value: _countPieces,
                onChanged: (v) => setState(() => _countPieces = v),
                title: Text(l10n.invCountPieces),
              ),
          ],
        ],
        if (!_editing && _type != _Type.product) ...[
          Text(l10n.invMeasuredIn, style: theme.textTheme.titleMedium),
          RadioGroup<StockDimension>(
            groupValue: _dimension,
            onChanged: (d) => setState(() => _dimension = d ?? _dimension),
            child: Column(
              children: [
                for (final d in StockDimension.values)
                  RadioListTile(value: d, title: Text(_baseUnitName(l10n, d))),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        TextField(
          key: const Key('pool-label'),
          controller: _label,
          maxLength: 60,
          decoration: InputDecoration(
            labelText:
                (_editing
                    ? !widget.existing!.kind.hasProduct
                    : _type != _Type.product)
                ? l10n.invItemName
                : l10n.invPoolLabelOptional,
          ),
        ),
        TextField(
          key: const Key('pool-threshold'),
          controller: _threshold,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.invThreshold,
            suffixText: _baseUnitName(l10n, dim),
            helperText: l10n.invThresholdHint,
            helperMaxLines: 3,
          ),
        ),
        if (_editing)
          SwitchListTile(
            key: const Key('pool-active'),
            value: _active,
            onChanged: (v) => setState(() => _active = v),
            title: Text(l10n.invActive),
          ),
      ],
    );
  }
}
