import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../data/deposit_opening_repository.dart';
import '../domain/sale_models.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Shared frame of the opening-deposit action drawers: header, form list
/// (`opening-action-form`), error and one large save button.
class _ActionFrame extends StatelessWidget {
  const _ActionFrame({
    required this.title,
    required this.children,
    required this.saveLabel,
    required this.onSave,
    this.error,
    this.danger = false,
  });

  final String title;
  final List<Widget> children;
  final String saveLabel;
  final VoidCallback? onSave;
  final String? error;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: title,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            key: const Key('opening-action-form'),
            padding: const EdgeInsets.all(16),
            children: [
              ...children,
              if (error != null) SaleErrorText(error!),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('opening-action-save'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                  backgroundColor: danger ? theme.colorScheme.error : null,
                  foregroundColor: danger ? theme.colorScheme.onError : null,
                ),
                onPressed: onSave,
                child: Text(saveLabel),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

mixin _Submit<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  final operationId = newOperationId();
  var saving = false;
  String? error;

  Future<void> submit(Future<Object?> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = saleErrorText(l10n, e);
        });
      }
    }
  }
}

Widget _countField(
  Key key,
  TextEditingController c,
  String label,
  VoidCallback onChanged,
) => TextField(
  key: key,
  controller: c,
  keyboardType: TextInputType.number,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  decoration: InputDecoration(labelText: label),
  onChanged: (_) => onChanged(),
);

/// Pays back opening deposits for empties a customer brings: money out
/// with cash or GCash, the empties into the bottle stock at unknown cost.
class OpeningRefundDrawer extends ConsumerStatefulWidget {
  const OpeningRefundDrawer({required this.cohort, super.key});
  final OpeningCohortView cohort;

  @override
  ConsumerState<OpeningRefundDrawer> createState() =>
      _OpeningRefundDrawerState();
}

class _OpeningRefundDrawerState extends ConsumerState<OpeningRefundDrawer>
    with _Submit {
  final _count = TextEditingController();
  var _method = PaymentMethod.cash;
  var _bottles = false;
  var _money = false;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = widget.cohort;
    final n = int.tryParse(_count.text.trim()) ?? 0;
    final ok =
        !saving && n > 0 && n <= c.outstandingContainers && _bottles && _money;
    return _ActionFrame(
      title: l10n.salesRefundDeposit,
      saveLabel: l10n.salesRefundDeposit,
      error: error,
      onSave: ok
          ? () => submit(
              () => ref
                  .read(depositOpeningRepositoryProvider)
                  .refund(
                    operationId: operationId,
                    cohortId: c.id,
                    containers: n,
                    method: _method,
                    bottlesReceived: _bottles,
                    moneyGiven: _money,
                  ),
            )
          : null,
      children: [
        Text(
          '${c.containerLabel} · ${peso(c.rateCentavos)}',
          style: theme.textTheme.titleLarge,
        ),
        Text(
          l10n.openingOutstanding(
            c.outstandingContainers,
            peso(c.outstandingCentavos),
          ),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        _countField(
          const Key('opening-refund-count'),
          _count,
          l10n.openingRefundCount,
          () => setState(() {}),
        ),
        if (n > 0)
          Text(
            l10n.openingRefundAmount(peso(n * c.rateCentavos)),
            key: const Key('opening-refund-amount'),
            style: theme.textTheme.titleLarge,
          ),
        const SizedBox(height: 8),
        SegmentedButton<PaymentMethod>(
          key: const Key('opening-refund-method'),
          segments: [
            for (final m in PaymentMethod.values)
              ButtonSegment(value: m, label: Text(paymentLabel(l10n, m))),
          ],
          selected: {_method},
          onSelectionChanged: (s) => setState(() => _method = s.single),
        ),
        CheckboxListTile(
          key: const Key('opening-refund-bottles'),
          value: _bottles,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.refundBottlesReceived),
          onChanged: (v) => setState(() => _bottles = v ?? false),
        ),
        CheckboxListTile(
          key: const Key('opening-refund-money'),
          value: _money,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.openingMoneyGiven),
          onChanged: (v) => setState(() => _money = v ?? false),
        ),
      ],
    );
  }
}

/// Corrects the count of an opening cohort (never below zero) with a
/// reason; the original entry is never edited.
class OpeningAdjustDrawer extends ConsumerStatefulWidget {
  const OpeningAdjustDrawer({required this.cohort, super.key});
  final OpeningCohortView cohort;

  @override
  ConsumerState<OpeningAdjustDrawer> createState() =>
      _OpeningAdjustDrawerState();
}

class _OpeningAdjustDrawerState extends ConsumerState<OpeningAdjustDrawer>
    with _Submit {
  final _count = TextEditingController();
  final _reason = TextEditingController();
  var _add = false;

  @override
  void dispose() {
    _count.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = widget.cohort;
    final n = int.tryParse(_count.text.trim()) ?? 0;
    final after = c.outstandingContainers + (_add ? n : -n);
    final ok = !saving && n > 0 && after >= 0 && _reason.text.trim().isNotEmpty;
    return _ActionFrame(
      title: l10n.openingAdjust,
      saveLabel: l10n.openingAdjust,
      error: error,
      onSave: ok
          ? () => submit(
              () => ref
                  .read(depositOpeningRepositoryProvider)
                  .adjust(
                    operationId: operationId,
                    cohortId: c.id,
                    containers: _add ? n : -n,
                    reason: _reason.text,
                  ),
            )
          : null,
      children: [
        Text(
          '${c.containerLabel} · ${peso(c.rateCentavos)}',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          key: const Key('opening-adjust-direction'),
          segments: [
            ButtonSegment(value: false, label: Text(l10n.openingLess)),
            ButtonSegment(value: true, label: Text(l10n.openingMore)),
          ],
          selected: {_add},
          onSelectionChanged: (s) => setState(() => _add = s.single),
        ),
        _countField(
          const Key('opening-adjust-count'),
          _count,
          l10n.openingCount,
          () => setState(() {}),
        ),
        TextField(
          key: const Key('opening-adjust-reason'),
          controller: _reason,
          maxLength: 200,
          decoration: InputDecoration(labelText: l10n.reverseReason),
          onChanged: (_) => setState(() {}),
        ),
        Text(
          after < 0
              ? l10n.saleErrLiabilityNegative
              : l10n.openingOutstanding(after, peso(after * c.rateCentavos)),
          key: const Key('opening-adjust-after'),
          style: theme.textTheme.titleMedium,
        ),
      ],
    );
  }
}

/// Undoes one opening refund: the money and the empties come back. Refused
/// when the bottle stock moved since (the empties were used).
class OpeningUndoDrawer extends ConsumerStatefulWidget {
  const OpeningUndoDrawer({required this.eventId, super.key});
  final String eventId;

  @override
  ConsumerState<OpeningUndoDrawer> createState() => _OpeningUndoDrawerState();
}

class _OpeningUndoDrawerState extends ConsumerState<OpeningUndoDrawer>
    with _Submit {
  final _reason = TextEditingController();
  var _bottles = false;
  var _money = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ok = !saving && _bottles && _money && _reason.text.trim().isNotEmpty;
    return _ActionFrame(
      title: l10n.salesUndoRefund,
      saveLabel: l10n.salesUndoRefund,
      danger: true,
      error: error,
      onSave: ok
          ? () => submit(
              () => ref
                  .read(depositOpeningRepositoryProvider)
                  .undoRefund(
                    operationId: operationId,
                    refundEventId: widget.eventId,
                    reason: _reason.text,
                    bottlesReturned: _bottles,
                    moneyReturned: _money,
                  ),
            )
          : null,
      children: [
        TextField(
          key: const Key('opening-undo-reason'),
          controller: _reason,
          maxLength: 200,
          decoration: InputDecoration(labelText: l10n.reverseReason),
          onChanged: (_) => setState(() {}),
        ),
        CheckboxListTile(
          key: const Key('opening-undo-bottles'),
          value: _bottles,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.openingUndoBottles),
          onChanged: (v) => setState(() => _bottles = v ?? false),
        ),
        CheckboxListTile(
          key: const Key('opening-undo-money'),
          value: _money,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.reverseMoney),
          onChanged: (v) => setState(() => _money = v ?? false),
        ),
      ],
    );
  }
}
