import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/inventory_models.dart';
import 'inventory_actions.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';
import 'inventory_widgets.dart';

/// Detail of one stock item: on hand, per-size availability, low level,
/// average cost and value (owner mode), latest movements and actions.
class InventoryDetailDrawer extends ConsumerWidget {
  const InventoryDetailDrawer({required this.itemId, super.key});
  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;
    final item = ref.watch(inventoryItemProvider(itemId)).value;
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.viewDetails,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: item == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  key: const Key('inv-detail'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    ItemHeader(item: item),
                    Text(
                      kindLabel(l10n, item.kind),
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (item.categoryName != null) Text(item.categoryName!),
                    Text(
                      item.threshold == 0
                          ? l10n.invThresholdOff
                          : l10n.invThresholdValue(
                              formatQuantity(
                                l10n,
                                item.threshold,
                                item.dimension,
                              ),
                            ),
                    ),
                    if (owner && item.initialized) ...[
                      const Divider(height: 24),
                      Text(
                        averageCostText(l10n, item),
                        key: const Key('detail-average'),
                      ),
                      Text(
                        item.balance.valueIncomplete
                            ? l10n.invValueIncomplete(
                                Centavos.formatPeso(item.balance.value),
                              )
                            : l10n.invValueTotal(
                                Centavos.formatPeso(item.balance.value),
                              ),
                        key: const Key('detail-value'),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (item.balance.unknown > 0)
                        Text(
                          l10n.invUnknownQty(
                            formatQuantity(
                              l10n,
                              item.balance.unknown,
                              item.dimension,
                            ),
                          ),
                        ),
                    ],
                    const Divider(height: 24),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in InventoryAction.forItem(
                          item,
                          owner: owner,
                        ))
                          if (a != InventoryAction.details)
                            OutlinedButton.icon(
                              key: Key('detail-${a.name}'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(56, 56),
                              ),
                              onPressed: () =>
                                  runInventoryAction(context, item, a),
                              icon: Icon(a.icon),
                              label: Text(a.label(l10n)),
                            ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      l10n.invRecentMovements,
                      style: theme.textTheme.titleMedium,
                    ),
                    _RecentMovements(item: item, owner: owner),
                  ],
                ),
        ),
      ],
    );
  }
}

class _RecentMovements extends ConsumerWidget {
  const _RecentMovements({required this.item, required this.owner});
  final InventoryItem item;
  final bool owner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<InventoryMovement>>(
      // Keyed by balance version so it refreshes after each posting.
      key: ValueKey(item.balanceVersion),
      future: ref
          .read(inventoryRepositoryProvider)
          .movements(itemId: item.id, limit: 5),
      builder: (context, snap) {
        final rows = snap.data;
        if (rows == null) return const SizedBox(height: 48);
        if (rows.isEmpty) return Text(l10n.invNoMovements);
        return Column(
          children: [
            for (final m in rows) MovementTile(movement: m, owner: owner),
          ],
        );
      },
    );
  }
}

/// One ledger line: when, what, +/- quantity, balance after, value.
class MovementTile extends StatelessWidget {
  const MovementTile({
    required this.movement,
    required this.owner,
    this.trailing,
    super.key,
  });
  final InventoryMovement movement;
  final bool owner;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final m = movement;
    final when =
        DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
            .add_jm()
            .format(
              DateTime.fromMillisecondsSinceEpoch(
                m.postedAtUtc,
                isUtc: true,
              ).toLocal(),
            );
    final what = [
      docTypeLabel(l10n, m.docType),
      if (m.reason != null && m.docType != InventoryDocType.count)
        reasonLabel(l10n, m.reason!),
      if (m.reversedByDocumentId != null) l10n.invReversedTag,
    ].join(' · ');
    return ListTile(
      key: Key('move-${m.id}'),
      contentPadding: EdgeInsets.zero,
      minTileHeight: 64,
      title: Text('${m.itemName} — $what', style: theme.textTheme.titleSmall),
      subtitle: Text(
        [
          when,
          if (m.delta.quantity != 0)
            l10n.invMovementQty(
              formatSigned(l10n, m.delta.quantity, m.dimension),
              formatQuantity(l10n, m.after.quantity, m.dimension),
            ),
          if (owner && m.delta.value != 0)
            l10n.invMovementValue(
              '${m.delta.value > 0 ? '+' : '−'}${Centavos.formatPeso(m.delta.value.abs())}',
            ),
          if (m.reference != null) m.reference!,
          if (m.notes != null) m.notes!,
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: trailing,
    );
  }
}
