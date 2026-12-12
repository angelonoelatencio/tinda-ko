import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../data/sales_repository.dart';
import '../domain/payment.dart';
import '../domain/sale_models.dart';
import '../domain/sale_records.dart';
import 'sale_detail_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Bayaran: one payment method, then one atomic posting. Returns the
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
  var _method = PaymentMethod.cash;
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
    super.dispose();
  }

  int? get _tendered => Centavos.tryParsePeso(_cash.text);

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
    try {
      // Checks the payment before posting (same rules as the ledger).
      SettledPayment.settle(total, _input, zeroConfirmed: _zeroConfirmed);
    } on SaleException catch (e) {
      return setState(() => _error = saleErrorText(l10n, e));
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
              payment: _input,
              zeroConfirmed: _zeroConfirmed,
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
                SegmentedButton<PaymentMethod>(
                  key: const Key('checkout-method'),
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  segments: [
                    ButtonSegment(
                      value: PaymentMethod.cash,
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l10n.payCash),
                    ),
                    ButtonSegment(
                      value: PaymentMethod.gcash,
                      icon: const Icon(Icons.phone_android),
                      label: Text(l10n.payGcash),
                    ),
                  ],
                  selected: {_method},
                  onSelectionChanged: _posting
                      ? null
                      : (s) => setState(() {
                          _method = s.single;
                          _error = null;
                        }),
                ),
                const SizedBox(height: 16),
                if (_method == PaymentMethod.cash) ...[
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
                if (total == 0)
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
              onPressed: _posting || !cart.canCheckout
                  ? null
                  : () => _complete(cart),
              icon: _posting
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : const Icon(Icons.check_circle),
              label: Text(
                l10n.payComplete,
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
