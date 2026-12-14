import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../data/deposit_opening_repository.dart';
import '../domain/sale_models.dart';
import 'opening_action_drawers.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// One opening cohort and its audit trail (opening, adjustments, refunds
/// and undone refunds). A refund still in effect can be undone here.
class OpeningDetailDrawer extends ConsumerWidget {
  const OpeningDetailDrawer({required this.cohortId, super.key});
  final String cohortId;

  String _kind(AppLocalizations l10n, OpeningEventView e) => switch (e.kind) {
    'opening' => l10n.openingTitle,
    'adjustment' => l10n.openingAdjust,
    'refund' => l10n.salesRefundDeposit,
    _ => l10n.salesUndoRefund,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cohort = ref
        .watch(openingCohortsProvider)
        .value
        ?.where((c) => c.id == cohortId)
        .firstOrNull;
    final events = ref.watch(openingEventsProvider(cohortId)).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: cohort == null
              ? l10n.openingTitle
              : '${cohort.containerLabel} · ${peso(cohort.rateCentavos)}',
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: cohort == null || events == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  key: const Key('opening-detail'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      l10n.openingOutstanding(
                        cohort.outstandingContainers,
                        peso(cohort.outstandingCentavos),
                      ),
                      key: const Key('opening-detail-outstanding'),
                      style: theme.textTheme.titleLarge,
                    ),
                    if (cohort.reference != null)
                      Text(cohort.reference!, style: theme.textTheme.bodyLarge),
                    const Divider(height: 24),
                    for (final e in events)
                      Card(
                        key: Key('opening-event-${e.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${_kind(l10n, e)} · ${e.containers > 0 ? '+' : ''}${e.containers}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  decoration: e.undone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              Text(
                                '${e.businessDate} · ${peso(e.amountCentavos)}'
                                '${e.paymentMethod == null ? '' : ' · ${paymentLabel(l10n, PaymentMethod.fromCode(e.paymentMethod!))}'}'
                                '${e.reason == null ? '' : ' · ${e.reason}'}',
                              ),
                              if (e.kind == 'refund' && !e.undone)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    key: Key('opening-undo-${e.id}'),
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(48, 56),
                                    ),
                                    onPressed: () => showSideDrawer<bool>(
                                      context,
                                      dismissible: false,
                                      builder: (_) =>
                                          OpeningUndoDrawer(eventId: e.id),
                                    ),
                                    icon: const Icon(Icons.undo),
                                    label: Text(l10n.salesUndoRefund),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
