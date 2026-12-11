import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/centavos.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/side_drawer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/product_models.dart';
import '../../data/addon_repository.dart';
import '../../domain/addons.dart';
import '../catalog_labels.dart';
import '../catalog_providers.dart';

/// Links an add-on (service, charge or product) to [product], or edits the
/// selection rules of an existing link. Target and size are fixed once
/// created.
class AddonFormDrawer extends ConsumerStatefulWidget {
  const AddonFormDrawer({required this.product, this.existing, super.key});

  final ProductDetail product;
  final AddonLinkView? existing;

  @override
  ConsumerState<AddonFormDrawer> createState() => _AddonFormDrawerState();
}

class _AddonFormDrawerState extends ConsumerState<AddonFormDrawer> {
  late final AddonRule? _rule = widget.existing?.rule;
  late String? _targetId = _rule?.addonVariantId;
  late String? _parentVariantId = _rule?.parentVariantId;
  late bool _required = _rule?.required ?? false;
  late ChargePer _chargePer = _rule?.chargePer ?? ChargePer.unit;
  late bool _active = _rule?.active ?? true;
  late final _default = TextEditingController(
    text: '${_rule?.defaultQuantity ?? 0}',
  );
  late final _min = TextEditingController(text: '${_rule?.minQuantity ?? 0}');
  late final _max = TextEditingController(text: '${_rule?.maxQuantity ?? 1}');
  late final String _initial = _snapshot();
  late final Future<List<CatalogVariantRef>> _candidates = ref
      .read(addonRepositoryProvider)
      .candidates(excludeProductId: widget.product.id);
  String? _error;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    for (final c in [_default, _min, _max]) {
      c.dispose();
    }
    super.dispose();
  }

  String _snapshot() => [
    _targetId,
    _parentVariantId,
    _required,
    _chargePer.code,
    _active,
    _default.text,
    _min.text,
    _max.text,
  ].join('|');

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
    final def = int.tryParse(_default.text.trim());
    final min = int.tryParse(_min.text.trim());
    final max = int.tryParse(_max.text.trim());
    if (_targetId == null) {
      setState(() => _error = l10n.errAddonInactive);
      return;
    }
    if (def == null || min == null || max == null) {
      setState(() => _error = l10n.errAddonBounds);
      return;
    }
    final rule = AddonRule(
      parentProductId: widget.product.id,
      parentVariantId: _parentVariantId,
      addonVariantId: _targetId!,
      required: _required,
      chargePer: _chargePer,
      defaultQuantity: def,
      minQuantity: min,
      maxQuantity: max,
      active: _active,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(addonRepositoryProvider);
      final existing = widget.existing;
      if (existing == null) {
        await repo.createLink(rule);
      } else {
        await repo.updateLink(
          existing.rule.id,
          expectedVersion: existing.rule.version,
          rule: rule,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on AddonException catch (e) {
      if (mounted) setState(() => _error = addonErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget intField(TextEditingController c, String label, Key key) =>
        TextField(
          key: key,
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label),
        );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Column(
        children: [
          DrawerHeaderBar(
            title: _isEdit ? l10n.editAddonTitle : l10n.newAddonTitle,
            closeLabel: l10n.close,
            onClose: _close,
          ),
          Expanded(
            child: ListView(
              key: const Key('addon-form'),
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        key: const Key('addon-error'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                Text(widget.product.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                if (_isEdit)
                  Text(
                    widget.existing!.target.displayName,
                    style: theme.textTheme.titleMedium,
                  )
                else
                  FutureBuilder<List<CatalogVariantRef>>(
                    future: _candidates,
                    builder: (context, snap) => DropdownButtonFormField<String>(
                      key: const Key('addon-target'),
                      initialValue: _targetId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.fieldAddonItem,
                      ),
                      items: [
                        for (final c in snap.data ?? const [])
                          DropdownMenuItem(
                            value: c.variantId,
                            child: Text(
                              '${c.displayName} · '
                              '${kindLabel(l10n, c.kind)} · '
                              '${Centavos.formatPeso(c.priceCentavos)}',
                            ),
                          ),
                      ],
                      onChanged: (id) => setState(() => _targetId = id),
                    ),
                  ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  key: const Key('addon-applies-to'),
                  initialValue: _parentVariantId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fieldAppliesTo),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.allSizes)),
                    for (final v in widget.product.variants)
                      DropdownMenuItem(value: v.id, child: Text(v.label)),
                  ],
                  onChanged: _isEdit
                      ? null
                      : (id) => setState(() => _parentVariantId = id),
                ),
                const SizedBox(height: 16),
                SegmentedButton<bool>(
                  key: const Key('addon-required'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l10n.addonOptional),
                    ),
                    ButtonSegment(value: true, label: Text(l10n.addonRequired)),
                  ],
                  selected: {_required},
                  onSelectionChanged: (s) => setState(() {
                    _required = s.single;
                    if (_required && (int.tryParse(_min.text) ?? 0) < 1) {
                      _min.text = '1';
                      if ((int.tryParse(_default.text) ?? 0) < 1) {
                        _default.text = '1';
                      }
                    }
                  }),
                ),
                const SizedBox(height: 16),
                Text(l10n.fieldChargePer, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<ChargePer>(
                  key: const Key('addon-charge-per'),
                  showSelectedIcon: false,
                  segments: [
                    for (final c in ChargePer.values)
                      ButtonSegment(
                        value: c,
                        label: Text(chargePerLabel(l10n, c)),
                      ),
                  ],
                  selected: {_chargePer},
                  onSelectionChanged: (s) =>
                      setState(() => _chargePer = s.single),
                ),
                const SizedBox(height: 12),
                intField(
                  _default,
                  l10n.fieldDefaultQty,
                  const Key('addon-default'),
                ),
                const SizedBox(height: 8),
                intField(_min, l10n.fieldMinQty, const Key('addon-min')),
                const SizedBox(height: 8),
                intField(_max, l10n.fieldMaxQty, const Key('addon-max')),
                if (_isEdit)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.addonActive),
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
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
                    key: const Key('addon-save'),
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
