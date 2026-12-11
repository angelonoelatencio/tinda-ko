import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/addon_repository.dart';
import '../../domain/addons.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';

/// Confirms, then removes an add-on link (the add-on item itself stays).
Future<void> confirmDeleteAddon(
  BuildContext context,
  WidgetRef ref,
  AddonLinkView link,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showConfirmDialog(
    context,
    title: l10n.deleteAddonTitle,
    body: l10n.deleteAddonBody(link.target.displayName),
    confirmLabel: l10n.deleteAction,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref
        .read(addonRepositoryProvider)
        .deleteLink(link.rule.id, expectedVersion: link.rule.version);
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleted)));
  } on AddonException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(addonErrorText(l10n, e))));
  }
}
