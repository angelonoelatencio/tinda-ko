import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../products/domain/pricing.dart' show parsePercentToBps;
import '../data/financial_repository.dart';
import '../domain/fees.dart';
import 'fee_preview_card.dart';

/// Create (no [existing]) or edit a Cash In / Cash Out fee setting.
class FinancialFormDrawer extends ConsumerStatefulWidget {
  const FinancialFormDrawer({this.existing, super.key});

  final FinancialServiceView? existing;

  @override
  ConsumerState<FinancialFormDrawer> createState() =>
      _FinancialFormDrawerState();
}

class _TierDraft {
  _TierDraft([FeeTier? t])
    : from = TextEditingController(
        text: t == null ? '' : Centavos.toInputText(t.lowerCentavos),
      ),
      to = TextEditingController(
        text: t?.upperCentavos == null
            ? ''
            : Centavos.toInputText(t!.upperCentavos!),
      ),
      fixed = TextEditingController(
        text: t?.fixedCentavos == null
            ? ''
            : Centavos.toInputText(t!.fixedCentavos!),
      ),
      percent = TextEditingController(
        text: t?.percentBps == null ? '' : _bpsText(t!.percentBps!),
      ),
      min = TextEditingController(
        text: t?.minFeeCentavos == null
            ? ''
            : Centavos.toInputText(t!.minFeeCentavos!),
      ),
      max = TextEditingController(
        text: t?.maxFeeCentavos == null
            ? ''
            : Centavos.toInputText(t!.maxFeeCentavos!),
      ),
      mode = t?.mode ?? FeeMode.fixed;

  static String _bpsText(int bps) =>
      '${bps ~/ 100}.${(bps % 100).toString().padLeft(2, '0')}';

  final Key key = UniqueKey();
  final TextEditingController from;
  final TextEditingController to;
  final TextEditingController fixed;
  final TextEditingController percent;
  final TextEditingController min;
  final TextEditingController max;
  FeeMode mode;

  static int? _money(TextEditingController c) =>
      c.text.trim().isEmpty ? null : Centavos.tryParsePeso(c.text);

  /// Parsed tier, or null when some typed value is not a number yet.
  FeeTier? tier() {
    final lower = Centavos.tryParsePeso(from.text);
    if (lower == null) return null;
    if (to.text.trim().isNotEmpty && _money(to) == null) return null;
    if (min.text.trim().isNotEmpty && _money(min) == null) return null;
    if (max.text.trim().isNotEmpty && _money(max) == null) return null;
    final fixedValue = Centavos.tryParsePeso(fixed.text);
    final bps = parsePercentToBps(percent.text);
    if (mode == FeeMode.fixed && fixedValue == null) return null;
    if (mode == FeeMode.percent && bps == null) return null;
    return FeeTier(
      lowerCentavos: lower,
      upperCentavos: _money(to),
      mode: mode,
      fixedCentavos: mode == FeeMode.fixed ? fixedValue : null,
      percentBps: mode == FeeMode.percent ? bps : null,
      minFeeCentavos: _money(min),
      maxFeeCentavos: _money(max),
    );
  }

  String snapshot() => [
    from.text,
    to.text,
    fixed.text,
    percent.text,
    min.text,
    max.text,
    mode.code,
  ].join('|');

  void dispose() {
    for (final c in [from, to, fixed, percent, min, max]) {
      c.dispose();
    }
  }
}

class _FinancialFormDrawerState extends ConsumerState<FinancialFormDrawer> {
  late final _provider = TextEditingController(
    text: widget.existing?.providerLabel,
  );
  late FinancialDirection _direction =
      widget.existing?.direction ?? FinancialDirection.cashIn;
  late FeeCollection _collection =
      widget.existing?.collection ?? FeeCollection.added;
  late bool _active = widget.existing?.active ?? true;
  late final List<_TierDraft> _tiers = [
    for (final t in widget.existing?.tiers ?? const <FeeTier>[]) _TierDraft(t),
    if (widget.existing == null) _TierDraft(),
  ];
  final _scroll = ScrollController();
  late final String _initial;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _initial = _snapshot();
  }

  @override
  void dispose() {
    _provider.dispose();
    _scroll.dispose();
    for (final t in _tiers) {
      t.dispose();
    }
    super.dispose();
  }

  String _snapshot() => [
    _provider.text,
    _direction.code,
    _collection.code,
    _active,
    for (final t in _tiers) t.snapshot(),
  ].join('\u0001');

  List<FeeTier>? _parsedTiers() {
    final out = <FeeTier>[];
    for (final t in _tiers) {
      final tier = t.tier();
      if (tier == null) return null;
      out.add(tier);
    }
    return out;
  }

  /// The schedule when it is complete and valid, for the live example.
  List<FeeTier>? _validTiers() {
    final parsed = _parsedTiers();
    if (parsed == null) return null;
    try {
      return FeeSchedule.validate(parsed);
    } on FeeException {
      return null;
    }
  }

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

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _error = message);
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final tiers = _parsedTiers();
    if (tiers == null) {
      _showError(l10n.errFeeValue);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(financialRepositoryProvider);
      final existing = widget.existing;
      if (existing == null) {
        await repo.createService(
          providerLabel: _provider.text,
          direction: _direction,
          collection: _collection,
          tiers: tiers,
        );
      } else {
        await repo.updateService(
          existing.id,
          expectedVersion: existing.version,
          providerLabel: _provider.text,
          collection: _collection,
          active: _active,
          tiers: tiers,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on FeeException catch (e) {
      _showError(feeErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final money = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,₱]'))];
    const decimal = TextInputType.numberWithOptions(decimal: true);

    Widget moneyField(
      TextEditingController c,
      String label,
      Key key, {
      String? prefix = '₱ ',
    }) => TextField(
      key: key,
      controller: c,
      keyboardType: decimal,
      inputFormatters: money,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label, prefixText: prefix),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Column(
        children: [
          DrawerHeaderBar(
            title: widget.existing == null
                ? l10n.newFinancialTitle
                : l10n.editFinancialTitle,
            closeLabel: l10n.close,
            onClose: _close,
          ),
          Expanded(
            child: ListView(
              key: const Key('financial-form'),
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                16 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              children: [
                Text(l10n.financialNote, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        key: const Key('financial-error'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                TextField(
                  key: const Key('financial-provider'),
                  controller: _provider,
                  maxLength: FinancialRepository.maxLabelLength,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: l10n.fieldProvider),
                ),
                Text(l10n.fieldDirection, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<FinancialDirection>(
                  key: const Key('financial-direction'),
                  showSelectedIcon: false,
                  segments: [
                    for (final d in FinancialDirection.values)
                      ButtonSegment(
                        value: d,
                        label: Text(directionLabel(l10n, d)),
                      ),
                  ],
                  selected: {_direction},
                  // Direction is fixed once created.
                  onSelectionChanged: widget.existing != null
                      ? null
                      : (s) => setState(() {
                          _direction = s.single;
                          _collection = FeeCollection.allowedFor(_direction)
                              .first;
                        }),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<FeeCollection>(
                  key: ValueKey('financial-collection-${_direction.code}'),
                  initialValue: _collection,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fieldCollection),
                  items: [
                    for (final c in FeeCollection.allowedFor(_direction))
                      DropdownMenuItem(
                        value: c,
                        child: Text(collectionLabel(l10n, c)),
                      ),
                  ],
                  onChanged: (c) => setState(() => _collection = c!),
                ),
                if (widget.existing != null)
                  SwitchListTile(
                    key: const Key('financial-active'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.fieldActive),
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                  ),
                const Divider(height: 32),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.feeTiersHeader,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                for (final (i, t) in _tiers.indexed)
                  Card(
                    key: t.key,
                    margin: const EdgeInsets.only(top: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.tierHeading(i + 1),
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              if (_tiers.length > 1)
                                IconButton(
                                  tooltip: l10n.removeTier(i + 1),
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => setState(
                                    () => _tiers.removeAt(i).dispose(),
                                  ),
                                ),
                            ],
                          ),
                          moneyField(
                            t.from,
                            l10n.fieldTierFrom,
                            Key('tier-$i-from'),
                          ),
                          const SizedBox(height: 8),
                          moneyField(t.to, l10n.fieldTierTo, Key('tier-$i-to')),
                          const SizedBox(height: 12),
                          SegmentedButton<FeeMode>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: FeeMode.fixed,
                                label: Text(l10n.feeFixed),
                              ),
                              ButtonSegment(
                                value: FeeMode.percent,
                                label: Text(l10n.feePercent),
                              ),
                            ],
                            selected: {t.mode},
                            onSelectionChanged: (s) =>
                                setState(() => t.mode = s.single),
                          ),
                          const SizedBox(height: 8),
                          if (t.mode == FeeMode.fixed)
                            moneyField(
                              t.fixed,
                              l10n.fieldFee,
                              Key('tier-$i-fixed'),
                            )
                          else ...[
                            moneyField(
                              t.percent,
                              l10n.fieldPercent,
                              Key('tier-$i-percent'),
                              prefix: null,
                            ),
                            const SizedBox(height: 8),
                            moneyField(
                              t.min,
                              l10n.fieldMinFee,
                              Key('tier-$i-min'),
                            ),
                            const SizedBox(height: 8),
                            moneyField(
                              t.max,
                              l10n.fieldMaxFee,
                              Key('tier-$i-max'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const Key('add-tier'),
                  onPressed: () => setState(() => _tiers.add(_TierDraft())),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addTier),
                ),
                const SizedBox(height: 16),
                FeePreviewCard(
                  direction: _direction,
                  collection: _collection,
                  tiers: _validTiers(),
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
                    key: const Key('financial-save'),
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
