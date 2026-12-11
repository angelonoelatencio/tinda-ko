import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/centavos.dart';
import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/product_models.dart';
import '../../data/addon_repository.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';
import 'addon_delete_dialog.dart';
import 'addon_form_drawer.dart';

enum _AddonAction { edit, delete }

/// Dagdag Bayad configured for a product, with actions when [editable].
class AddonSection extends ConsumerWidget {
  const AddonSection({
    required this.product,
    required this.editable,
    super.key,
  });

  final ProductDetail product;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final links = ref.watch(addonLinksProvider(product.id)).value ?? const [];

    Future<void> openForm([AddonLinkView? existing]) => showSideDrawer<void>(
      context,
      dismissible: false,
      builder: (_) => AddonFormDrawer(product: product, existing: existing),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.addonsHeader, style: theme.textTheme.titleMedium),
        ),
        if (links.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.addonsEmpty, style: theme.textTheme.bodyLarge),
          ),
        for (final (i, link) in links.indexed)
          ListTile(
            key: Key('addon-$i'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${link.target.displayName} · '
              '${Centavos.formatPeso(link.target.priceCentavos)}',
            ),
            subtitle: Text(
              [
                l10n.addonSummary(
                  link.rule.required ? l10n.addonRequired : l10n.addonOptional,
                  chargePerLabel(l10n, link.rule.chargePer),
                  link.rule.minQuantity,
                  link.rule.maxQuantity,
                ),
                link.parentVariantLabel ?? l10n.allSizes,
                if (!link.rule.active) l10n.notYetAvailableShort,
              ].join(' · '),
            ),
            trailing: !editable
                ? null
                : PopupMenuButton<_AddonAction>(
                    key: Key('addon-menu-$i'),
                    tooltip: l10n.productActions(link.target.displayName),
                    onSelected: (a) => switch (a) {
                      _AddonAction.edit => openForm(link),
                      _AddonAction.delete => confirmDeleteAddon(
                        context,
                        ref,
                        link,
                      ),
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _AddonAction.edit,
                        child: ListTile(
                          leading: const Icon(Icons.edit_outlined),
                          title: Text(l10n.editAction),
                        ),
                      ),
                      PopupMenuItem(
                        value: _AddonAction.delete,
                        child: ListTile(
                          leading: const Icon(Icons.delete_outline),
                          title: Text(l10n.deleteAction),
                        ),
                      ),
                    ],
                  ),
          ),
        if (editable)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('add-addon'),
              onPressed: openForm,
              icon: const Icon(Icons.add),
              label: Text(l10n.addAddon),
            ),
          ),
      ],
    );
  }
}
