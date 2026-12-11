import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/inventory_models.dart';
import 'inventory_detail_drawer.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';

/// Galaw ng Stock: the ledger, newest first, 50 at a time. A posting can be
/// undone (reversed) from its menu when that is still exactly safe.
class InventoryHistoryScreen extends ConsumerStatefulWidget {
  const InventoryHistoryScreen({this.itemId, super.key});
  final String? itemId;

  @override
  ConsumerState<InventoryHistoryScreen> createState() =>
      _InventoryHistoryScreenState();
}

class _InventoryHistoryScreenState
    extends ConsumerState<InventoryHistoryScreen> {
  static const _pageSize = 50;
  final _rows = <InventoryMovement>[];
  InventoryDocType? _type;
  var _loading = false;
  var _more = true;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() => _loading = true);
    final page = await ref
        .read(inventoryRepositoryProvider)
        .movements(
          itemId: widget.itemId,
          type: _type,
          beforeSequence: reset || _rows.isEmpty ? null : _rows.last.sequence,
          limit: _pageSize,
        );
    if (!mounted) return;
    setState(() {
      if (reset) _rows.clear();
      _rows.addAll(page);
      _more = page.length == _pageSize;
      _loading = false;
    });
  }

  bool _reversible(InventoryMovement m) =>
      m.reversedByDocumentId == null &&
      m.docType != InventoryDocType.opening &&
      m.docType != InventoryDocType.reversal;

  Future<void> _reverse(InventoryMovement m) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.invReverseTitle,
      body: l10n.invReverseBody(docTypeLabel(l10n, m.docType)),
      confirmLabel: l10n.invReverse,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .post(
            (l) => l.reverse(
              operationId: newOperationId(),
              documentId: m.documentId,
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.invReversed)));
      await _load(reset: true);
    } on Object catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(inventoryErrorText(l10n, e)),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final owner =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.invHistoryTitle)),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: ListView(
                key: const Key('history-filter'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final t in <InventoryDocType?>[
                    null,
                    ...InventoryDocType.values,
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        key: Key('history-type-${t?.code ?? 'all'}'),
                        label: Text(
                          t == null ? l10n.allKinds : docTypeLabel(l10n, t),
                        ),
                        selected: _type == t,
                        onSelected: (_) {
                          _type = t;
                          _load(reset: true);
                        },
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _rows.isEmpty && !_loading
                  ? Center(child: Text(l10n.invNoMovements))
                  : ListView(
                      key: const Key('history-list'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 8, 24),
                      children: [
                        for (final m in _rows)
                          MovementTile(
                            movement: m,
                            owner: owner,
                            trailing: _reversible(m)
                                ? PopupMenuButton<void>(
                                    tooltip: l10n.invMovementActions,
                                    iconSize: 28,
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        onTap: () => _reverse(m),
                                        child: ListTile(
                                          leading: const Icon(Icons.undo),
                                          title: Text(l10n.invReverse),
                                        ),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        if (_more)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: OutlinedButton(
                              key: const Key('history-more'),
                              onPressed: _loading ? null : _load,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                              ),
                              child: Text(l10n.invShowMore),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
