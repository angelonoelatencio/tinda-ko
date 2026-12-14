import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../../sales/domain/sale_records.dart';
import '../../sales/presentation/sales_format.dart';
import '../domain/credit_models.dart';
import '../domain/customer_records.dart';
import 'credit_providers.dart';
import 'tender_fields.dart';

/// Shared frame of the debt drawers: header, scrolling form, error and one
/// large action button (`debt-save`).
class _Frame extends StatelessWidget {
  const _Frame({
    required this.title,
    required this.children,
    required this.saveLabel,
    required this.onSave,
    required this.busy,
    this.error,
    this.danger = false,
  });

  final String title;
  final List<Widget> children;
  final String saveLabel;
  final VoidCallback? onSave;
  final bool busy;
  final String? error;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrawerHeaderBar(
            title: title,
            closeLabel: l10n.close,
            onClose: busy ? () {} : () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ListView(
              key: const Key('debt-form'),
              padding: const EdgeInsets.all(16),
              children: [
                ...children,
                if (error != null) SaleErrorText(error!),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('debt-save'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    backgroundColor: danger ? scheme.error : null,
                    foregroundColor: danger ? scheme.onError : null,
                  ),
                  onPressed: busy ? null : onSave,
                  child: Text(saveLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

mixin _Posting<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  final operationId = newOperationId();
  var busy = false;
  String? error;

  /// Runs [action]; on success calls [done] (default: close the drawer).
  Future<void> post<R>(
    Future<R> Function() action, {
    void Function(R)? done,
    Future<void> Function(Object)? onError,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = await action();
      if (!mounted) return;
      if (done != null) {
        setState(() => busy = false);
        done(r);
      } else {
        Navigator.of(context).pop(true);
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = saleErrorText(l10n, e);
      });
      await onError?.call(e);
    }
  }
}

/// The oldest-first breakdown of a reduction.
class _Breakdown extends StatelessWidget {
  const _Breakdown(this.preview);
  final ReductionPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      key: const Key('debt-preview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(l10n.repayPreview, style: theme.textTheme.titleMedium),
        for (final a in preview.allocations)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(obligationLabel(l10n, a.obligation)),
            subtitle: Text(
              l10n.oblRemaining(
                peso(a.obligation.outstandingCentavos - a.amountCentavos),
                peso(a.obligation.amountCentavos),
              ),
            ),
            trailing: Text(
              peso(a.amountCentavos),
              style: theme.textTheme.titleMedium,
            ),
          ),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.repayAfter(peso(preview.balanceAfterCentavos)),
            key: const Key('debt-after'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

String obligationLabel(AppLocalizations l10n, ObligationView o) {
  final base = switch (o.kind) {
    ObligationKind.sale => l10n.oblSale(receiptLabel(o.receiptNumber ?? 0)),
    ObligationKind.opening => l10n.evtOpening,
    ObligationKind.correction => l10n.oblCorrection,
  };
  return '$base · ${o.originalDate ?? o.businessDate}';
}

/// Loads a FIFO preview for an amount typed in [amount]; keeps the last
/// result so the confirm button sends exactly what was shown.
mixin _Previewing<T extends ConsumerStatefulWidget> on _Posting<T> {
  final amount = TextEditingController();
  ReductionPreview? preview;
  String get customerId;

  int? get amountCentavos {
    final v = Centavos.tryParsePeso(amount.text.trim());
    return v == null || v <= 0 ? null : v;
  }

  Future<void> refreshPreview() async {
    final l10n = AppLocalizations.of(context);
    final a = amountCentavos;
    setState(() {
      error = null;
      preview = null;
    });
    if (a == null) return;
    try {
      final p = await ref
          .read(customerRepositoryProvider)
          .previewReduction(customerId, a);
      if (mounted && amountCentavos == a) setState(() => preview = p);
    } on Object catch (e) {
      if (mounted) setState(() => error = saleErrorText(l10n, e));
    }
  }

  /// A stale preview: show the new breakdown, ask to confirm again.
  Future<void> onPostError(Object e) async {
    if (e is CreditException && e.code == CreditError.previewChanged) {
      final keep = error;
      await refreshPreview();
      if (mounted) setState(() => error = keep);
    }
  }
}

/// "Magbayad ng Utang": amount, cash or GCash, the oldest-first breakdown
/// and the balance after. Change is given on cash above the amount.
class RepaymentDrawer extends ConsumerStatefulWidget {
  const RepaymentDrawer({required this.customerId, super.key});
  final String customerId;

  @override
  ConsumerState<RepaymentDrawer> createState() => _RepaymentDrawerState();
}

class _RepaymentDrawerState extends ConsumerState<RepaymentDrawer>
    with _Posting, _Previewing {
  final _tender = Tender();
  RepaymentResult? _done;

  @override
  String get customerId => widget.customerId;

  @override
  void dispose() {
    amount.dispose();
    _tender.dispose();
    super.dispose();
  }

  void _save() {
    final p = preview;
    if (p == null) return;
    post(
      () => ref
          .read(customerRepositoryProvider)
          .repay(
            RepaymentCommand(
              operationId: operationId,
              customerId: customerId,
              amountCentavos: p.amountCentavos,
              payment: _tender.input(p.amountCentavos),
              expected: p.plain,
            ),
          ),
      done: (RepaymentResult r) => setState(() => _done = r),
      onError: onPostError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final customer = ref.watch(customerDetailProvider(customerId)).value;
    final done = _done;
    if (done != null) return _RepaymentDone(result: done);
    final p = preview;
    return _Frame(
      title: l10n.repayTitle,
      busy: busy,
      error: error,
      saveLabel: l10n.repayConfirm,
      onSave: p == null ? null : _save,
      children: [
        if (customer != null) ...[
          Text(customer.name, style: theme.textTheme.titleLarge),
          Text(
            '${l10n.custBalance}: ${peso(customer.balanceCentavos)}',
            key: const Key('repay-balance'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
        ],
        PesoField(
          key: const Key('repay-amount'),
          controller: amount,
          label: l10n.repayAmount,
          onChanged: refreshPreview,
        ),
        if (customer != null && customer.balanceCentavos > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              key: const Key('repay-full'),
              padding: const EdgeInsets.all(10),
              label: Text(
                '${l10n.repayFull} ${peso(customer.balanceCentavos)}',
              ),
              onPressed: () {
                amount.text = Centavos.toInputText(customer.balanceCentavos);
                refreshPreview();
              },
            ),
          ),
        const SizedBox(height: 12),
        if (p != null) ...[
          TenderFields(
            tender: _tender,
            amountCentavos: p.amountCentavos,
            keyPrefix: 'repay',
            enabled: !busy,
            onChanged: () => setState(() => error = null),
          ),
          _Breakdown(p),
        ],
      ],
    );
  }
}

class _RepaymentDone extends StatelessWidget {
  const _RepaymentDone({required this.result});
  final RepaymentResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final change = result.changeCentavos ?? 0;
    return ListView(
      key: const Key('repay-done'),
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.check_circle, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.repayDone(
              peso(result.amountCentavos),
              paymentLabel(l10n, result.method),
              peso(result.balanceAfterCentavos),
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ),
        if (change > 0) ...[
          const SizedBox(height: 12),
          Text(
            l10n.saleGiveChange(peso(change)),
            key: const Key('repay-done-change'),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          l10n.repayNotReceipt,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('repay-done-close'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.repayDoneButton),
        ),
      ],
    );
  }
}

/// "Panimulang Utang" (owner): debt from the old notebook, entered once.
class OpeningDebtDrawer extends ConsumerStatefulWidget {
  const OpeningDebtDrawer({required this.customer, super.key});
  final CustomerDetail customer;

  @override
  ConsumerState<OpeningDebtDrawer> createState() => _OpeningDebtDrawerState();
}

class _OpeningDebtDrawerState extends ConsumerState<OpeningDebtDrawer>
    with _Posting {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _date;
  var _confirmed = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.parse(ref.read(customerRepositoryProvider).today());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date == null ? today : DateTime.parse(_date!),
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(
        () => _date =
            '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = widget.customer;
    final a = Centavos.tryParsePeso(_amount.text.trim());
    final overLimit =
        a != null &&
        c.creditLimitCentavos != null &&
        c.balanceCentavos + a > c.creditLimitCentavos!;
    return _Frame(
      title: l10n.debtOpeningTitle,
      busy: busy,
      error: error,
      saveLabel: l10n.debtOpeningSave,
      onSave: a == null || a <= 0 || !_confirmed
          ? null
          : () => post(
              () => ref
                  .read(customerRepositoryProvider)
                  .postOpening(
                    OpeningDebtCommand(
                      operationId: operationId,
                      customerId: c.id,
                      amountCentavos: a,
                      confirmed: _confirmed,
                      originalDate: _date,
                      note: _note.text,
                    ),
                  ),
            ),
      children: [
        Text(c.name, style: theme.textTheme.titleLarge),
        Text(l10n.openingHelp, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
        PesoField(
          key: const Key('debt-opening-amount'),
          controller: _amount,
          label: l10n.openingAmount,
          onChanged: () => setState(() => error = null),
        ),
        const SizedBox(height: 12),
        Text(l10n.openingDate, style: theme.textTheme.titleMedium),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _date ?? l10n.openingNoDate,
              key: const Key('debt-opening-date'),
            ),
            OutlinedButton.icon(
              key: const Key('debt-opening-pick-date'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text(l10n.openingPickDate),
            ),
          ],
        ),
        TextField(
          key: const Key('debt-opening-note'),
          controller: _note,
          maxLength: CustomerLimits.maxReason,
          decoration: InputDecoration(labelText: l10n.openingNote),
        ),
        if (overLimit)
          Text(
            l10n.openingOverLimit,
            key: const Key('debt-opening-over-limit'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        CheckboxListTile(
          key: const Key('debt-opening-confirm'),
          value: _confirmed,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.debtOpeningConfirm),
          onChanged: (v) => setState(() => _confirmed = v ?? false),
        ),
      ],
    );
  }
}

/// "Itama ang Utang" (owner): add or reduce with a required reason. A
/// reduction moves no cash and is allocated oldest first.
class CorrectionDrawer extends ConsumerStatefulWidget {
  const CorrectionDrawer({required this.customerId, super.key});
  final String customerId;

  @override
  ConsumerState<CorrectionDrawer> createState() => _CorrectionDrawerState();
}

class _CorrectionDrawerState extends ConsumerState<CorrectionDrawer>
    with _Posting, _Previewing {
  final _reason = TextEditingController();
  var _increase = false;

  @override
  String get customerId => widget.customerId;

  @override
  void dispose() {
    amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Future<void> refreshPreview() async {
    if (_increase) return setState(() => error = null);
    return super.refreshPreview();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final a = amountCentavos;
    final ready =
        a != null &&
        _reason.text.trim().isNotEmpty &&
        (_increase || preview != null);
    return _Frame(
      title: l10n.correctTitle,
      busy: busy,
      error: error,
      saveLabel: l10n.correctSave,
      onSave: !ready
          ? null
          : () => post(
              () => ref
                  .read(customerRepositoryProvider)
                  .correct(
                    CorrectionCommand(
                      operationId: operationId,
                      customerId: customerId,
                      amountCentavos: a,
                      increase: _increase,
                      reason: _reason.text,
                      expected: _increase ? const [] : preview!.plain,
                    ),
                  ),
              onError: onPostError,
            ),
      children: [
        Text(l10n.correctWarning, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          key: const Key('correct-direction'),
          style: SegmentedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
          ),
          segments: [
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.add),
              label: Text(l10n.correctUp),
            ),
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.remove),
              label: Text(l10n.correctDown),
            ),
          ],
          selected: {_increase},
          onSelectionChanged: busy
              ? null
              : (s) {
                  setState(() {
                    _increase = s.single;
                    preview = null;
                  });
                  refreshPreview();
                },
        ),
        const SizedBox(height: 12),
        PesoField(
          key: const Key('correct-amount'),
          controller: amount,
          label: l10n.correctAmount,
          onChanged: refreshPreview,
        ),
        TextField(
          key: const Key('correct-reason'),
          controller: _reason,
          maxLength: CustomerLimits.maxReason,
          decoration: InputDecoration(labelText: l10n.correctReason),
          onChanged: (_) => setState(() {}),
        ),
        if (!_increase && preview != null) _Breakdown(preview!),
      ],
    );
  }
}

/// Undo a repayment (the money goes back by its own method) or a
/// downward correction; the debt comes back up. Reason required.
class UndoDebtDrawer extends ConsumerStatefulWidget {
  const UndoDebtDrawer({required this.line, super.key});
  final StatementLine line;

  @override
  ConsumerState<UndoDebtDrawer> createState() => _UndoDebtDrawerState();
}

class _UndoDebtDrawerState extends ConsumerState<UndoDebtDrawer> with _Posting {
  final _reason = TextEditingController();
  var _money = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final line = widget.line;
    final amount = -line.amountCentavos;
    final repayment = line.kind == DebtEventKind.repayment;
    final ready = _reason.text.trim().isNotEmpty && (!repayment || _money);
    return _Frame(
      title: repayment ? l10n.evtUndoRepayment : l10n.evtUndoCorrection,
      busy: busy,
      error: error,
      danger: true,
      saveLabel: l10n.undoConfirm,
      onSave: !ready
          ? null
          : () => post(
              () => ref
                  .read(customerRepositoryProvider)
                  .undo(
                    DebtUndoCommand(
                      operationId: operationId,
                      eventId: line.eventId,
                      reason: _reason.text,
                      moneyReturned: _money,
                    ),
                  ),
            ),
      children: [
        Text(
          l10n.undoDebtBack(peso(amount)),
          key: const Key('undo-debt-back'),
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('undo-reason'),
          controller: _reason,
          maxLength: CustomerLimits.maxReason,
          decoration: InputDecoration(labelText: l10n.correctReason),
          onChanged: (_) => setState(() {}),
        ),
        if (repayment)
          CheckboxListTile(
            key: const Key('undo-money-back'),
            value: _money,
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.undoMoneyBack(peso(amount), methodLabel(l10n, line.method)),
              style: theme.textTheme.titleMedium,
            ),
            onChanged: (v) => setState(() => _money = v ?? false),
          ),
      ],
    );
  }
}
