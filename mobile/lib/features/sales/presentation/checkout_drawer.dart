import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../credit/presentation/credit_checkout_panel.dart';
import '../../credit/presentation/credit_providers.dart';
import '../data/sales_repository.dart';
import '../../credit/domain/credit_models.dart';
import '../domain/payment.dart';
import '../domain/sale_models.dart';
import '../domain/sale_records.dart';
import 'sale_detail_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// How the customer settles: paid now (cash/GCash) or "Utang" (Day 5).
enum _Mode { cash, gcash, credit }

/// Bayaran: one payment method (or Utang), then one atomic posting. Returns the
/// result; null when closed. A refused posting changes nothing.
Future<SaleResult?> showCheckoutDrawer(BuildContext context) =>
    showSideDrawer<SaleResult>(
      context,
      dismissible: false,
      builder: (_) => const CheckoutDrawer(),
    );

class CheckoutDrawer extends ConsumerStatefulWidget {
  const CheckoutDrawer({super.key});

  @override
  ConsumerState<CheckoutDrawer> createState() => _CheckoutDrawerState();
}

class _CheckoutDrawerState extends ConsumerState<CheckoutDrawer> {
  var _mode = _Mode.cash;
  final _credit = CreditDraft();
  final _cash = TextEditingController();
  final _reference = TextEditingController();
  var _gcashConfirmed = false;
  var _zeroConfirmed = false;
  var _posting = false;
  String? _error;

  @override
  void dispose() {
    _cash.dispose();
    _reference.dispose();
    _credit.dispose();
    super.dispose();
  }

  int? get _tendered => Centavos.tryParsePeso(_cash.text);

  PaymentMethod get _method =>
      _mode == _Mode.gcash ? PaymentMethod.gcash : PaymentMethod.cash;

  PaymentInput get _input => switch (_method) {
    PaymentMethod.cash => CashInput(_tendered ?? -1),
    PaymentMethod.gcash => GcashInput(
      confirmed: _gcashConfirmed,
      reference: _reference.text,
    ),
  };

  Future<void> _complete(CartState cart) async {
    final l10n = AppLocalizations.of(context);
    final total = cart.totalCentavos;
    CreditInput? credit;
    if (_mode == _Mode.credit) {
      final id = _credit.customerId;
      final customer = id == null
          ? null
          : await ref.read(customerRepositoryProvider).getCustomer(id);
      credit = _credit.input(
        customer,
        ref.read(customerRepositoryProvider).today(),
      );
      if (credit == null || credit.paidCentavos < 0) {
        return setState(
          () => _error = creditErrorText(
            l10n,
            credit == null ? CreditError.notFound : CreditError.invalidAmount,
          ),
        );
      }
    } else {
      try {
        // Checks the payment before posting (same rules as the ledger).
        SettledPayment.settle(total, _input, zeroConfirmed: _zeroConfirmed);
      } on SaleException catch (e) {
        return setState(() => _error = saleErrorText(l10n, e));
      }
    }
    setState(() {
      _posting = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(salesRepositoryProvider)
          .checkout(
            CheckoutCommand(
              operationId: cart.draft.operationId,
              draftId: cart.draft.id,
              lines: cart.lines,
              expectedTotalCentavos: total,
              payment: credit == null ? _input : const CashInput(0),
              zeroConfirmed: _zeroConfirmed,
              credit: credit,
            ),
          );
      if (mounted) Navigator.of(context).pop(result);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _posting = false;
        _error = saleErrorText(l10n, e);
      });
      if (e is SaleException && e.code == SaleError.quoteChanged) {
        await ref.read(cartProvider.notifier).refresh();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider).value;
    if (cart == null) return const Center(child: CircularProgressIndicator());
    final total = cart.totalCentavos;
    final tendered = _tendered;
    final big = theme.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
    );

    return PopScope(
      canPop: !_posting,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrawerHeaderBar(
            title: l10n.payTitle,
            closeLabel: l10n.close,
            onClose: _posting ? () {} : () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ListView(
              key: const Key('checkout-form'),
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.posTotal, style: theme.textTheme.titleMedium),
                Text(peso(total), key: const Key('checkout-total'), style: big),
                if ((cart.quote?.depositCentavos ?? 0) > 0)
                  Text(
                    l10n.payDepositIncluded(peso(cart.quote!.depositCentavos)),
                    style: theme.textTheme.titleMedium,
                  ),
                const SizedBox(height: 16),
                SegmentedButton<_Mode>(
                  key: const Key('checkout-method'),
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  segments: [
                    ButtonSegment(
                      value: _Mode.cash,
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l10n.payCash),
                    ),
                    ButtonSegment(
                      value: _Mode.gcash,
                      icon: const Icon(Icons.phone_android),
                      label: Text(l10n.payGcash),
                    ),
                    ButtonSegment(
                      value: _Mode.credit,
                      icon: const Icon(Icons.menu_book),
                      label: Text(l10n.creditPay),
                    ),
                  ],
                  selected: {_mode},
                  showSelectedIcon: false,
                  // Three choices do not fit side by side on a narrow phone
                  // with large text: stack them so every label stays whole.
                  direction:
                      MediaQuery.sizeOf(context).width /
                              MediaQuery.textScalerOf(context).scale(1) <
                          300
                      ? Axis.vertical
                      : Axis.horizontal,
                  onSelectionChanged: _posting
                      ? null
                      : (s) => setState(() {
                          _mode = s.single;
                          _error = null;
                        }),
                ),
                const SizedBox(height: 16),
                if (_mode == _Mode.credit)
                  CreditCheckoutPanel(
                    draft: _credit,
                    totalCentavos: total,
                    depositCentavos: cart.quote?.depositCentavos ?? 0,
                    enabled: !_posting,
                    onChanged: () => setState(() => _error = null),
                  )
                else if (_method == PaymentMethod.cash) ...[
                  TextField(
                    key: const Key('checkout-cash'),
                    controller: _cash,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: theme.textTheme.headlineSmall,
                    decoration: InputDecoration(
                      labelText: l10n.payCashReceived,
                      prefixText: '₱ ',
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (i, c) in SettledPayment.quickTenders(
                        total,
                      ).indexed)
                        ActionChip(
                          key: Key('tender-$c'),
                          padding: const EdgeInsets.all(12),
                          label: Text(
                            i == 0 ? '${l10n.payExact} ${peso(c)}' : peso(c),
                            style: theme.textTheme.titleMedium,
                          ),
                          onPressed: () => setState(() {
                            _cash.text = Centavos.toInputText(c);
                            _error = null;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (tendered != null && tendered >= total) ...[
                    Text(l10n.payChange, style: theme.textTheme.titleMedium),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        peso(tendered - total),
                        key: const Key('checkout-change'),
                        style: big,
                      ),
                    ),
                  ] else if (tendered != null)
                    Text(
                      l10n.payShort(peso(total - tendered)),
                      key: const Key('checkout-short'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                ] else ...[
                  Text(l10n.payGcashNote, style: theme.textTheme.bodyLarge),
                  CheckboxListTile(
                    key: const Key('checkout-gcash-confirm'),
                    value: _gcashConfirmed,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.payGcashConfirm(peso(total)),
                      style: theme.textTheme.titleMedium,
                    ),
                    onChanged: (v) => setState(() {
                      _gcashConfirmed = v ?? false;
                      _error = null;
                    }),
                  ),
                  TextField(
                    key: const Key('checkout-reference'),
                    controller: _reference,
                    maxLength: SettledPayment.maxReferenceLength,
                    decoration: InputDecoration(labelText: l10n.payReference),
                  ),
                ],
                if (total == 0 && _mode != _Mode.credit)
                  CheckboxListTile(
                    key: const Key('checkout-zero'),
                    value: _zeroConfirmed,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.payZeroConfirm),
                    onChanged: (v) =>
                        setState(() => _zeroConfirmed = v ?? false),
                  ),
                if (_error != null) SaleErrorText(_error!),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              key: const Key('checkout-complete'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(72),
              ),
              onPressed:
                  _posting ||
                      !cart.canCheckout ||
                      (_mode == _Mode.credit && _credit.customerId == null)
                  ? null
                  : () => _complete(cart),
              icon: _posting
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : const Icon(Icons.check_circle),
              label: Text(
                _mode == _Mode.credit ? l10n.creditPay : l10n.payComplete,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// After a posted sale: receipt number, change to give, next sale.
class SaleDoneScreen extends StatelessWidget {
  const SaleDoneScreen({required this.result, super.key});
  final SaleResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final change = result.changeCentavos;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.saleDoneTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('sale-done'),
          padding: const EdgeInsets.all(24),
          children: [
            Icon(
              Icons.check_circle,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.saleReceipt(receiptLabel(result.receiptNumber)),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              peso(result.totalCentavos),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (result.creditCentavos > 0) ...[
              const SizedBox(height: 16),
              Text(
                l10n.creditNewDebt(peso(result.creditCentavos)),
                key: const Key('sale-done-credit'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            if (change != null && change > 0) ...[
              const SizedBox(height: 16),
              Text(
                l10n.saleGiveChange(peso(change)),
                key: const Key('sale-done-change'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l10n.saleNotOfficial,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              key: const Key('sale-view-receipt'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
              ),
              onPressed: () => showSideDrawer<void>(
                context,
                builder: (_) => SaleDetailDrawer(saleId: result.saleId),
              ),
              icon: const Icon(Icons.receipt_long),
              label: Text(l10n.salesViewDetails),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('sale-new'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(72),
              ),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(l10n.saleNew),
            ),
          ],
        ),
      ),
    );
  }
}
