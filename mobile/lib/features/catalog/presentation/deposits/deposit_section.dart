import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/centavos.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/product_models.dart';
import '../../domain/deposits.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';
import 'deposit_form_drawer.dart';

enum _DepositAction { set, remove }

/// Deposito sa Bote for each size of a product, with actions when
/// [editable].
class DepositSection extends ConsumerWidget {
  const DepositSection({
    required this.product,
    required this.editable,
    super.key,
  });

  final ProductDetail product;
  final bool editable;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    DepositRule rule,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.removeDeposit,
      body: l10n.depositSummary(
        rule.containerLabel,
        Centavos.formatPeso(rule.depositCentavos),
        rule.containersPerUnit,
      ),
      confirmLabel: l10n.deleteAction,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(depositRepositoryProvider)
          .delete(rule.id, expectedVersion: rule.version);
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleted)));
    } on DepositException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(depositErrorText(l10n, e))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ids = product.variants.map((v) => v.id).join(',');
    final rules = ref.watch(depositRulesProvider(ids)).value ?? const {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.depositHeader, style: theme.textTheme.titleMedium),
        ),
        for (final (i, v) in product.variants.indexed)
          ListTile(
            key: Key('deposit-$i'),
            contentPadding: EdgeInsets.zero,
            title: Text(v.label),
            subtitle: Text(switch (rules[v.id]) {
              null => l10n.depositNone,
              final r => l10n.depositSummary(
                r.containerLabel,
                Centavos.formatPeso(r.depositCentavos),
                r.containersPerUnit,
              ),
            }),
            trailing: !editable
                ? null
                : PopupMenuButton<_DepositAction>(
                    key: Key('deposit-menu-$i'),
                    tooltip: l10n.productActions(v.label),
                    onSelected: (a) => switch (a) {
                      _DepositAction.set => showSideDrawer<void>(
                        context,
                        dismissible: false,
                        builder: (_) => DepositFormDrawer(
                          variantId: v.id,
                          title: '${product.name} · ${v.label}',
                          existing: rules[v.id],
                        ),
                      ),
                      _DepositAction.remove => _remove(
                        context,
                        ref,
                        rules[v.id]!,
                      ),
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _DepositAction.set,
                        child: ListTile(
                          leading: const Icon(Icons.edit_outlined),
                          title: Text(l10n.setDeposit),
                        ),
                      ),
                      if (rules[v.id] != null)
                        PopupMenuItem(
                          value: _DepositAction.remove,
                          child: ListTile(
                            leading: const Icon(Icons.delete_outline),
                            title: Text(l10n.removeDeposit),
                          ),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}
