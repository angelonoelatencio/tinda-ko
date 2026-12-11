import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/units.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';
import 'unit_delete_dialog.dart';
import 'unit_detail_drawer.dart';
import 'unit_form_drawer.dart';

enum _UnitAction { view, edit, delete }

/// Mga Unit: list landing page. Standard units can only be viewed.
class UnitListScreen extends ConsumerWidget {
  const UnitListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final units = ref.watch(unitsProvider);

    Future<void> openForm([UnitDef? existing]) => showSideDrawer<void>(
      context,
      dismissible: false,
      builder: (_) => UnitFormDrawer(existing: existing),
    );

    void onAction(_UnitAction a, UnitDef u) => switch (a) {
      _UnitAction.view => showSideDrawer<void>(
        context,
        builder: (_) => UnitDetailDrawer(unit: u),
      ),
      _UnitAction.edit => openForm(u),
      _UnitAction.delete => confirmDeleteUnit(context, ref, u),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.unitsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-unit'),
        onPressed: openForm,
        icon: const Icon(Icons.add),
        label: Text(l10n.addUnit),
      ),
      body: SafeArea(
        child: units.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.loadError)),
          data: (list) => ListView.separated(
            key: const Key('unit-list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final u = list[i];
              final name = unitName(l10n, u);
              return Card(
                child: ListTile(
                  key: Key('unit-${u.code ?? u.id}'),
                  minVerticalPadding: 12,
                  title: Text(name),
                  subtitle: Text(
                    '${u.isStandard ? l10n.unitStandard : l10n.unitCustom} · '
                    '${l10n.unitSize(dimensionLabel(l10n, u.dimension), u.factor)}',
                  ),
                  trailing: PopupMenuButton<_UnitAction>(
                    key: Key('unit-menu-${u.code ?? u.id}'),
                    tooltip: l10n.productActions(name),
                    iconSize: 28,
                    onSelected: (a) => onAction(a, u),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _UnitAction.view,
                        child: ListTile(
                          leading: const Icon(Icons.info_outline),
                          title: Text(l10n.viewDetails),
                        ),
                      ),
                      if (!u.isStandard) ...[
                        PopupMenuItem(
                          value: _UnitAction.edit,
                          child: ListTile(
                            leading: const Icon(Icons.edit_outlined),
                            title: Text(l10n.editAction),
                          ),
                        ),
                        PopupMenuItem(
                          value: _UnitAction.delete,
                          child: ListTile(
                            leading: const Icon(Icons.delete_outline),
                            title: Text(l10n.deleteAction),
                          ),
                        ),
                      ],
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
