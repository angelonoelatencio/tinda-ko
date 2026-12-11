import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../data/financial_repository.dart';
import 'financial_delete_dialog.dart';
import 'financial_detail_drawer.dart';
import 'financial_form_drawer.dart';

enum _FinancialAction { view, edit, delete }

/// Cash In / Cash Out fee settings: list landing page.
class FinancialListScreen extends ConsumerWidget {
  const FinancialListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final services = ref.watch(financialServicesProvider);

    Future<void> openForm([FinancialServiceView? existing]) =>
        showSideDrawer<void>(
          context,
          dismissible: false,
          builder: (_) => FinancialFormDrawer(existing: existing),
        );

    void onAction(_FinancialAction a, FinancialServiceView s) => switch (a) {
      _FinancialAction.view => showSideDrawer<void>(
        context,
        builder: (_) => FinancialDetailDrawer(service: s),
      ),
      _FinancialAction.edit => openForm(s),
      _FinancialAction.delete => confirmDeleteFinancial(context, ref, s),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.financialTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-financial'),
        onPressed: openForm,
        icon: const Icon(Icons.add),
        label: Text(l10n.addFinancialService),
      ),
      body: SafeArea(
        child: services.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.loadError)),
          data: (list) => list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.financialEmpty,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                )
              : ListView.separated(
                  key: const Key('financial-list'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final s = list[i];
                    return Card(
                      child: ListTile(
                        minVerticalPadding: 12,
                        title: Text(s.providerLabel),
                        subtitle: Text(
                          '${directionLabel(l10n, s.direction)} · '
                          '${collectionLabel(l10n, s.collection)}',
                        ),
                        trailing: PopupMenuButton<_FinancialAction>(
                          key: Key('financial-menu-$i'),
                          tooltip: l10n.productActions(s.providerLabel),
                          iconSize: 28,
                          onSelected: (a) => onAction(a, s),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: _FinancialAction.view,
                              child: ListTile(
                                leading: const Icon(Icons.info_outline),
                                title: Text(l10n.viewDetails),
                              ),
                            ),
                            PopupMenuItem(
                              value: _FinancialAction.edit,
                              child: ListTile(
                                leading: const Icon(Icons.edit_outlined),
                                title: Text(l10n.editAction),
                              ),
                            ),
                            PopupMenuItem(
                              value: _FinancialAction.delete,
                              child: ListTile(
                                leading: const Icon(Icons.delete_outline),
                                title: Text(l10n.deleteAction),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
