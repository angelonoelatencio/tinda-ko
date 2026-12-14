import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/service_pricing.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../domain/sale_models.dart';
import '../domain/sale_quote.dart';
import 'cart_line_drawer.dart';
import 'checkout_drawer.dart';
import 'pos_scan.dart';
import 'product_search_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Magbenta: the cart (kept on the phone until paid), with scanning,
/// search and favorites to add items, and Bayaran.
class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  var _busy = false;

  @override
  void initState() {
    super.initState();
    // The cart may be from before a restart or a catalog change.
    unawaited(ref.read(cartProvider.notifier).refresh());
  }

  CartController get _cart => ref.read(cartProvider.notifier);

  /// The first problem that only stock setup can fix (no pool, never
  /// counted, switched off), from the lines or the whole cart.
  SaleException? _setupNeeded(CartState s) {
    for (final e in [...s.lineErrors.values, ?s.cartError]) {
      if (e.code == SaleError.stockSetupNeeded) return e;
    }
    return null;
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (e) {
      if (mounted) _snack(saleErrorText(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Adds a picked size: at once when simple, else after its choices.
  Future<void> _addVariant(String variantId) => _guard(() async {
    final state = await ref.read(cartProvider.future);
    final snapshot = await ref.read(salesRepositoryProvider).catalog.load([
      ...state.lines.map((l) => l.variantId),
      variantId,
    ]);
    final info = snapshot.sellables[variantId];
    if (info == null) throw const SaleException(SaleError.unavailable);
    var line = _cart.newLine(variantId, info);
    if (info.needsChoices) {
      if (!mounted) return;
      final chosen = await showCartLineDrawer(
        context,
        line: line,
        snapshot: snapshot,
        isNew: true,
      );
      if (chosen == null) return;
      line = chosen;
    }
    await _cart.add(line, checkStock: true);
    if (mounted) {
      _snack(AppLocalizations.of(context).posAdded(info.displayName));
    }
  });

  Future<void> _search() async {
    final id = await showProductSearchDrawer(context);
    if (id != null) await _addVariant(id);
  }

  Future<void> _scan() async {
    await openPosScanner(context, ref);
    await _cart.refresh();
  }

  Future<void> _edit(CartState state, CartLine line) async {
    final edited = await showCartLineDrawer(
      context,
      line: line,
      snapshot: state.snapshot,
    );
    if (edited != null) await _guard(() => _cart.replace(edited));
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.posClearCart,
      body: l10n.posClearConfirm,
      confirmLabel: l10n.posClearCart,
      cancelLabel: l10n.cancel,
    );
    if (ok) await _guard(_cart.clear);
  }

  Future<void> _checkout() async {
    await _cart.refresh();
    if (!mounted) return;
    final result = await showCheckoutDrawer(context);
    if (result == null) return;
    await _cart.reload();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => SaleDoneScreen(result: result)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider);
    final state = cart.value;
    final favorites = ref.watch(favoritesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.moduleSell),
        actions: [
          IconButton(
            key: const Key('pos-history'),
            tooltip: l10n.moduleSales,
            icon: const Icon(Icons.receipt_long),
            onPressed: () => context.push(AppRoutes.sales),
          ),
          if (state != null && !state.isEmpty)
            IconButton(
              key: const Key('pos-clear'),
              tooltip: l10n.posClearCart,
              icon: const Icon(Icons.remove_shopping_cart_outlined),
              onPressed: _busy ? null : _clear,
            ),
        ],
      ),
      bottomNavigationBar: state == null || state.isEmpty
          ? null
          : _CheckoutBar(state: state, onPay: _busy ? null : _checkout),
      body: SafeArea(
        child: CustomScrollView(
          key: const Key('pos-list'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverList.list(
                children: [
                  FilledButton.icon(
                    key: const Key('pos-scan'),
                    onPressed: _busy ? null : _scan,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(80),
                    ),
                    icon: const Icon(Icons.qr_code_scanner, size: 40),
                    label: Text(
                      l10n.posScan,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('pos-search'),
                    onPressed: _busy ? null : _search,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                    ),
                    icon: const Icon(Icons.search),
                    label: Text(l10n.posSearch),
                  ),
                  if (favorites.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final f in favorites.take(12))
                          ActionChip(
                            key: Key('pos-fav-${f.target.variantId}'),
                            avatar: const Icon(Icons.star, size: 20),
                            padding: const EdgeInsets.all(10),
                            label: Text(
                              '${f.target.displayName} '
                              '${peso(f.target.priceCentavos)}',
                              style: theme.textTheme.titleSmall,
                            ),
                            onPressed: _busy
                                ? null
                                : () => _addVariant(f.target.variantId),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
              ),
            ),
            if (state == null)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.posCartEmpty,
                      key: const Key('pos-empty'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
              )
            else ...[
              if (state.hasPriceChanges)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FilledButton.tonalIcon(
                      key: const Key('pos-accept-prices'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: () => _guard(_cart.acceptPrices),
                      icon: const Icon(Icons.price_change_outlined),
                      label: Text(l10n.posAcceptPrices),
                    ),
                  ),
                ),
              if (_setupNeeded(state) case final err?)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: FilledButton.tonalIcon(
                      key: const Key('pos-setup-stock'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      // The cart stays saved; it is re-priced on return and
                      // nothing is added or sold by itself.
                      onPressed: () async {
                        await context.push(
                          AppRoutes.inventorySetupFor(err.itemName ?? ''),
                        );
                        await _cart.refresh();
                      },
                      icon: const Icon(Icons.playlist_add_check),
                      label: Text(l10n.invSetupAction),
                    ),
                  ),
                ),
              if (state.cartError != null && state.lineErrors.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SaleErrorText(
                      saleErrorText(l10n, state.cartError!),
                      key: const Key('pos-cart-error'),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList.list(
                  children: [
                    for (final line in state.lines)
                      _CartLineCard(
                        key: Key('cart-line-${line.id}'),
                        line: line,
                        state: state,
                        onQuantity: (q) =>
                            _guard(() => _cart.setQuantity(line.id, q)),
                        onEdit: () => _edit(state, line),
                        onRemove: () => _guard(() => _cart.remove(line.id)),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.state, required this.onPay});
  final CartState state;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${l10n.posTotal} · ${l10n.posItemCount(state.itemCount)}',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      state.quote == null ? '—' : peso(state.totalCentavos),
                      key: const Key('pos-total'),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                key: const Key('pos-pay'),
                style: FilledButton.styleFrom(minimumSize: const Size(160, 72)),
                onPressed: state.canCheckout ? onPay : null,
                icon: const Icon(Icons.point_of_sale),
                label: Text(
                  l10n.posCheckout,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _LineAction { edit, remove }

class _CartLineCard extends StatelessWidget {
  const _CartLineCard({
    required this.line,
    required this.state,
    required this.onQuantity,
    required this.onEdit,
    required this.onRemove,
    super.key,
  });

  final CartLine line;
  final CartState state;
  final ValueChanged<int> onQuantity;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final info = state.snapshot.sellables[line.variantId];
    final QuotedLine? q = state.lineQuotes[line.id];
    final error = state.lineErrors[line.id];
    final name = info?.displayName ?? '—';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                PopupMenuButton<_LineAction>(
                  key: Key('cart-line-menu-${line.id}'),
                  tooltip: l10n.posMoreActions,
                  iconSize: 32,
                  onSelected: (a) => switch (a) {
                    _LineAction.edit => onEdit(),
                    _LineAction.remove => onRemove(),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      key: const Key('cart-line-edit'),
                      value: _LineAction.edit,
                      height: 56,
                      child: ListTile(
                        leading: const Icon(Icons.tune),
                        title: Text(l10n.posEditLine),
                      ),
                    ),
                    PopupMenuItem(
                      key: const Key('cart-line-remove'),
                      value: _LineAction.remove,
                      height: 56,
                      child: ListTile(
                        leading: const Icon(Icons.delete_outline),
                        title: Text(l10n.posRemoveLine),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (q != null) ...[
              for (final a in q.addons)
                Text(
                  '+ ${a.info.displayName} × ${a.units}  ${peso(a.amountCentavos)}',
                  style: theme.textTheme.bodyLarge,
                ),
              if (line.serviceQuantity != null)
                Text(
                  '${line.serviceQuantity} '
                  '${info?.mode == ServicePricingMode.perDuration ? l10n.posMinutes : ''}',
                  style: theme.textTheme.bodyLarge,
                ),
              if (q.emptiesAccepted > 0)
                Text(
                  l10n.posEmptiesLine(q.emptiesAccepted),
                  style: theme.textTheme.bodyLarge,
                ),
              if (q.depositCentavos > 0)
                Text(
                  l10n.posDepositLine(
                    q.containersCharged,
                    peso(q.depositRateCentavos),
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
            ],
            if (state.priceChanged(line))
              Text(
                l10n.posPriceChanged(
                  peso(line.seenAmountCentavos!),
                  peso(q!.totalCentavos),
                ),
                key: Key('cart-line-price-changed-${line.id}'),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            if (error != null) SaleErrorText(saleErrorText(l10n, error)),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                if (info != null && !info.quoted)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton.outlined(
                        key: Key('cart-line-minus-${line.id}'),
                        tooltip: l10n.posDecrease,
                        iconSize: 28,
                        constraints: const BoxConstraints(
                          minWidth: 56,
                          minHeight: 56,
                        ),
                        onPressed: line.quantity > 1
                            ? () => onQuantity(line.quantity - 1)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${line.quantity}',
                          key: Key('cart-line-qty-${line.id}'),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton.outlined(
                        key: Key('cart-line-plus-${line.id}'),
                        tooltip: l10n.posIncrease,
                        iconSize: 28,
                        constraints: const BoxConstraints(
                          minWidth: 56,
                          minHeight: 56,
                        ),
                        onPressed: line.quantity < SaleLimits.maxQuantity
                            ? () => onQuantity(line.quantity + 1)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    q == null ? '—' : peso(q.totalCentavos),
                    key: Key('cart-line-total-${line.id}'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
