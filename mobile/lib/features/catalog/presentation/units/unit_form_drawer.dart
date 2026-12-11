import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/units.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';

/// Create (no [existing]) or edit one of the owner's units.
class UnitFormDrawer extends ConsumerStatefulWidget {
  const UnitFormDrawer({this.existing, super.key});

  final UnitDef? existing;

  @override
  ConsumerState<UnitFormDrawer> createState() => _UnitFormDrawerState();
}

class _UnitFormDrawerState extends ConsumerState<UnitFormDrawer> {
  late final _label = TextEditingController(text: widget.existing?.label);
  late final _factor = TextEditingController(
    text: '${widget.existing?.factor ?? 1}',
  );
  late UnitDimension _dimension =
      widget.existing?.dimension ?? UnitDimension.count;
  late final String _initial = _snapshot();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _label.dispose();
    _factor.dispose();
    super.dispose();
  }

  String _snapshot() => '${_label.text}|${_factor.text}|${_dimension.code}';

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
    final factor = int.tryParse(_factor.text.trim());
    if (factor == null) {
      setState(() => _error = l10n.errUnitFactor);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(unitRepositoryProvider);
      final existing = widget.existing;
      if (existing == null) {
        await repo.createUnit(
          label: _label.text,
          dimension: _dimension,
          factor: factor,
        );
      } else {
        await repo.updateUnit(
          existing.id,
          expectedVersion: existing.version,
          label: _label.text,
          dimension: _dimension,
          factor: factor,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on UnitException catch (e) {
      if (mounted) setState(() => _error = unitErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Column(
        children: [
          DrawerHeaderBar(
            title: widget.existing == null
                ? l10n.newUnitTitle
                : l10n.editUnitTitle,
            closeLabel: l10n.close,
            onClose: _close,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        key: const Key('unit-error'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  key: const Key('unit-label'),
                  controller: _label,
                  autofocus: true,
                  maxLength: UnitDef.maxLabelLength,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: l10n.fieldUnitName),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<UnitDimension>(
                  key: const Key('unit-dimension'),
                  initialValue: _dimension,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fieldDimension),
                  items: [
                    for (final d in UnitDimension.values)
                      DropdownMenuItem(
                        value: d,
                        child: Text(dimensionLabel(l10n, d)),
                      ),
                  ],
                  onChanged: (d) => setState(() => _dimension = d!),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('unit-factor'),
                  controller: _factor,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.fieldFactor,
                    helperText: l10n.factorHelp,
                    helperMaxLines: 4,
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
                    key: const Key('unit-save'),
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
