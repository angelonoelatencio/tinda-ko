import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../data/financial_repository.dart';
import 'fee_preview_card.dart';

/// Read-only fee setting with its tiers and a worked example.
class FinancialDetailDrawer extends StatelessWidget {
  const FinancialDetailDrawer({required this.service, super.key});

  final FinancialServiceView service;

  @override
  Widget build(BuildContext context) {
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
              Text(service.providerLabel, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${directionLabel(l10n, service.direction)} · '
                '${collectionLabel(l10n, service.collection)}',
                style: theme.textTheme.bodyLarge,
              ),
              if (!service.active)
                Text(
                  l10n.notYetAvailableShort,
                  style: theme.textTheme.bodyMedium,
                ),
              const Divider(height: 32),
              Semantics(
                header: true,
                child: Text(
                  l10n.feeTiersHeader,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              for (final t in service.tiers)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    tierSummary(l10n, t),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              const SizedBox(height: 16),
              FeePreviewCard(
                direction: service.direction,
                collection: service.collection,
                tiers: service.tiers,
              ),
              const SizedBox(height: 12),
              Text(l10n.financialNote, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
