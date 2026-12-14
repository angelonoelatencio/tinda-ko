import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../../inventory/presentation/stock_setup_screen.dart';
import '../../products/data/product_repository.dart';
import '../../products/presentation/product_form_drawer.dart';
import '../../products/presentation/product_providers.dart';
import '../../scanner/domain/scan_feedback.dart';
import '../../scanner/presentation/barcode_scan_screen.dart';
import '../../scanner/presentation/link_barcode_drawer.dart';
import '../../scanner/presentation/scan_lookup.dart';
import '../domain/sale_models.dart';
import 'cart_line_drawer.dart';
import 'product_search_drawer.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

enum PosScanKind {
  /// Simple item: will be (or was) added with one scan.
  ready,

  /// Added to the cart.
  added,

  /// Needs the attendant's choices (service amount, add-ons, empties).
  needsChoices,

  /// Not registered: register or link it, then add explicitly.
  unknown,

  /// The code belongs to a deleted item: never sold.
  deleted,

  /// Known item that cannot be added now (stock, setup, limits).
  blocked,
}

class PosScanResult {
  const PosScanResult(
    this.kind,
    this.lookup, {
    this.info,
    this.line,
    this.error,
  });

  final PosScanKind kind;
  final ScanLookupResult lookup;
  final SellableInfo? info;
  final CartLine? line;
  final SaleException? error;

  String get name => info?.displayName ?? '';

  /// One beep only once an item is in the cart; two for problems; none
  /// while waiting for choices.
  ScanTone? get tone => switch (kind) {
    PosScanKind.added => ScanTone.found,
    PosScanKind.needsChoices || PosScanKind.ready => null,
    _ => ScanTone.unknown,
  };
}

/// Opens the continuous POS scanner: each simple item is added on scan and
/// scanning goes on at once; the same code is ignored while it stays in
/// view. Returns when the attendant taps Done.
Future<void> openPosScanner(BuildContext context, WidgetRef ref) {
  final products = ref.read(productRepositoryProvider);
  final cart = ref.read(cartProvider.notifier);
  final sales = ref.read(salesRepositoryProvider);

  Future<PosScanResult> resolve(String code) async {
    final lookup = await resolveScan(products, code);
    if (lookup.match is DeletedBarcodeMatch) {
      return PosScanResult(PosScanKind.deleted, lookup);
    }
    final variantId = lookup.variant?.id;
    if (variantId == null) return PosScanResult(PosScanKind.unknown, lookup);
    final info = (await sales.catalog.load([variantId])).sellables[variantId];
    if (info == null) {
      return PosScanResult(
        PosScanKind.blocked,
        lookup,
        error: const SaleException(SaleError.unavailable),
      );
    }
    return PosScanResult(
      info.needsChoices ? PosScanKind.needsChoices : PosScanKind.ready,
      lookup,
      info: info,
    );
  }

  Future<PosScanResult> addOne(PosScanResult r) async {
    try {
      final line = await cart.add(
        cart.newLine(r.info!.variantId, r.info),
        checkStock: true,
      );
      return PosScanResult(
        PosScanKind.added,
        r.lookup,
        info: r.info,
        line: line,
      );
    } on SaleException catch (e) {
      return PosScanResult(
        PosScanKind.blocked,
        r.lookup,
        info: r.info,
        error: e,
      );
    }
  }

  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => BarcodeScanScreen<PosScanResult>(
        resolver: ScanResolver<PosScanResult>(
          title: AppLocalizations.of(context).posScan,
          resolve: resolve,
          // Adds only a current (not stale) lookup, before the beep.
          accept: (code, r) async =>
              r.kind == PosScanKind.ready ? addOne(r) : r,
          toneOf: (r) => r.tone,
          autoContinue: (r) => r.kind == PosScanKind.added,
          idle: (context) => const _CartSummary(),
          panel: (context, code, result, controls) => _PosScanPanel(
            key: ValueKey('$code-${result.kind}-${result.line?.quantity}'),
            code: code,
            result: result,
            controls: controls,
            reload: () => resolve(code),
            addOne: addOne,
          ),
        ),
      ),
    ),
  );
}

/// Running cart total under the camera.
class _CartSummary extends ConsumerWidget {
  const _CartSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider).value;
    if (cart == null || cart.isEmpty) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Text(
        '${l10n.posItemCount(cart.itemCount)} · '
        '${l10n.posTotal}: ${peso(cart.totalCentavos)}',
        key: const Key('pos-scan-summary'),
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PosScanPanel extends ConsumerStatefulWidget {
  const _PosScanPanel({
    required this.code,
    required this.result,
    required this.controls,
    required this.reload,
    required this.addOne,
    super.key,
  });

  final String code;
  final PosScanResult result;
  final ScanControls<PosScanResult> controls;
  final Future<PosScanResult> Function() reload;
  final Future<PosScanResult> Function(PosScanResult) addOne;

  @override
  ConsumerState<_PosScanPanel> createState() => _PosScanPanelState();
}

class _PosScanPanelState extends ConsumerState<_PosScanPanel> {
  var _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// +1 for the line just added (explicit: the same code again).
  Future<void> _plusOne() => _run(() async {
    final line = widget.result.line!;
    final cart = ref.read(cartProvider.notifier);
    final current = (await ref.read(cartProvider.future)).lines
        .where((l) => l.id == line.id);
    if (current.isEmpty) return;
    try {
      await cart.add(current.first.copyWith(quantity: 1), checkStock: true);
      widget.controls.feedback?.call(ScanTone.found);
      final updated = (await ref.read(cartProvider.future)).lines
          .firstWhere((l) => l.id == line.id);
      widget.controls.replace(
        PosScanResult(
          PosScanKind.added,
          widget.result.lookup,
          info: widget.result.info,
          line: updated,
        ),
      );
    } on SaleException catch (e) {
      widget.controls.feedback?.call(ScanTone.unknown);
      widget.controls.replace(
        PosScanResult(
          PosScanKind.blocked,
          widget.result.lookup,
          info: widget.result.info,
          error: e,
        ),
      );
    }
  });

  Future<void> _choose() => _run(() async {
    final state = await ref.read(cartProvider.future);
    final info = widget.result.info!;
    final cart = ref.read(cartProvider.notifier);
    final snapshot = await ref.read(salesRepositoryProvider).catalog.load([
      ...state.lines.map((l) => l.variantId),
      info.variantId,
    ]);
    if (!mounted) return;
    final line = await showCartLineDrawer(
      context,
      line: cart.newLine(info.variantId, info),
      snapshot: snapshot,
      isNew: true,
    );
    if (line == null) return;
    try {
      final added = await cart.add(line, checkStock: true);
      widget.controls.feedback?.call(ScanTone.found);
      widget.controls.replace(
        PosScanResult(
          PosScanKind.added,
          widget.result.lookup,
          info: info,
          line: added,
        ),
      );
      widget.controls.scanNext?.call();
    } on SaleException catch (e) {
      widget.controls.feedback?.call(ScanTone.unknown);
      widget.controls.replace(
        PosScanResult(
          PosScanKind.blocked,
          widget.result.lookup,
          info: info,
          error: e,
        ),
      );
    }
  });

  Future<void> _register() => _run(() async {
    final id = await showSideDrawer<String>(
      context,
      dismissible: false,
      builder: (_) => ProductFormDrawer(initialBarcode: widget.code),
    );
    if (id != null) widget.controls.replace(await widget.reload());
  });

  /// Out of stock setup: run the next setup step (pool, first count),
  /// then look the code up again. Nothing is added by itself (Day 4.1).
  Future<void> _setup() => _run(() async {
    final variantId = widget.result.info?.variantId;
    if (variantId == null) return;
    final entry = await ref
        .read(inventoryRepositoryProvider)
        .setupFor(variantId);
    if (entry == null || !mounted) return;
    await runStockSetup(context, ref, entry);
    if (mounted) widget.controls.replace(await widget.reload());
  });

  Future<void> _link() => _run(() async {
    final ok = await showSideDrawer<bool>(
      context,
      builder: (_) => LinkBarcodeDrawer(code: widget.code),
    );
    if (ok == true) widget.controls.replace(await widget.reload());
  });

  /// Unknown code: pick the item by search instead; it is added only
  /// after the attendant taps Add (or chooses its options).
  Future<void> _searchInstead() => _run(() async {
    final id = await showProductSearchDrawer(context);
    if (id == null || !mounted) return;
    final info = (await ref.read(salesRepositoryProvider).catalog.load([id]))
        .sellables[id];
    if (info == null) return;
    widget.controls.replace(
      PosScanResult(
        info.needsChoices ? PosScanKind.needsChoices : PosScanKind.ready,
        widget.result.lookup,
        info: info,
      ),
    );
  });

  /// Explicit add after registering/linking an unknown code.
  Future<void> _addNow() => _run(() async {
    final r = widget.result;
    if (r.kind == PosScanKind.needsChoices) return _choose();
    final added = await widget.addOne(r);
    widget.controls.feedback?.call(added.tone ?? ScanTone.unknown);
    widget.controls.replace(added);
    if (added.kind == PosScanKind.added) widget.controls.scanNext?.call();
  });

  Widget _button(
    Key key,
    String label,
    VoidCallback? onPressed, {
    bool primary = false,
    IconData? icon,
  }) {
    final style = (primary ? FilledButton.styleFrom : OutlinedButton.styleFrom)(
      minimumSize: const Size.fromHeight(64),
    );
    final i = Icon(icon ?? Icons.chevron_right);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: primary
          ? FilledButton.icon(
              key: key,
              onPressed: _busy ? null : onPressed,
              style: style,
              icon: i,
              label: Text(label),
            )
          : OutlinedButton.icon(
              key: key,
              onPressed: _busy ? null : onPressed,
              style: style,
              icon: i,
              label: Text(label),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = widget.result;
    final c = widget.controls;
    final title = theme.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
    );
    final done = _button(
      const Key('pos-scan-done'),
      l10n.posGoToCart,
      c.close,
      icon: Icons.shopping_cart_outlined,
    );
    final again = _button(
      const Key('scan-again'),
      l10n.scanAgain,
      c.scanAgain,
      icon: Icons.qr_code_scanner,
    );

    final children = switch (r.kind) {
      PosScanKind.added => [
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: theme.colorScheme.primary,
                size: 32,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.posAdded(r.name),
                  key: const Key('pos-scan-added'),
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
        if (r.line != null)
          Text(
            '× ${r.line!.quantity}',
            key: const Key('pos-scan-line-qty'),
            style: title,
          ),
        if (r.line != null && !(r.info?.quoted ?? false))
          _button(
            const Key('pos-scan-plus'),
            l10n.posAddOneMore,
            _plusOne,
            icon: Icons.add,
          ),
        // Phones do not report when a barcode leaves the camera: explain
        // how to count the same item again (Day 4.1).
        Text(
          l10n.posScanSameHint,
          key: const Key('pos-scan-same-hint'),
          style: theme.textTheme.bodyLarge,
        ),
        done,
      ],
      PosScanKind.needsChoices => [
        Text(r.name, style: title),
        Text(l10n.posChooseFirst, style: theme.textTheme.titleMedium),
        _button(
          const Key('pos-scan-choose'),
          l10n.posAddToCart,
          _choose,
          primary: true,
          icon: Icons.tune,
        ),
        again,
        done,
      ],
      PosScanKind.ready => [
        Text(r.name, style: title),
        _button(
          const Key('pos-scan-add'),
          l10n.posAddToCart,
          _addNow,
          primary: true,
          icon: Icons.add_shopping_cart,
        ),
        again,
        done,
      ],
      PosScanKind.unknown => [
        Text(
          l10n.posScanUnknown(widget.code),
          key: const Key('pos-scan-unknown'),
          style: theme.textTheme.titleLarge,
        ),
        _button(
          const Key('scan-register'),
          l10n.scanRegister,
          _register,
          primary: true,
          icon: Icons.add,
        ),
        _button(
          const Key('scan-link'),
          l10n.scanLinkExisting,
          _link,
          icon: Icons.link,
        ),
        _button(
          const Key('pos-scan-search'),
          l10n.posSearchInstead,
          _searchInstead,
          icon: Icons.search,
        ),
        again,
        done,
      ],
      PosScanKind.deleted => [
        Text(
          l10n.posScanDeleted,
          key: const Key('pos-scan-deleted'),
          style: theme.textTheme.titleLarge,
        ),
        again,
        done,
      ],
      PosScanKind.blocked => [
        if (r.name.isNotEmpty) Text(r.name, style: title),
        SaleErrorText(saleErrorText(l10n, r.error ?? Object())),
        if (r.error?.code == SaleError.stockSetupNeeded && r.info != null)
          _button(
            const Key('pos-scan-setup'),
            l10n.invSetupAction,
            _setup,
            icon: Icons.playlist_add_check,
          ),
        again,
        done,
      ],
    };
    return Column(
      key: Key('pos-panel-${r.kind.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
