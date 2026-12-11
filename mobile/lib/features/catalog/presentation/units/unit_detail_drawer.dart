import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/units.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';

/// Read-only view of a unit and how many price rules use it.
class UnitDetailDrawer extends ConsumerWidget {
  const UnitDetailDrawer({required this.unit, super.key});

  final UnitDef unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.detailsTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(unitName(l10n, unit), style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                unit.isStandard ? l10n.unitStandard : l10n.unitCustom,
                style: theme.textTheme.bodyLarge,
              ),
              const Divider(height: 32),
              Text(
                l10n.unitSize(
                  dimensionLabel(l10n, unit.dimension),
                  unit.factor,
                ),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              FutureBuilder<int>(
                future: ref.read(unitRepositoryProvider).usageCount(unit.id),
                builder: (context, snap) => Text(
                  snap.hasData ? l10n.unitUsage(snap.data!) : '',
                  key: const Key('unit-usage'),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
