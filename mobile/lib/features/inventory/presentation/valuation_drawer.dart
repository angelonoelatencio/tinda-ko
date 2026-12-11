import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';

/// Halaga ng Imbentaryo (owner): carrying value of stock by group, each
/// stock counted once. Never includes services, charges or customer
/// deposits. Incomplete when some stock has unknown cost or no count.
class ValuationDrawer extends ConsumerWidget {
  const ValuationDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.invValuationTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: FutureBuilder<InventoryValuation>(
            future: ref.read(inventoryRepositoryProvider).valuation(),
            builder: (context, snap) {
              final v = snap.data;
              if (v == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                key: const Key('valuation'),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    Centavos.formatPeso(v.knownTotal),
                    key: const Key('valuation-total'),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (v.incomplete)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.invValuationIncomplete,
                              key: const Key('valuation-incomplete'),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 32),
                  for (final k in InventoryItemKind.values)
                    if (v.groups[k]!.pools > 0)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 64,
                        title: Text(
                          kindLabel(l10n, k),
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          [
                            l10n.invValuationPools(v.groups[k]!.pools),
                            if (v.groups[k]!.unknownCostPools > 0)
                              l10n.invValuationUnknownPools(
                                v.groups[k]!.unknownCostPools,
                              ),
                            if (v.groups[k]!.uninitializedPools > 0)
                              l10n.invValuationUncounted(
                                v.groups[k]!.uninitializedPools,
                              ),
                          ].join('\n'),
                        ),
                        trailing: Text(
                          Centavos.formatPeso(v.groups[k]!.knownValue),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                  const SizedBox(height: 16),
                  Text(l10n.invValuationNote),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
