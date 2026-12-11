import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../data/financial_repository.dart';
import '../domain/fees.dart';

/// Confirms, then deletes a fee setting with its tiers.
Future<void> confirmDeleteFinancial(
  BuildContext context,
  WidgetRef ref,
  FinancialServiceView service,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showConfirmDialog(
    context,
    title: l10n.deleteFinancialTitle,
    body: l10n.deleteFinancialBody(service.providerLabel),
    confirmLabel: l10n.deleteAction,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref
        .read(financialRepositoryProvider)
        .deleteService(service.id, expectedVersion: service.version);
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleted)));
  } on FeeException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(feeErrorText(l10n, e))));
  }
}
