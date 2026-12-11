import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/units.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';

/// Confirms, then deletes an owner unit. Refused while prices use it.
Future<void> confirmDeleteUnit(
  BuildContext context,
  WidgetRef ref,
  UnitDef unit,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showConfirmDialog(
    context,
    title: l10n.deleteUnitTitle,
    body: l10n.deleteUnitBody(unitName(l10n, unit)),
    confirmLabel: l10n.deleteAction,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref
        .read(unitRepositoryProvider)
        .deleteUnit(unit.id, expectedVersion: unit.version);
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleted)));
  } on UnitException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(unitErrorText(l10n, e))));
  }
}
