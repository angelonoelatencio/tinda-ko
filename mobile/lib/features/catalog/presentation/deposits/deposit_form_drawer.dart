import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/centavos.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/deposits.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';

/// Sets (creates or edits) the bottle deposit of one size.
class DepositFormDrawer extends ConsumerStatefulWidget {
  const DepositFormDrawer({
    required this.variantId,
    required this.title,
    this.existing,
    super.key,
  });

  final String variantId;

  /// "Softdrink 8oz · 1 bote", shown at the top.
  final String title;
  final DepositRule? existing;

  @override
  ConsumerState<DepositFormDrawer> createState() => _DepositFormDrawerState();
}

class _DepositFormDrawerState extends ConsumerState<DepositFormDrawer> {
  late final _label = TextEditingController(
    text: widget.existing?.containerLabel ?? 'Bote',
  );
  late final _amount = TextEditingController(
    text: widget.existing == null
        ? ''
        : Centavos.toInputText(widget.existing!.depositCentavos),
  );
  late final _count = TextEditingController(
    text: '${widget.existing?.containersPerUnit ?? 1}',
  );
  late final String _initial = _snapshot();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_label, _amount, _count]) {
      c.dispose();
    }
    super.dispose();
  }

  String _snapshot() => '${_label.text}|${_amount.text}|${_count.text}';

  Future<void> _close() async {
    if (_snapshot() != _initial && !_saving) {
      final l10n = AppLocalizations.of(context);
      final ok = await showConfirmDialog(
        context,
        title: l10n.discardTitle,
        body: l10n.discardBody,
        confirmLabel: l10n.discard,
        cancelLabel: l10n.keepEditing,
        destructive: true,
      );
      if (!ok) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final amount = Centavos.tryParsePeso(_amount.text);
    final count = int.tryParse(_count.text.trim());
    if (amount == null || count == null) {
      setState(() => _error = l10n.errDeposit);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(depositRepositoryProvider)
          .save(
            DepositRule(
              variantId: widget.variantId,
              containerLabel: _label.text,
              depositCentavos: amount,
              containersPerUnit: count,
              active: widget.existing?.active ?? true,
            ),
            expectedVersion: widget.existing?.version,
          );
      if (mounted) Navigator.of(context).pop();
    } on DepositException catch (e) {
      if (mounted) setState(() => _error = depositErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Column(
        children: [
          DrawerHeaderBar(
            title: l10n.depositFormTitle,
            closeLabel: l10n.close,
            onClose: _close,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(widget.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(l10n.depositNote, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        key: const Key('deposit-error'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  key: const Key('deposit-label'),
                  controller: _label,
                  maxLength: 60,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.fieldContainerLabel,
                  ),
                ),
                TextField(
                  key: const Key('deposit-amount'),
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,₱]')),
                  ],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.fieldDepositAmount,
                    prefixText: '₱ ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('deposit-count'),
                  controller: _count,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.fieldContainersPerUnit,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : _close,
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('deposit-save'),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
