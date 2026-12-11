import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product_errors.dart';
import '../domain/product_models.dart';
import 'product_error_text.dart';
import 'product_providers.dart';

/// Asks for confirmation (naming the product), then soft-deletes it with
/// all its sizes and photo. History and tombstones are kept.
Future<void> confirmDeleteProduct(
  BuildContext context,
  WidgetRef ref,
  ProductDetail product,
) async {
  final l10n = AppLocalizations.of(context);
  // Name what goes with it: add-on links, bottle deposits and favorites
  // that use this item are deactivated in the same transaction.
  final deps = await ref
      .read(productRepositoryProvider)
      .countDependents(product.id);
  if (!context.mounted) return;
  final hasDeps = deps.addonLinks + deps.deposits + deps.favorites > 0;
  final ok = await showConfirmDialog(
    context,
    title: l10n.deleteProductTitle(product.name),
    body: hasDeps
        ? '${l10n.deleteProductBody}\n\n'
              '${l10n.deleteDependentsNote(deps.addonLinks, deps.deposits, deps.favorites)}'
        : l10n.deleteProductBody,
    confirmLabel: l10n.deleteAction,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref
        .read(productRepositoryProvider)
        .deleteProduct(product.id, expectedVersion: product.version);
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleted)));
  } on ProductException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(productErrorText(l10n, e))));
  }
}
