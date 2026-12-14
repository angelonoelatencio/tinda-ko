import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../data/deposit_opening_repository.dart';
import 'opening_action_drawers.dart';
import 'opening_batch_drawer.dart';
import 'opening_detail_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

enum _CohortAction { details, refund, adjust }

/// Panimulang Deposito (Day 4.1): bottle deposits customers paid before
/// TindaKo. One entry per store, never revenue or cash; each rate is its
/// own group (cohort) that is refunded or adjusted with an audit trail.
class OpeningDepositsScreen extends ConsumerWidget {
  const OpeningDepositsScreen({super.key});

  Future<void> _action(
    BuildContext context,
    _CohortAction a,
    OpeningCohortView c,
  ) => showSideDrawer<Object?>(
    context,
    dismissible: a == _CohortAction.details,
    builder: (_) => switch (a) {
      _CohortAction.details => OpeningDetailDrawer(cohortId: c.id),
      _CohortAction.refund => OpeningRefundDrawer(cohort: c),
      _CohortAction.adjust => OpeningAdjustDrawer(cohort: c),
    },
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cohorts = ref.watch(openingCohortsProvider);
    final list = cohorts.value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.openingTitle)),
      floatingActionButton: list != null && list.isEmpty
          ? FloatingActionButton.extended(
              key: const Key('opening-new'),
              onPressed: () => showSideDrawer<Object?>(
                context,
                dismissible: false,
                builder: (_) => const OpeningBatchDrawer(),
              ),
              icon: const Icon(Icons.add),
              label: Text(l10n.openingTitle),
            )
          : null,
      body: SafeArea(
        child: list == null
            ? const Center(child: CircularProgressIndicator())
            : list.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.openingEmpty,
                  key: const Key('opening-empty'),
                  style: theme.textTheme.titleMedium,
                ),
              )
            : ListView(
                key: const Key('opening-list'),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  for (final c in list)
                    Card(
                      key: Key('opening-row-${c.cohortNo}'),
                      child: ListTile(
                        minTileHeight: 72,
                        contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                        title: Text(
                          '${c.containerLabel} · ${peso(c.rateCentavos)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${l10n.openingOutstanding(c.outstandingContainers, peso(c.outstandingCentavos))}'
                          '${c.reference == null ? '' : ' · ${c.reference}'}',
                          key: Key('opening-outstanding-${c.cohortNo}'),
                        ),
                        onTap: () => _action(context, _CohortAction.details, c),
                        trailing: PopupMenuButton<_CohortAction>(
                          key: Key('opening-menu-${c.cohortNo}'),
                          tooltip: l10n.posMoreActions,
                          iconSize: 32,
                          onSelected: (a) => _action(context, a, c),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              key: const Key('opening-action-details'),
                              value: _CohortAction.details,
                              height: 56,
                              child: ListTile(
                                leading: const Icon(Icons.receipt_long),
                                title: Text(l10n.viewDetails),
                              ),
                            ),
                            if (c.outstandingContainers > 0)
                              PopupMenuItem(
                                key: const Key('opening-action-refund'),
                                value: _CohortAction.refund,
                                height: 56,
                                child: ListTile(
                                  leading: const Icon(Icons.recycling),
                                  title: Text(l10n.salesRefundDeposit),
                                ),
                              ),
                            PopupMenuItem(
                              key: const Key('opening-action-adjust'),
                              value: _CohortAction.adjust,
                              height: 56,
                              child: ListTile(
                                leading: const Icon(Icons.tune),
                                title: Text(l10n.openingAdjust),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
