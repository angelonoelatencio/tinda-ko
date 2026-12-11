import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import 'inventory_format.dart';
import 'inventory_providers.dart';

/// Shared behaviour of the posting forms: one operation ID per opened form
/// (a retry or double tap posts once), confirmation before posting, busy
/// state and a readable error. The scan itself never posts; only Save does.
abstract class InventoryFormState<W extends ConsumerStatefulWidget>
    extends ConsumerState<W> {
  final operationId = newOperationId();
  bool saving = false;
  String? error;

  void fail(String message) => setState(() => error = message);

  /// Asks to confirm [body], then runs [action]. Pops the drawer with true
  /// when it succeeds (unless [pop] is false); returns whether it posted.
  Future<bool> submit({
    required String title,
    required String body,
    required Future<Object?> Function() action,
    bool pop = true,
    bool destructive = false,
  }) async {
    if (saving) return false;
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: title,
      body: body,
      confirmLabel: l10n.invConfirmPost,
      cancelLabel: l10n.cancel,
      destructive: destructive,
    );
    if (!ok || !mounted) return false;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await action();
      if (!mounted) return true;
      if (pop) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => saving = false);
      }
      return true;
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = inventoryErrorText(l10n, e);
        });
      }
      return false;
    }
  }
}
