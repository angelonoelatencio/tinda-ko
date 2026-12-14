import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../sales/presentation/sales_format.dart';
import '../domain/credit_models.dart';
import '../domain/customer_records.dart';
import 'credit_providers.dart';
import 'customer_form_drawer.dart';
import 'tender_fields.dart';

/// What the attendant chose for "Utang" at checkout (widget state only).
class CreditDraft {
  String? customerId;
  final search = TextEditingController();
  final paid = TextEditingController();
  final tender = Tender();

  void dispose() {
    search.dispose();
    paid.dispose();
    tender.dispose();
  }

  /// Paid now; blank = 0. Negative when the text is not an amount.
  int get paidCentavos {
    final t = paid.text.trim();
    return t.isEmpty ? 0 : (Centavos.tryParsePeso(t) ?? -1);
  }

  CreditInput? input(CustomerDetail? customer, String today) {
    final id = customerId;
    if (id == null || customer == null) return null;
    final p = paidCentavos;
    return CreditInput(
      customerId: id,
      paidCentavos: p,
      payment: p > 0 ? tender.input(p) : null,
      dueDate: customer.termDays == null
          ? null
          : CreditMath.addDays(today, customer.termDays!),
    );
  }
}

/// The "Utang" part of the checkout: pick or quickly add a customer, see
/// the current debt and the debt after, and an optional payment now. A
/// bottle deposit must be paid now (it is never credit).
class CreditCheckoutPanel extends ConsumerWidget {
  const CreditCheckoutPanel({
    required this.draft,
    required this.totalCentavos,
    required this.depositCentavos,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final CreditDraft draft;
  final int totalCentavos;
  final int depositCentavos;
  final VoidCallback onChanged;
  final bool enabled;

  Future<void> _quickAdd(BuildContext context) async {
    final id = await showSideDrawer<String>(
      context,
      dismissible: false,
      builder: (_) => CustomerFormDrawer(initialName: draft.search.text.trim()),
    );
    if (id != null) {
      draft.customerId = id;
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final id = draft.customerId;
    if (id == null) {
      final query = draft.search.text.trim();
      final matches =
          ref.watch(customersProvider((CustomerFilter.all, query))).value ??
          const <CustomerSummary>[];
      return Column(
        key: const Key('credit-picker'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('credit-search'),
            controller: draft.search,
            enabled: enabled,
            style: theme.textTheme.titleMedium,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: l10n.creditPickCustomer,
            ),
            onChanged: (_) => onChanged(),
          ),
          for (final c in matches.take(8))
            ListTile(
              key: Key('credit-pick-${c.id}'),
              minTileHeight: 56,
              contentPadding: EdgeInsets.zero,
              title: Text(
                c.alias == null ? c.name : '${c.name} (${c.alias})',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                c.balanceCentavos > 0
                    ? l10n.custOwes(peso(c.balanceCentavos))
                    : l10n.custPaidUp,
              ),
              onTap: enabled
                  ? () {
                      draft.customerId = c.id;
                      onChanged();
                    }
                  : null,
            ),
          if (matches.isEmpty && query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.creditNoCustomers),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('credit-quick-add'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: enabled ? () => _quickAdd(context) : null,
            icon: const Icon(Icons.person_add),
            label: Text(
              query.isEmpty ? l10n.custAdd : l10n.creditQuickAdd(query),
            ),
          ),
        ],
      );
    }

    final c = ref.watch(customerDetailProvider(id)).value;
    if (c == null) return const Center(child: CircularProgressIndicator());
    final paid = draft.paidCentavos;
    final newDebt = paid < 0 ? null : totalCentavos - paid;
    final limit = c.creditLimitCentavos;
    final allowed =
        newDebt == null ||
        CreditMath.withinLimit(c.balanceCentavos, newDebt, limit);
    return Column(
      key: const Key('credit-selected'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            minTileHeight: 72,
            title: Text(
              c.name,
              key: const Key('credit-customer-name'),
              style: theme.textTheme.titleLarge,
            ),
            subtitle: Text(
              [
                l10n.creditCurrentDebt(peso(c.balanceCentavos)),
                if (limit == 0)
                  l10n.creditBlocked
                else if (limit != null)
                  l10n.creditLimitLeft(
                    peso((limit - c.balanceCentavos).clamp(0, limit)),
                  ),
              ].join('\n'),
              style: theme.textTheme.titleMedium,
            ),
            trailing: IconButton(
              key: const Key('credit-change-customer'),
              tooltip: l10n.creditChangeCustomer,
              iconSize: 32,
              onPressed: enabled
                  ? () {
                      draft.customerId = null;
                      onChanged();
                    }
                  : null,
              icon: const Icon(Icons.swap_horiz),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (depositCentavos > 0)
          Text(
            l10n.creditDepositNote(peso(depositCentavos)),
            key: const Key('credit-deposit-note'),
            style: theme.textTheme.titleMedium,
          ),
        PesoField(
          key: const Key('credit-paid'),
          controller: draft.paid,
          label: l10n.creditPaidNow,
          onChanged: onChanged,
        ),
        if (paid > 0) ...[
          const SizedBox(height: 12),
          TenderFields(
            tender: draft.tender,
            amountCentavos: paid,
            keyPrefix: 'credit',
            enabled: enabled,
            onChanged: onChanged,
          ),
        ],
        if (newDebt != null) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.creditNewDebt(peso(newDebt)),
              key: const Key('credit-new-debt'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            l10n.creditResulting(peso(c.balanceCentavos + newDebt)),
            key: const Key('credit-resulting'),
            style: theme.textTheme.titleMedium,
          ),
          if (c.termDays != null)
            Text(
              '${l10n.creditDue}: ${CreditMath.addDays(ref.read(customerRepositoryProvider).today(), c.termDays!)}',
              style: theme.textTheme.titleMedium,
            ),
          if (!allowed)
            Text(
              l10n.credErrLimitExceeded,
              key: const Key('credit-over-limit'),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ],
    );
  }
}
