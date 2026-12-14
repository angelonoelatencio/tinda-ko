import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../inventory/domain/inventory_models.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../data/deposit_opening_repository.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

class _Row {
  String? itemId;
  final rate = TextEditingController();
  final count = TextEditingController();
  final reference = TextEditingController();

  void dispose() {
    rate.dispose();
    count.dispose();
    reference.dispose();
  }
}

/// Enters the opening (pre-app) bottle deposits once: one row per empty
/// bottle and rate. Posts no sale, cash or stock.
class OpeningBatchDrawer extends ConsumerStatefulWidget {
  const OpeningBatchDrawer({super.key});

  @override
  ConsumerState<OpeningBatchDrawer> createState() => _OpeningBatchDrawerState();
}

class _OpeningBatchDrawerState extends ConsumerState<OpeningBatchDrawer> {
  final _operationId = newOperationId();
  final _rows = [_Row()];
  late final Future<List<InventoryItem>> _pools = ref
      .read(inventoryRepositoryProvider)
      .items(const InventoryFilter(kinds: {InventoryItemKind.container}));
  var _confirmed = false;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  List<OpeningCohortInput>? get _inputs {
    final out = <OpeningCohortInput>[];
    for (final r in _rows) {
      final rate = Centavos.tryParsePeso(r.rate.text);
      final n = int.tryParse(r.count.text.trim());
      if (r.itemId == null ||
          rate == null ||
          rate <= 0 ||
          n == null ||
          n <= 0) {
        return null;
      }
      final ref = r.reference.text.trim();
      out.add(
        OpeningCohortInput(
          containerItemId: r.itemId!,
          rateCentavos: rate,
          containers: n,
          reference: ref.isEmpty ? null : ref,
        ),
      );
    }
    return out;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final inputs = _inputs;
    if (inputs == null) {
      setState(() => _error = l10n.openingErrRows);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(depositOpeningRepositoryProvider)
          .postOpening(
            OpeningCommand(
              operationId: _operationId,
              cohorts: inputs,
              confirmed: _confirmed,
            ),
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = saleErrorText(l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final inputs = _inputs;
    final total = inputs?.fold(0, (s, c) => s + c.rateCentavos * c.containers);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: l10n.openingTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: FutureBuilder<List<InventoryItem>>(
            future: _pools,
            builder: (context, snap) {
              final pools = snap.data;
              if (pools == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                key: const Key('opening-form'),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(l10n.openingHint, style: theme.textTheme.bodyLarge),
                  if (pools.isEmpty) SaleErrorText(l10n.openingNoContainers),
                  for (final (i, r) in _rows.indexed) ...[
                    const Divider(height: 24),
                    DropdownButtonFormField<String>(
                      key: Key('opening-pool-$i'),
                      initialValue: r.itemId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.openingContainer,
                      ),
                      items: [
                        for (final p in pools)
                          DropdownMenuItem(
                            value: p.id,
                            child: Text(p.displayName),
                          ),
                      ],
                      onChanged: (v) => setState(() => r.itemId = v),
                    ),
                    TextField(
                      key: Key('opening-rate-$i'),
                      controller: r.rate,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.openingRate,
                        prefixText: '₱',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    TextField(
                      key: Key('opening-count-$i'),
                      controller: r.count,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(labelText: l10n.openingCount),
                      onChanged: (_) => setState(() {}),
                    ),
                    TextField(
                      key: Key('opening-reference-$i'),
                      controller: r.reference,
                      maxLength: 80,
                      decoration: InputDecoration(
                        labelText: l10n.openingReference,
                      ),
                    ),
                    if (_rows.length > 1)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          key: Key('opening-remove-$i'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 56),
                          ),
                          onPressed: () => setState(() {
                            _rows.removeAt(i).dispose();
                          }),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(l10n.openingRemoveRow),
                        ),
                      ),
                  ],
                  if (_rows.length < DepositOpeningRepository.maxCohorts)
                    OutlinedButton.icon(
                      key: const Key('opening-add-row'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: () => setState(() => _rows.add(_Row())),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.openingAddRow),
                    ),
                  const SizedBox(height: 12),
                  if (total != null)
                    Text(
                      l10n.openingTotal(peso(total)),
                      key: const Key('opening-total'),
                      style: theme.textTheme.titleLarge,
                    ),
                  CheckboxListTile(
                    key: const Key('opening-confirm'),
                    value: _confirmed,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.openingConfirm),
                    onChanged: (v) => setState(() => _confirmed = v ?? false),
                  ),
                  if (_error != null) SaleErrorText(_error!),
                  const SizedBox(height: 8),
                  FilledButton(
                    key: const Key('opening-save'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                    ),
                    onPressed: _saving || !_confirmed || inputs == null
                        ? null
                        : _save,
                    child: Text(l10n.openingSave),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
