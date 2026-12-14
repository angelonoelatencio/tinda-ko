import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Suriin ang mga Benta (Day 4.1): read-only totals of one business day
/// (Manila) for counting the drawer, plus the ledger checks. Changes
/// nothing; corrections are made from the history.
class SalesReviewScreen extends ConsumerStatefulWidget {
  const SalesReviewScreen({this.initialDate, super.key});

  final String? initialDate;

  @override
  ConsumerState<SalesReviewScreen> createState() => _SalesReviewScreenState();
}

class _SalesReviewScreenState extends ConsumerState<SalesReviewScreen> {
  String? _date;

  Future<void> _pickDate(String today) async {
    final t = DateTime.parse(today);
    final current = DateTime.parse(_date ?? today);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: t,
    );
    if (picked == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    setState(
      () => _date = '${picked.year}-${two(picked.month)}-${two(picked.day)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(salesTodayProvider);
    final date = _date ?? widget.initialDate ?? today;
    final owner =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;
    final t = ref.watch(dailyTotalsProvider(date)).value;
    final issues = ref.watch(salesIssuesProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewTitle)),
      body: SafeArea(
        child: ListView(
          key: const Key('review-list'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            OutlinedButton.icon(
              key: const Key('review-date'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => _pickDate(today),
              icon: const Icon(Icons.calendar_today),
              label: Text(date == today ? l10n.salesToday : date),
            ),
            const SizedBox(height: 12),
            if (t == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              _Section(
                title: l10n.reviewSales,
                lines: [
                  (l10n.salesCount(t.saleCount), null, null),
                  (l10n.salesGross, t.grossRevenueCentavos, null),
                  if (t.reversalCount > 0)
                    (
                      l10n.reviewReversals(t.reversalCount),
                      -t.reversedRevenueCentavos,
                      null,
                    ),
                  if (t.returnCount > 0)
                    (
                      l10n.reviewReturns(t.returnCount),
                      -t.returnedRevenueCentavos,
                      const Key('review-returns'),
                    ),
                  (
                    l10n.salesNet,
                    t.netRevenueCentavos,
                    const Key('review-net'),
                  ),
                ],
              ),
              _Section(
                title: l10n.reviewMoney,
                lines: [
                  (l10n.salesCashNet, t.cashNetCentavos, null),
                  if (t.collectionsCashCentavos != 0)
                    (
                      l10n.reviewCollectionsCash,
                      t.collectionsCashCentavos,
                      const Key('review-collections-cash'),
                    ),
                  if (t.repaymentRefundCashCentavos != 0)
                    (
                      l10n.reviewRepayRefundCash,
                      -t.repaymentRefundCashCentavos,
                      null,
                    ),
                  if (t.openingRefundCashCentavos != 0)
                    (
                      l10n.reviewOpeningRefunds,
                      -t.openingRefundCashCentavos,
                      null,
                    ),
                  (
                    l10n.reviewCashMovement,
                    t.cashMovementCentavos,
                    const Key('review-cash-movement'),
                  ),
                  if (t.collectionsGcashCentavos != 0)
                    (
                      l10n.reviewCollectionsGcash,
                      t.collectionsGcashCentavos,
                      const Key('review-collections-gcash'),
                    ),
                  if (t.repaymentRefundGcashCentavos != 0)
                    (
                      l10n.reviewRepayRefundGcash,
                      -t.repaymentRefundGcashCentavos,
                      null,
                    ),
                  (
                    l10n.salesGcashNet,
                    t.gcashMovementCentavos,
                    const Key('review-gcash'),
                  ),
                ],
              ),
              // Credit is revenue on the sale date but not cash; the
              // receivable is what customers still owe at day end.
              _Section(
                title: l10n.reviewPalista,
                lines: [
                  if (t.creditSaleCount > 0)
                    (
                      l10n.reviewCreditSales,
                      t.creditSalesRevenueCentavos,
                      null,
                    ),
                  if (t.creditIssuedCentavos != 0)
                    (
                      l10n.reviewNewDebt,
                      t.creditIssuedCentavos,
                      const Key('review-new-debt'),
                    ),
                  if (t.collectionsCashCentavos + t.collectionsGcashCentavos !=
                      0)
                    (
                      l10n.custTotalRepaid,
                      -(t.collectionsCashCentavos + t.collectionsGcashCentavos),
                      null,
                    ),
                  if (t.creditCancelledCentavos != 0)
                    (
                      l10n.reviewCreditCancelled,
                      -t.creditCancelledCentavos,
                      null,
                    ),
                  if (t.openingDebtCentavos != 0)
                    (l10n.reviewOpeningDebt, t.openingDebtCentavos, null),
                  if (t.debtCorrectionCentavos != 0)
                    (l10n.reviewCorrections, t.debtCorrectionCentavos, null),
                  (
                    l10n.reviewReceivables,
                    t.receivablesOutstandingCentavos,
                    const Key('review-receivables'),
                  ),
                ],
              ),
              _Section(
                title: l10n.reviewDeposits,
                lines: [
                  if (t.depositsCollectedCentavos != 0)
                    (l10n.reviewDepositsIn, t.depositsCollectedCentavos, null),
                  if (t.depositsRefundedCentavos != 0)
                    (
                      l10n.salesRefundDeposit,
                      -t.depositsRefundedCentavos,
                      null,
                    ),
                  if (t.depositsReversedCentavos != 0)
                    (l10n.salesReversals, -t.depositsReversedCentavos, null),
                  if (t.depositsReturnedCentavos != 0)
                    (l10n.salesReturns, -t.depositsReturnedCentavos, null),
                  if (t.openingRefundCount > 0)
                    (
                      l10n.reviewOpeningRefundCount(t.openingRefundCount),
                      -(t.openingRefundCashCentavos +
                          t.openingRefundGcashCentavos),
                      null,
                    ),
                  if (t.openingAdjustmentCentavos != 0)
                    (l10n.openingAdjust, t.openingAdjustmentCentavos, null),
                  (
                    l10n.reviewSaleDepositsOwed,
                    t.saleDepositsOutstandingCentavos,
                    const Key('review-owed-sales'),
                  ),
                  (
                    l10n.reviewOpeningOwed,
                    t.openingDepositsOutstandingCentavos,
                    const Key('review-owed-opening'),
                  ),
                ],
              ),
              if (owner && t.returnCount > 0)
                _Section(
                  title: l10n.reviewReturnCost,
                  lines: [
                    (
                      l10n.returnRestock,
                      t.returnRecoveredCostCentavos,
                      const Key('review-cost-recovered'),
                    ),
                    (
                      l10n.returnNotRecoverable,
                      t.returnUnrecoveredCostCentavos,
                      const Key('review-cost-lost'),
                    ),
                    if (t.returnCostIncomplete)
                      (l10n.reviewCostIncomplete, null, null),
                  ],
                ),
            ],
            Card(
              key: const Key('review-checks'),
              child: ListTile(
                minTileHeight: 72,
                leading: Icon(
                  issues == null || issues.isEmpty
                      ? Icons.verified_outlined
                      : Icons.error_outline,
                  size: 32,
                  color: issues != null && issues.isNotEmpty
                      ? theme.colorScheme.error
                      : null,
                ),
                title: Text(
                  issues == null
                      ? l10n.reviewChecking
                      : issues.isEmpty
                      ? l10n.reviewNoIssues
                      : l10n.reviewIssues(issues.length),
                  key: const Key('review-checks-text'),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.lines});

  final String title;
  final List<(String, int?, Key?)> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            for (final (label, value, key) in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(label, style: theme.textTheme.titleMedium),
                    if (value != null)
                      Text(
                        peso(value),
                        key: key,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
